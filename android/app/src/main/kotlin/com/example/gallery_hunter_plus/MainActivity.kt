package com.example.gallery_hunter_plus

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterFragmentActivity() {
    private val wallpaperChannel = "com.example.gallery_hunter_plus/wallpaper"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, wallpaperChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "setWallpaper") {
                    val filePath = call.argument<String>("filePath")
                    val target = call.argument<String>("target") ?: "both"

                    if (filePath.isNullOrEmpty() || !File(filePath).exists()) {
                        result.error("INVALID_FILE", "Image file does not exist.", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val bitmap = BitmapFactory.decodeFile(filePath)
                            ?: run {
                                result.error("DECODE_ERROR", "Unable to decode image file.", null)
                                return@setMethodCallHandler
                            }
                        val manager = WallpaperManager.getInstance(applicationContext)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            val flags = when (target) {
                                "home" -> WallpaperManager.FLAG_SYSTEM
                                "lock" -> WallpaperManager.FLAG_LOCK
                                else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                            }
                            manager.setBitmap(bitmap, null, true, flags)
                        } else {
                            manager.setBitmap(bitmap)
                        }
                        bitmap.recycle()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WALLPAPER_ERROR", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
