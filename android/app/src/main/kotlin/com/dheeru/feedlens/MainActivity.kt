package com.dheeru.feedlens

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val backupExecutor = Executors.newSingleThreadExecutor()
    private var pendingBackupResult: MethodChannel.Result? = null
    private var pendingSaveBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.dheeru.feedlens/app_launcher",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAppInstalled" -> {
                    val pkg = call.argument<String>("packageName")
                    if (pkg.isNullOrBlank()) {
                        result.success(false)
                    } else {
                        result.success(isPackageInstalled(pkg))
                    }
                }
                "openPlayStore" -> {
                    val pkg = call.argument<String>("packageName")
                    if (pkg.isNullOrBlank()) {
                        result.success(false)
                    } else {
                        result.success(launchPlayStore(pkg))
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.dheeru.feedlens/backup",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveFile" -> {
                    val fileName = call.argument<String>("fileName") ?: "feedlens_backup.json.gz"
                    val mimeType = call.argument<String>("mimeType") ?: "application/gzip"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.error("INVALID_ARGS", "Missing bytes payload", null)
                        return@setMethodCallHandler
                    }
                    if (pendingBackupResult != null) {
                        result.error("BUSY", "File dialog already open", null)
                        return@setMethodCallHandler
                    }
                    pendingBackupResult = result
                    pendingSaveBytes = bytes
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = mimeType
                        putExtra(Intent.EXTRA_TITLE, fileName)
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, REQ_SAVE_FILE)
                }
                "pickFile" -> {
                    if (pendingBackupResult != null) {
                        result.error("BUSY", "File dialog already open", null)
                        return@setMethodCallHandler
                    }
                    val mimeType = call.argument<String>("mimeType") ?: "*/*"
                    pendingBackupResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = mimeType
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, REQ_PICK_FILE)
                }
                else -> result.notImplemented()
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQ_SAVE_FILE && requestCode != REQ_PICK_FILE) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }

        val pendingResult = pendingBackupResult
        val bytesToWrite = pendingSaveBytes
        pendingBackupResult = null
        pendingSaveBytes = null

        if (pendingResult == null) return
        val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (uri == null) {
            pendingResult.success(null)
            return
        }

        if (requestCode == REQ_SAVE_FILE) {
            if (bytesToWrite == null) {
                pendingResult.success(null)
                return
            }
            backupExecutor.execute {
                try {
                    contentResolver.openOutputStream(uri)?.use { out ->
                        out.write(bytesToWrite)
                        out.flush()
                    } ?: throw IllegalStateException("Could not open output stream")
                    val name = queryDisplayName(uri) ?: "Saved backup"
                    runOnUiThread { pendingResult.success(name) }
                } catch (e: Exception) {
                    runOnUiThread {
                        pendingResult.error("WRITE_FAILED", e.message, null)
                    }
                }
            }
        } else {
            backupExecutor.execute {
                try {
                    val bytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                        ?: throw IllegalStateException("Could not read selected file")
                    runOnUiThread { pendingResult.success(bytes) }
                } catch (e: Exception) {
                    runOnUiThread {
                        pendingResult.error("READ_FAILED", e.message, null)
                    }
                }
            }
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst()) cursor.getString(0) else null
                }
        } catch (_: Exception) {
            null
        }
    }

    private fun isPackageInstalled(packageName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun launchPlayStore(packageName: String): Boolean {
        return try {
            val marketIntent = Intent(
                Intent.ACTION_VIEW,
                Uri.parse("market://details?id=$packageName"),
            ).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(marketIntent)
            true
        } catch (_: Exception) {
            try {
                val webIntent = Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse("https://play.google.com/store/apps/details?id=$packageName"),
                ).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(webIntent)
                true
            } catch (_: Exception) {
                false
            }
        }
    }

    companion object {
        private const val REQ_SAVE_FILE = 4101
        private const val REQ_PICK_FILE = 4102
    }
}
