package com.galswipe.galswipe

import android.content.Intent
import com.galswipe.galswipe.haptics.HapticsBridge
import com.galswipe.galswipe.media.MediaStoreBridge
import com.galswipe.galswipe.permissions.MediaPermissionBridge
import com.galswipe.galswipe.reminders.ReminderBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var mediaBridge: MediaStoreBridge? = null
    private var permissionBridge: MediaPermissionBridge? = null
    private var reminderBridge: ReminderBridge? = null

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
        val reminderChannel = MethodChannel(messenger, ReminderBridge.CHANNEL)
        reminderBridge = ReminderBridge(this, reminderChannel).also {
            reminderChannel.setMethodCallHandler(it)
            // opened from the reminder notification while the app wasn't running
            it.handleIntent(intent, appRunning = false)
        }
    }

    // opened from the reminder notification while the app was already running (singleTop)
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        reminderBridge?.handleIntent(intent, appRunning = true)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        mediaBridge?.dispose()
        mediaBridge = null
        permissionBridge = null
        reminderBridge?.dispose()
        reminderBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        permissionBridge?.onRequestPermissionsResult(requestCode)
        reminderBridge?.onRequestPermissionsResult(requestCode)
    }

    // needed for the MediaStore trash/delete confirmation dialogs
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        mediaBridge?.onActivityResult(requestCode, resultCode)
    }
}
