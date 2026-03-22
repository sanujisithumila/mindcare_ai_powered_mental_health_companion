plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.mindcare_ai_powered_mental_health_companion"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.mindcare_ai_powered_mental_health_companion"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Jitsi Meet SDK bundles media3 classes inside its fat react-native-video AAR.
    // Exclude the standalone media3-exoplayer-rtsp artifact to avoid duplicate class errors.
    configurations.all {
        resolutionStrategy {
            // Jitsi 11.6 can crash on join with a React MapBuilder NoSuchMethodError.
            // Force the native Jitsi Android SDK to 12.0.0 where this mismatch is fixed.
            force("org.jitsi.react:jitsi-meet-sdk:12.0.0")
        }
        exclude(group = "androidx.media3", module = "media3-exoplayer-rtsp")
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.7.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.android.material:material:1.12.0")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.android.gms:play-services-auth:21.2.0")
    implementation("androidx.multidex:multidex:2.0.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}