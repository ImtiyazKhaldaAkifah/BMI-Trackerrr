package com.example.beratideal

import android.content.ContentValues
import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val downloadChannel = "com.example.beratideal/downloads"
    private val storagePermissionRequest = 4101
    private var pendingCsvName: String? = null
    private var pendingCsvContent: String? = null
    private var pendingCsvResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            downloadChannel
        ).setMethodCallHandler { call, result ->
            if (call.method == "saveCsvToDownloads") {
                val name = call.argument<String>("name")
                val csv = call.argument<String>("csv")

                if (name.isNullOrBlank() || csv == null) {
                    result.error(
                        "invalid_arguments",
                        "Nama file dan isi CSV diperlukan.",
                        null
                    )
                    return@setMethodCallHandler
                }

                try {
                    if (Build.VERSION.SDK_INT <= Build.VERSION_CODES.P &&
                        !hasStoragePermission()
                    ) {
                        pendingCsvName = name
                        pendingCsvContent = csv
                        pendingCsvResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                            storagePermissionRequest
                        )
                        return@setMethodCallHandler
                    }

                    val savedName = saveCsvToDownloads(name, csv)
                    result.success(savedName)
                } catch (error: Exception) {
                    result.error(
                        "csv_save_failed",
                        error.message ?: "Gagal menyimpan file CSV.",
                        null
                    )
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun hasStoragePermission(): Boolean =
        ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.WRITE_EXTERNAL_STORAGE
        ) == PackageManager.PERMISSION_GRANTED

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != storagePermissionRequest) return

        val name = pendingCsvName
        val csv = pendingCsvContent
        val result = pendingCsvResult
        pendingCsvName = null
        pendingCsvContent = null
        pendingCsvResult = null

        if (name == null || csv == null || result == null) return

        if (grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        ) {
            try {
                result.success(saveCsvToDownloads(name, csv))
            } catch (error: Exception) {
                result.error(
                    "csv_save_failed",
                    error.message ?: "Gagal menyimpan file CSV.",
                    null
                )
            }
        } else {
            result.error(
                "storage_permission_denied",
                "Izin penyimpanan diperlukan untuk menyimpan CSV.",
                null
            )
        }
    }

    private fun saveCsvToDownloads(name: String, csv: String): String {
        if (Build.VERSION.SDK_INT <= Build.VERSION_CODES.P) {
            val downloads = Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_DOWNLOADS
            )
            if (!downloads.exists()) downloads.mkdirs()

            val file = File(downloads, name)
            FileOutputStream(file).use { stream ->
                stream.write('\uFEFF'.toString().toByteArray(Charsets.UTF_8))
                stream.write(csv.toByteArray(Charsets.UTF_8))
            }
            return name
        }

        val resolver = applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, name)
            put(MediaStore.Downloads.MIME_TYPE, "text/csv")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(
                    MediaStore.Downloads.RELATIVE_PATH,
                    Environment.DIRECTORY_DOWNLOADS
                )
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
        }

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        } else {
            @Suppress("DEPRECATION")
            MediaStore.Files.getContentUri("external")
        }

        val uri = resolver.insert(collection, values)
            ?: throw IllegalStateException("Tidak dapat membuat file CSV.")

        try {
            resolver.openOutputStream(uri)?.use { stream ->
                stream.write('\uFEFF'.toString().toByteArray(Charsets.UTF_8))
                stream.write(csv.toByteArray(Charsets.UTF_8))
            } ?: throw IllegalStateException("Tidak dapat membuka file CSV.")

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                values.clear()
                values.put(MediaStore.Downloads.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            }
        } catch (error: Exception) {
            resolver.delete(uri, null, null)
            throw error
        }

        return name
    }
}
