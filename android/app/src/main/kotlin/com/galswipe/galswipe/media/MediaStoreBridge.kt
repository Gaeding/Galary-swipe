package com.galswipe.galswipe.media

import android.app.Activity
import android.content.ContentResolver
import android.content.ContentUris
import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.util.Size
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileNotFoundException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException
import kotlin.math.max
import kotlin.math.roundToInt

// MediaStore <-> Flutter. Nothing gets copied. Flutter gets an index (ids/sizes/flags),
// metadata for small batches of ids, and thumbnails at whatever size it asks for.
class MediaStoreBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "galswipe/media"

        private const val REQUEST_TRASH = 4201
        private const val METADATA_CHUNK = 400

        // Keep in sync with lib/domain/media_ref.dart (MediaFlags).
        private const val FLAG_PHOTO = 1
        private const val FLAG_VIDEO = 2
        private const val FLAG_SCREENSHOT = 4
        private const val FLAG_SCREEN_RECORDING = 8

        private const val COL_DATE_TAKEN = "datetaken"
        private const val COL_ORIENTATION = "orientation"
        private const val COL_DURATION = "duration"
        private const val COL_BUCKET_ID = "bucket_id"

        private val FILES_URI: Uri = MediaStore.Files.getContentUri("external")
        private val MEDIA_SELECTION =
            "${MediaStore.Files.FileColumns.MEDIA_TYPE} IN (?, ?)"
        private val MEDIA_SELECTION_ARGS = arrayOf(
            MediaStore.Files.FileColumns.MEDIA_TYPE_IMAGE.toString(),
            MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO.toString(),
        )
    }

    private data class MediaRef(val id: Long, val isVideo: Boolean)

    private enum class RequestKind { TRASH, RESTORE, DELETE_FOREVER }

    private class PendingRequest(
        val kind: RequestKind,
        val refs: List<MediaRef>,
        val result: MethodChannel.Result,
    )

    private val resolver: ContentResolver get() = activity.contentResolver
    private val queryExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val decodeExecutor: ExecutorService = Executors.newFixedThreadPool(3)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingRequest: PendingRequest? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "capabilities" -> result.success(
                mapOf(
                    "sdkInt" to Build.VERSION.SDK_INT,
                    "supportsTrash" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R),
                    "filesDir" to activity.filesDir.absolutePath,
                )
            )

            "loadIndex" -> runAsync(queryExecutor, result) { loadIndex() }

            "loadMetadata" -> {
                val ids = call.argument<LongArray>("ids") ?: LongArray(0)
                runAsync(queryExecutor, result) { loadMetadata(ids) }
            }

            "loadThumbnail" -> {
                val id = (call.argument<Any>("id") as? Number)?.toLong()
                if (id == null) {
                    result.error("bad_args", "Missing id", null)
                    return
                }
                val isVideo = call.argument<Boolean>("isVideo") ?: false
                val maxSide = (call.argument<Any>("maxSide") as? Number)?.toInt() ?: 512
                val ambient = call.argument<Boolean>("ambient") ?: false
                val quality = (call.argument<Any>("quality") as? Number)?.toInt() ?: 88
                val path = call.argument<String>("path")
                runAsync(decodeExecutor, result) {
                    loadThumbnail(id, isVideo, maxSide, ambient, quality, path)
                }
            }

            "trash" -> trash(refsFrom(call), result)

            "loadTrash" -> runAsync(queryExecutor, result) { loadTrash() }

            "restore" -> requestSystemAction(RequestKind.RESTORE, refsFrom(call), result)

            "deleteForever" -> requestSystemAction(RequestKind.DELETE_FOREVER, refsFrom(call), result)

            else -> result.notImplemented()
        }
    }

    private fun refsFrom(call: MethodCall): List<MediaRef> {
        val ids = call.argument<LongArray>("ids") ?: LongArray(0)
        val videoFlags = call.argument<ByteArray>("isVideo") ?: ByteArray(ids.size)
        return ids.mapIndexed { i, id -> MediaRef(id, videoFlags.getOrNull(i)?.toInt() == 1) }
    }

    fun dispose() {
        queryExecutor.shutdownNow()
        decodeExecutor.shutdownNow()
        pendingRequest = null
    }

    private fun loadIndex(): Map<String, Any> {
        val projection = mutableListOf(
            MediaStore.Files.FileColumns._ID,
            MediaStore.Files.FileColumns.MEDIA_TYPE,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.DATE_ADDED,
            MediaStore.MediaColumns.DISPLAY_NAME,
            MediaStore.MediaColumns.BUCKET_DISPLAY_NAME,
            COL_BUCKET_ID,
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            projection += MediaStore.MediaColumns.RELATIVE_PATH
        }

        val cursor = querySorted(
            projection.toTypedArray(),
            MEDIA_SELECTION,
            MEDIA_SELECTION_ARGS,
            listOf(
                "$COL_DATE_TAKEN DESC, ${MediaStore.MediaColumns.DATE_ADDED} DESC",
                "${MediaStore.MediaColumns.DATE_ADDED} DESC",
            ),
        ) ?: return emptyIndex()

        cursor.use { c ->
            val count = c.count
            val ids = LongArray(count)
            val sizes = LongArray(count)
            val flags = ByteArray(count)
            val buckets = LongArray(count)
            // seconds, when the file showed up on the phone (reminder rounds use this)
            val added = LongArray(count)
            // bucket id -> name, LinkedHashMap keeps the newest-first order
            val albums = LinkedHashMap<Long, String>()

            val idCol = c.getColumnIndexOrThrow(MediaStore.Files.FileColumns._ID)
            val bucketIdCol = c.getColumnIndex(COL_BUCKET_ID)
            val typeCol = c.getColumnIndexOrThrow(MediaStore.Files.FileColumns.MEDIA_TYPE)
            val sizeCol = c.getColumnIndexOrThrow(MediaStore.MediaColumns.SIZE)
            val addedCol = c.getColumnIndex(MediaStore.MediaColumns.DATE_ADDED)
            val nameCol = c.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME)
            val bucketCol = c.getColumnIndex(MediaStore.MediaColumns.BUCKET_DISPLAY_NAME)
            val pathCol = c.getColumnIndex(MediaStore.MediaColumns.RELATIVE_PATH)

            var i = 0
            while (c.moveToNext() && i < count) {
                val isVideo =
                    c.getInt(typeCol) == MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO
                val name = c.stringOrEmpty(nameCol).lowercase()
                val bucketName = c.stringOrEmpty(bucketCol)
                val bucket = bucketName.lowercase()
                val path = c.stringOrEmpty(pathCol).lowercase()

                val bucketId = c.longOrNull(bucketIdCol) ?: 0L
                buckets[i] = bucketId
                if (bucketId != 0L && !albums.containsKey(bucketId)) {
                    albums[bucketId] = bucketName.ifBlank { "Other" }
                }

                var f = if (isVideo) FLAG_VIDEO else FLAG_PHOTO
                if (!isVideo && isScreenshot(name, bucket, path)) f = f or FLAG_SCREENSHOT
                if (isVideo && isScreenRecording(name, bucket, path)) {
                    f = f or FLAG_SCREEN_RECORDING
                }

                ids[i] = c.getLong(idCol)
                sizes[i] = if (c.isNull(sizeCol)) 0L else c.getLong(sizeCol)
                flags[i] = f.toByte()
                added[i] = c.longOrNull(addedCol) ?: 0L
                i++
            }

            return mapOf(
                "ids" to ids.copyOf(i),
                "sizes" to sizes.copyOf(i),
                "flags" to flags.copyOf(i),
                "buckets" to buckets.copyOf(i),
                "added" to added.copyOf(i),
                "albumIds" to albums.keys.toLongArray(),
                "albumNames" to albums.values.toList(),
            )
        }
    }

    private fun emptyIndex(): Map<String, Any> = mapOf(
        "ids" to LongArray(0),
        "sizes" to LongArray(0),
        "flags" to ByteArray(0),
        "buckets" to LongArray(0),
        "added" to LongArray(0),
        "albumIds" to LongArray(0),
        "albumNames" to emptyList<String>(),
    )

    private fun isScreenshot(name: String, bucket: String, path: String): Boolean =
        bucket == "screenshots" || path.contains("screenshots/") || name.startsWith("screenshot")

    private fun isScreenRecording(name: String, bucket: String, path: String): Boolean =
        bucket.contains("screen record") || bucket == "screenrecorder" ||
            path.contains("screen recordings/") || path.contains("screenrecord") ||
            name.startsWith("screen_recording") || name.startsWith("screenrecord") ||
            name.startsWith("screen-")

    private fun loadMetadata(ids: LongArray): List<Map<String, Any?>> {
        if (ids.isEmpty()) return emptyList()
        val found = HashMap<Long, Map<String, Any?>>(ids.size)

        for (chunk in ids.toList().chunked(METADATA_CHUNK)) {
            val selection = "${MediaStore.Files.FileColumns._ID} IN (" +
                chunk.joinToString(",") { "?" } + ")"
            val args = chunk.map { it.toString() }.toTypedArray()

            val cursor = try {
                resolver.query(FILES_URI, fullMetadataProjection(), selection, args, null)
            } catch (e: IllegalArgumentException) {
                // some OEM builds are missing columns, retry with the basics
                resolver.query(FILES_URI, basicMetadataProjection(), selection, args, null)
            } ?: continue

            cursor.use { c -> while (c.moveToNext()) readMetadataRow(c)?.let { found[it.first] = it.second } }
        }

        // same order as requested, missing ids are dropped
        return ids.asList().mapNotNull { found[it] }
    }

    private fun fullMetadataProjection() = arrayOf(
        MediaStore.Files.FileColumns._ID,
        MediaStore.Files.FileColumns.MEDIA_TYPE,
        MediaStore.MediaColumns.MIME_TYPE,
        MediaStore.MediaColumns.SIZE,
        MediaStore.MediaColumns.WIDTH,
        MediaStore.MediaColumns.HEIGHT,
        COL_ORIENTATION,
        COL_DURATION,
        COL_DATE_TAKEN,
        MediaStore.MediaColumns.DATE_ADDED,
        MediaStore.MediaColumns.DATE_MODIFIED,
        MediaStore.MediaColumns.DISPLAY_NAME,
        MediaStore.MediaColumns.BUCKET_DISPLAY_NAME,
    )

    private fun basicMetadataProjection() = arrayOf(
        MediaStore.Files.FileColumns._ID,
        MediaStore.Files.FileColumns.MEDIA_TYPE,
        MediaStore.MediaColumns.MIME_TYPE,
        MediaStore.MediaColumns.SIZE,
        MediaStore.MediaColumns.DATE_ADDED,
        MediaStore.MediaColumns.DISPLAY_NAME,
    )

    private fun readMetadataRow(c: Cursor): Pair<Long, Map<String, Any?>>? {
        val id = c.longOrNull(c.getColumnIndex(MediaStore.Files.FileColumns._ID)) ?: return null
        val isVideo = c.longOrNull(c.getColumnIndex(MediaStore.Files.FileColumns.MEDIA_TYPE)) ==
            MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO.toLong()

        var width = c.longOrNull(c.getColumnIndex(MediaStore.MediaColumns.WIDTH)) ?: 0L
        var height = c.longOrNull(c.getColumnIndex(MediaStore.MediaColumns.HEIGHT)) ?: 0L
        val orientation = c.longOrNull(c.getColumnIndex(COL_ORIENTATION)) ?: 0L
        if (orientation == 90L || orientation == 270L) {
            val w = width
            width = height
            height = w
        }

        val taken = c.longOrNull(c.getColumnIndex(COL_DATE_TAKEN)) ?: 0L
        val modified = c.longOrNull(c.getColumnIndex(MediaStore.MediaColumns.DATE_MODIFIED)) ?: 0L
        val added = c.longOrNull(c.getColumnIndex(MediaStore.MediaColumns.DATE_ADDED)) ?: 0L
        val timestamp = when {
            taken > 0 -> taken
            modified > 0 -> modified * 1000
            else -> added * 1000
        }

        return id to mapOf(
            "id" to id,
            "isVideo" to isVideo,
            "uri" to contentUri(id, isVideo).toString(),
            "mime" to c.stringOrEmpty(c.getColumnIndex(MediaStore.MediaColumns.MIME_TYPE)),
            "size" to (c.longOrNull(c.getColumnIndex(MediaStore.MediaColumns.SIZE)) ?: 0L),
            "width" to width,
            "height" to height,
            "durationMs" to (c.longOrNull(c.getColumnIndex(COL_DURATION)) ?: 0L),
            "takenAt" to timestamp,
            "name" to c.stringOrEmpty(c.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME)),
            "album" to c.stringOrEmpty(c.getColumnIndex(MediaStore.MediaColumns.BUCKET_DISPLAY_NAME)),
        )
    }

    private fun querySorted(
        projection: Array<String>,
        selection: String,
        args: Array<String>,
        sortOrders: List<String>,
    ): Cursor? {
        var lastError: Exception? = null
        for (sort in sortOrders) {
            try {
                return resolver.query(FILES_URI, projection, selection, args, sort)
            } catch (e: IllegalArgumentException) {
                lastError = e
            } catch (e: android.database.sqlite.SQLiteException) {
                lastError = e
            }
        }
        throw lastError ?: IllegalStateException("MediaStore query failed")
    }

    // trashed items count as gone unless includeTrashed
    private fun existingIds(ids: List<Long>, includeTrashed: Boolean = false): Set<Long> {
        val existing = HashSet<Long>()
        for (chunk in ids.chunked(METADATA_CHUNK)) {
            val selection = "${MediaStore.Files.FileColumns._ID} IN (" +
                chunk.joinToString(",") { "?" } + ")"
            val args = chunk.map { it.toString() }.toTypedArray()
            val projection = arrayOf(MediaStore.Files.FileColumns._ID)
            val cursor = if (includeTrashed && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                resolver.query(
                    FILES_URI,
                    projection,
                    Bundle().apply {
                        putString(ContentResolver.QUERY_ARG_SQL_SELECTION, selection)
                        putStringArray(ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS, args)
                        putInt(MediaStore.QUERY_ARG_MATCH_TRASHED, MediaStore.MATCH_INCLUDE)
                    },
                    null,
                )
            } else {
                resolver.query(FILES_URI, projection, selection, args, null)
            }
            cursor?.use { c -> while (c.moveToNext()) existing += c.getLong(0) }
        }
        return existing
    }

    // Android 11+ only. Also returns the file path, trashed items can't be opened
    // through their uri so thumbnails need the file.
    private fun loadTrash(): List<Map<String, Any?>> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
        val projection = fullMetadataProjection() + arrayOf(
            MediaStore.MediaColumns.DATE_EXPIRES,
            MediaStore.MediaColumns.DATA,
        )
        val args = Bundle().apply {
            putString(ContentResolver.QUERY_ARG_SQL_SELECTION, MEDIA_SELECTION)
            putStringArray(ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS, MEDIA_SELECTION_ARGS)
            putInt(MediaStore.QUERY_ARG_MATCH_TRASHED, MediaStore.MATCH_ONLY)
            putString(
                ContentResolver.QUERY_ARG_SQL_SORT_ORDER,
                "${MediaStore.MediaColumns.DATE_EXPIRES} DESC",
            )
        }
        val items = ArrayList<Map<String, Any?>>()
        resolver.query(FILES_URI, projection, args, null)?.use { c ->
            val expiresCol = c.getColumnIndex(MediaStore.MediaColumns.DATE_EXPIRES)
            val dataCol = c.getColumnIndex(MediaStore.MediaColumns.DATA)
            while (c.moveToNext()) {
                val row = readMetadataRow(c) ?: continue
                items += row.second + mapOf(
                    "expiresAt" to ((c.longOrNull(expiresCol) ?: 0L) * 1000),
                    "path" to c.stringOrEmpty(dataCol).ifBlank { null },
                )
            }
        }
        return items
    }


    private fun loadThumbnail(
        id: Long,
        isVideo: Boolean,
        maxSide: Int,
        ambient: Boolean,
        quality: Int,
        path: String? = null,
    ): ByteArray {
        val uri = contentUri(id, isVideo)
        val side = if (ambient) 96 else maxSide.coerceIn(32, 4096)

        val fromUri = try {
            if (isVideo) decodeVideoFrame(uri, side) else decodeImage(uri, side)
        } catch (e: Exception) {
            // trashed items fail on the uri, try the file path
            if (path == null) throw e
            null
        }
        val decoded = fromUri
            ?: path?.let { decodeFromPath(it, isVideo, side) }
            ?: throw IllegalStateException("decode_failed")

        var bitmap = scaleDown(decoded, side)
        if (ambient) bitmap = softenForAmbient(bitmap)

        val stream = ByteArrayOutputStream(if (ambient) 4 * 1024 else 96 * 1024)
        bitmap.compress(Bitmap.CompressFormat.JPEG, if (ambient) 70 else quality, stream)
        bitmap.recycle()
        return stream.toByteArray()
    }

    private fun decodeFromPath(path: String, isVideo: Boolean, maxSide: Int): Bitmap? {
        val file = File(path)
        if (!file.exists()) return null
        if (isVideo) {
            val retriever = MediaMetadataRetriever()
            return try {
                retriever.setDataSource(path)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                    retriever.getScaledFrameAtTime(-1, MediaMetadataRetriever.OPTION_CLOSEST_SYNC, maxSide, maxSide)
                } else {
                    retriever.getFrameAtTime(-1)
                }
            } catch (_: Exception) {
                null
            } finally {
                try {
                    retriever.release()
                } catch (_: Exception) {
                }
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(file)) { decoder, info, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                val sample = max(info.size.width, info.size.height) / maxSide
                if (sample > 1) decoder.setTargetSampleSize(sample)
            }
        }
        val options = BitmapFactory.Options().apply { inSampleSize = 4 }
        return BitmapFactory.decodeFile(path, options)
    }

    private fun decodeImage(uri: Uri, maxSide: Int): Bitmap? {
        // small sizes: the system thumbnail cache is fast and already rotated
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && maxSide <= 512) {
            try {
                return resolver.loadThumbnail(uri, Size(maxSide, maxSide), null)
            } catch (e: FileNotFoundException) {
                throw e
            } catch (_: Exception) {
                // Fall through to a full decode.
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val source = ImageDecoder.createSource(resolver, uri)
            return ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                // sample size instead of setTargetSize, target size + exif rotation was unreliable
                val longSide = max(info.size.width, info.size.height)
                val sample = longSide / maxSide
                if (sample > 1) decoder.setTargetSampleSize(sample)
            }
        }

        return decodeImageLegacy(uri, maxSide)
    }

    private fun decodeImageLegacy(uri: Uri, maxSide: Int): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxSide) sample *= 2

        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val bitmap = resolver.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(it, null, options)
        } ?: return null

        val rotation = resolver.openInputStream(uri)?.use {
            when (ExifInterface(it).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )) {
                ExifInterface.ORIENTATION_ROTATE_90 -> 90f
                ExifInterface.ORIENTATION_ROTATE_180 -> 180f
                ExifInterface.ORIENTATION_ROTATE_270 -> 270f
                else -> 0f
            }
        } ?: 0f
        if (rotation == 0f) return bitmap

        val matrix = Matrix().apply { postRotate(rotation) }
        val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
        if (rotated != bitmap) bitmap.recycle()
        return rotated
    }

    private fun decodeVideoFrame(uri: Uri, maxSide: Int): Bitmap? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && maxSide <= 512) {
            try {
                return resolver.loadThumbnail(uri, Size(maxSide, maxSide), null)
            } catch (e: FileNotFoundException) {
                throw e
            } catch (_: Exception) {
                // Fall through to the retriever.
            }
        }

        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(activity, uri)
            val frame = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                retriever.getScaledFrameAtTime(
                    -1,
                    MediaMetadataRetriever.OPTION_CLOSEST_SYNC,
                    maxSide,
                    maxSide,
                )
            } else {
                retriever.getFrameAtTime(-1)
            }
            if (frame != null) return frame
        } catch (e: SecurityException) {
            throw e
        } catch (_: Exception) {
            // retriever can't read some codecs, try the system thumbnail
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            return resolver.loadThumbnail(uri, Size(maxSide, maxSide), null)
        }
        return null
    }

    private fun scaleDown(source: Bitmap, maxSide: Int): Bitmap {
        var bitmap = source
        if (bitmap.config == Bitmap.Config.HARDWARE) {
            bitmap = source.copy(Bitmap.Config.ARGB_8888, false)
            source.recycle()
        }
        val longSide = max(bitmap.width, bitmap.height)
        if (longSide <= maxSide) return bitmap

        val scale = maxSide.toFloat() / longSide
        val scaled = Bitmap.createScaledBitmap(
            bitmap,
            max(1, (bitmap.width * scale).roundToInt()),
            max(1, (bitmap.height * scale).roundToInt()),
            true,
        )
        if (scaled != bitmap) bitmap.recycle()
        return scaled
    }

    // shrink + scale back up = cheap blur
    private fun softenForAmbient(source: Bitmap): Bitmap {
        val aspect = source.width.toFloat() / max(1, source.height)
        val tinyW = if (aspect >= 1f) 12 else max(2, (12 * aspect).roundToInt())
        val tinyH = if (aspect >= 1f) max(2, (12 / aspect).roundToInt()) else 12
        val tiny = Bitmap.createScaledBitmap(source, tinyW, tinyH, true)
        val soft = Bitmap.createScaledBitmap(tiny, tinyW * 6, tinyH * 6, true)
        if (tiny != soft) tiny.recycle()
        if (source != soft) source.recycle()
        return soft
    }


    private fun trash(refs: List<MediaRef>, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            requestSystemAction(RequestKind.TRASH, refs, result)
        } else {
            // no trash below Android 11. With legacy storage + WRITE we can delete directly.
            runAsync(queryExecutor, result) { deleteDirectly(refs) }
        }
    }

    // result comes back in onActivityResult
    private fun requestSystemAction(kind: RequestKind, refs: List<MediaRef>, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            result.error("unsupported", "Android's trash needs Android 11 or newer", null)
            return
        }
        if (pendingRequest != null) {
            result.error("busy", "Another request is already waiting for confirmation", null)
            return
        }
        if (refs.isEmpty()) {
            result.success(mapOf("status" to "done", "affected" to LongArray(0)))
            return
        }
        try {
            val uris = refs.map { contentUri(it.id, it.isVideo) }
            val request = when (kind) {
                RequestKind.TRASH -> MediaStore.createTrashRequest(resolver, uris, true)
                RequestKind.RESTORE -> MediaStore.createTrashRequest(resolver, uris, false)
                RequestKind.DELETE_FOREVER -> MediaStore.createDeleteRequest(resolver, uris)
            }
            pendingRequest = PendingRequest(kind, refs, result)
            activity.startIntentSenderForResult(request.intentSender, REQUEST_TRASH, null, 0, 0, 0)
        } catch (e: Exception) {
            pendingRequest = null
            result.error("failed", e.message, null)
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_TRASH) return false
        val pending = pendingRequest ?: return true
        pendingRequest = null

        if (resultCode != Activity.RESULT_OK) {
            pending.result.success(mapOf("status" to "cancelled", "affected" to LongArray(0)))
            return true
        }

        // re-check what actually changed instead of trusting RESULT_OK
        runAsync(queryExecutor, pending.result) {
            val ids = pending.refs.map { it.id }
            val affected = when (pending.kind) {
                // Gone from normal view.
                RequestKind.TRASH -> {
                    val visible = existingIds(ids)
                    ids.filter { it !in visible }
                }
                // Visible again.
                RequestKind.RESTORE -> {
                    val visible = existingIds(ids)
                    ids.filter { it in visible }
                }
                // Gone entirely, trash included.
                RequestKind.DELETE_FOREVER -> {
                    val anywhere = existingIds(ids, includeTrashed = true)
                    ids.filter { it !in anywhere }
                }
            }
            mapOf("status" to "done", "affected" to affected.toLongArray())
        }
        return true
    }

    private fun deleteDirectly(refs: List<MediaRef>): Map<String, Any> {
        for (ref in refs) {
            try {
                resolver.delete(contentUri(ref.id, ref.isVideo), null, null)
            } catch (_: SecurityException) {
                // Reported below as not removed.
            } catch (_: Exception) {
            }
        }
        val ids = refs.map { it.id }
        val remaining = existingIds(ids)
        return mapOf("status" to "done", "affected" to ids.filter { it !in remaining }.toLongArray())
    }


    private fun contentUri(id: Long, isVideo: Boolean): Uri = ContentUris.withAppendedId(
        if (isVideo) MediaStore.Video.Media.EXTERNAL_CONTENT_URI
        else MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
        id,
    )

    private fun <T> runAsync(
        executor: ExecutorService,
        result: MethodChannel.Result,
        block: () -> T,
    ) {
        try {
            executor.execute {
                try {
                    val value = block()
                    mainHandler.post { result.success(value) }
                } catch (e: FileNotFoundException) {
                    mainHandler.post { result.error("not_found", e.message, null) }
                } catch (e: SecurityException) {
                    mainHandler.post { result.error("permission", e.message, null) }
                } catch (e: Throwable) {
                    val message = e.message ?: e.javaClass.simpleName
                    mainHandler.post { result.error("failed", message, null) }
                }
            }
        } catch (e: RejectedExecutionException) {
            result.error("disposed", "Media bridge is shutting down", null)
        }
    }

    private fun Cursor.stringOrEmpty(index: Int): String =
        if (index < 0 || isNull(index)) "" else getString(index) ?: ""

    private fun Cursor.longOrNull(index: Int): Long? =
        if (index < 0 || isNull(index)) null else getLong(index)

}
