package dev.mediaplayer.media_mobile

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Bridges what Flutter can't do on its own:
 * - "Open with" from file managers (ACTION_VIEW intents)
 * - the system file picker, returning a content:// URI (no copying of
 *   large movie files)
 * - keep-screen-on and screen brightness for the brightness gesture
 */
class MainActivity : FlutterActivity() {
    private lateinit var channel: MethodChannel
    private var pendingPick: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "media_mobile/platform")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "initialUri" -> result.success(viewUri(intent))
                "filesDir" -> result.success(filesDir.absolutePath)
                "displayName" -> result.success(displayName(Uri.parse(call.arguments as String)))
                "pickFile" -> pickFile(result)
                "keepScreenOn" -> {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                }
                "setBrightness" -> {
                    // -1 hands control back to the system setting.
                    val attrs = window.attributes
                    attrs.screenBrightness = (call.arguments as Double).toFloat()
                    window.attributes = attrs
                    result.success(null)
                }
                "getBrightness" -> {
                    val own = window.attributes.screenBrightness
                    result.success(if (own >= 0) own.toDouble() else systemBrightness())
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        viewUri(intent)?.let { channel.invokeMethod("openUri", it) }
    }

    private fun viewUri(intent: Intent?): String? =
        if (intent?.action == Intent.ACTION_VIEW) intent.data?.toString() else null

    private fun pickFile(result: MethodChannel.Result) {
        pendingPick?.success(null)
        pendingPick = result
        val pick = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("video/*", "audio/*", "application/octet-stream"))
        }
        startActivityForResult(pick, PICK_REQUEST)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK_REQUEST) return
        val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (uri != null) {
            try {
                contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            } catch (_: SecurityException) {
                // Some providers don't offer persistable access; this session still works.
            }
        }
        pendingPick?.success(uri?.toString())
        pendingPick = null
    }

    private fun displayName(uri: Uri): String? {
        if (uri.scheme == "file") return uri.lastPathSegment
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else null
            }
        } catch (_: Exception) {
            uri.lastPathSegment
        }
    }

    private fun systemBrightness(): Double = try {
        android.provider.Settings.System.getInt(contentResolver, android.provider.Settings.System.SCREEN_BRIGHTNESS) / 255.0
    } catch (_: Exception) {
        0.5
    }

    companion object {
        private const val PICK_REQUEST = 4201
    }
}
