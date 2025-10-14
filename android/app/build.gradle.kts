plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.daywise" // REQUIRED
    compileSdk = 36                  // Updated to match plugin requirements

    defaultConfig {
        applicationId = "com.example.daywise"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11  // Java 11 for both Java & Kotlin
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true       // Required for flutter_local_notifications
    }

    kotlinOptions {
        jvmTarget = "11"                            // Kotlin JVM target must match Java version
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:1.9.10")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") // Updated version

    // Add other dependencies if needed
}

flutter {
    source = "../.."
}
