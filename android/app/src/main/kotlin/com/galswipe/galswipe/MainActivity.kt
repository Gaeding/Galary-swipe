package com.galswipe.galswipe

import android.content.Intent
import com.galswipe.galswipe.haptics.HapticsBridge
import com.galswipe.galswipe.media.MediaStoreBridge
import com.galswipe.galswipe.permissions.MediaPermissionBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var mediaBridge: MediaStoreBridge? = null
    private var permissionBridge: MediaPermissionBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        mediaBridge = MediaStoreBridge(this).also {
            MethodChannel(messenger, MediaStoreBridge.CHANNEL).setMethodCallHandler(it)
        }
        permissionBridge = MediaPermissionBridge(this).also {
            MethodChannel(messenger, MediaPermissionBridge.CHANNEL).setMethodCallHandler(it)
        }
        MethodChannel(messenger, HapticsBridge.CHANNEL).setMethodCallHandler(HapticsBridge(this))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        mediaBridge?.dispose()
        mediaBridge = null
        permissionBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        permissionBridge?.onRequestPermissionsResult(requestCode)
    }

    // needed for the MediaStore trash/delete confirmation dialogs
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        mediaBridge?.onActivityResult(requestCode, resultCode)
    }
}
