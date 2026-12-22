import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key lives outside the repository. Point RUSTIUM_KEY_PROPERTIES (or the Gradle
// property rustium.keyProperties) at a key.properties with storeFile, storePassword, keyAlias
// and keyPassword, or keep it in a keys folder beside the repository. Without one, release
// builds fall back to the debug key.
val keyPropsPath: String = (System.getenv("RUSTIUM_KEY_PROPERTIES")
    ?: (project.findProperty("rustium.keyProperties") as String?)
    ?: rootProject.file("../../keys/key.properties").path)
val keyProps = Properties().apply {
    val f = file(keyPropsPath)
    if (f.exists()) FileInputStream(f).use { load(it) }
}

android {
    namespace = "app.rustium.downloader"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.rustium.downloader"
        // Android 7.0. Wi-Fi plus mobile data needs Android 6 (API 23) for network binding.
        minSdk = maxOf(24, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "edition"
    productFlavors {
        // GitHub and rustium.app: web, torrents and video sites (yt-dlp).
        create("full") {
            dimension = "edition"
        }
        // Google Play: web and torrents, no video sites.
        create("play") {
            dimension = "edition"
        }
    }

    signingConfigs {
        create("release") {
            if (keyProps.isNotEmpty()) {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keyProps.isNotEmpty()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    buildFeatures {
        buildConfig = true
    }

    packaging {
        // yt-dlp's Python runs from extracted native libraries.
        jniLibs {
            useLegacyPackaging = true
        }
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    "fullImplementation"("io.github.junkfood02.youtubedl-android:library:0.18.1")
    "fullImplementation"("io.github.junkfood02.youtubedl-android:ffmpeg:0.18.1")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
