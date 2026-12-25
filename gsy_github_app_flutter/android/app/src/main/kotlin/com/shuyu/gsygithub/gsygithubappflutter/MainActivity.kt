package com.shuyu.gsygithub.gsygithubappflutter

import UpdateAlbumPlugin
import android.content.Intent
import androidx.annotation.NonNull;
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import java.io.File

class MainActivity: FlutterActivity() {
  override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
    GeneratedPluginRegistrant.registerWith(flutterEngine)
    flutterEngine.plugins.add(UpdateAlbumPlugin())
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app_update/install")
      .setMethodCallHandler { call, result ->
        if (call.method != "installApk") {
          result.notImplemented()
          return@setMethodCallHandler
        }
        val path = call.argument<String>("path")
        if (path.isNullOrBlank()) {
          result.error("INVALID_PATH", "安装文件路径为空", null)
          return@setMethodCallHandler
        }
        val file = File(path)
        if (!file.exists()) {
          result.error("FILE_NOT_FOUND", "安装文件不存在", null)
          return@setMethodCallHandler
        }
        try {
          val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
          val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
          }
          startActivity(intent)
          result.success(true)
        } catch (e: Exception) {
          result.error("INSTALL_FAILED", e.message ?: "无法调起系统安装器", null)
        }
      }
  }
}
