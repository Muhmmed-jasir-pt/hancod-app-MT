plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android") // ✅ Correct modern plugin name
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")

    // ✅ Add this for Firebase Google Services
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.hancod_app"
    compileSdk = flutter.compileSdkVersion

    // ✅ Use the NDK version required by Firebase
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.hancod_app"

        // ✅ Firestore requires minSdk 23
        minSdk = 23

        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ✅ Firebase BoM keeps all Firebase libraries in sync
    implementation(platform("com.google.firebase:firebase-bom:34.4.0"))

    // ✅ You can add specific Firebase products later, e.g.:
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-auth")
}
