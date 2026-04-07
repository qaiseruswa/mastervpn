// android/app/src/main/kotlin/com/example/kingvpn/MainActivity.kt
package com.example.kingvpn

import android.content.pm.PackageManager
import android.content.pm.ApplicationInfo
import android.graphics.drawable.BitmapDrawable
import android.graphics.Bitmap
import android.util.Base64
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.kingvpn/apps"
    private val TAG = "KingVPN"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInstalledApps" -> {
                        try {
                            val apps = getInstalledApplications()
                            Log.d(TAG, "Found ${apps.size} apps")
                            result.success(apps)
                        } catch (e: Exception) {
                            Log.e(TAG, "Error: ${e.message}")
                            result.error("ERROR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
    
    private fun getInstalledApplications(): List<Map<String, Any>> {
        val packageManager = packageManager
        val packages = packageManager.getInstalledApplications(PackageManager.GET_META_DATA)
        val apps = mutableListOf<Map<String, Any>>()
        
        for (app in packages) {
            // Only get apps that can be launched (user apps)
            val launchIntent = packageManager.getLaunchIntentForPackage(app.packageName)
            if (launchIntent != null) {
                val appInfo = mutableMapOf<String, Any>()
                appInfo["packageName"] = app.packageName
                appInfo["appName"] = packageManager.getApplicationLabel(app).toString()
                appInfo["isSystemApp"] = (app.flags and ApplicationInfo.FLAG_SYSTEM) != 0
                
                // Get app icon as base64 (optional)
                try {
                    val icon = packageManager.getApplicationIcon(app.packageName)
                    if (icon is BitmapDrawable) {
                        val bitmap = icon.bitmap
                        val stream = ByteArrayOutputStream()
                        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                        val bytes = stream.toByteArray()
                        appInfo["iconBase64"] = Base64.encodeToString(bytes, Base64.DEFAULT)
                    }
                } catch (e: Exception) {
                    // Ignore icon errors
                }
                
                apps.add(appInfo)
            }
        }
        
        // Sort by app name
        apps.sortBy { it["appName"] as String }
        
        return apps
    }
}