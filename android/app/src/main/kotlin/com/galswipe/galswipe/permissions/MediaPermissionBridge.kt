package com.galswipe.galswipe.permissions

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Permissions per Android version:
//   8-10   READ + WRITE_EXTERNAL_STORAGE (WRITE is needed to delete on 9/10)
//   11-12  READ_EXTERNAL_STORAGE
//   13     READ_MEDIA_IMAGES + READ_MEDIA_VIDEO
//   14+    same, or READ_MEDIA_VISUAL_USER_SELECTED for partial access
// Returns granted / limited / denied / permanentlyDenied.
class MediaPermissionBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "galswipe/permissions"
        private const val REQUEST_MEDIA = 4202
        private const val PREFS = "galswipe_permissions"
        private const val KEY_REQUESTED = "requested_before"
    }

    private var pending: MethodChannel.Result? = null
    private val prefs get() = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(status())
            "request" -> request(result)
            "openSettings" -> {
                openSettings()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun requiredPermissions(): Array<String> = when {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE -> arrayOf(
            Manifest.permission.READ_MEDIA_IMAGES,
            Manifest.permission.READ_MEDIA_VIDEO,
            Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
        )
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> arrayOf(
            Manifest.permission.READ_MEDIA_IMAGES,
            Manifest.permission.READ_MEDIA_VIDEO,
        )
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R -> arrayOf(
            Manifest.permission.READ_EXTERNAL_STORAGE,
        )
        else -> arrayOf(
            Manifest.permission.READ_EXTERNAL_STORAGE,
            Manifest.permission.WRITE_EXTERNAL_STORAGE,
        )
    }

    private fun primaryPermission(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_IMAGES
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }

    private fun isGranted(permission: String) =
        activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private fun status(): String {
        val full = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ->
                isGranted(Manifest.permission.READ_MEDIA_IMAGES) &&
                    isGranted(Manifest.permission.READ_MEDIA_VIDEO)
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.R ->
                isGranted(Manifest.permission.READ_EXTERNAL_STORAGE)
            else ->
                isGranted(Manifest.permission.READ_EXTERNAL_STORAGE) &&
                    isGranted(Manifest.permission.WRITE_EXTERNAL_STORAGE)
        }
        if (full) return "granted"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
            isGranted(Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED)
        ) {
            return "limited"
        }

        // The rationale flag is false both before the first request and after "don't ask again";
        // remembering that we've asked before tells the two apart.
        val askedBefore = prefs.getBoolean(KEY_REQUESTED, false)
        if (askedBefore && !activity.shouldShowRequestPermissionRationale(primaryPermission())) {
            return "permanentlyDenied"
        }
        return "denied"
    }

    private fun request(result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "A permission request is already showing", null)
            return
        }
        pending = result
        activity.requestPermissions(requiredPermissions(), REQUEST_MEDIA)
    }

    fun onRequestPermissionsResult(requestCode: Int) {
        if (requestCode != REQUEST_MEDIA) return
        prefs.edit().putBoolean(KEY_REQUESTED, true).apply()
        pending?.success(status())
        pending = null
    }

    private fun openSettings() {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", activity.packageName, null),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        activity.startActivity(intent)
    }
}
