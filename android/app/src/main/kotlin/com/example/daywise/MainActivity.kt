package com.example.daywise

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.RenderMode

class MainActivity: FlutterActivity() {
    override fun getRenderMode(): RenderMode {
        // Force Flutter to use the legacy OpenGL renderer instead of Impeller
        return RenderMode.surface
    }
}
