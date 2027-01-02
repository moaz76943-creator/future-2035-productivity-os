import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing comes from android/key.properties (local, git-ignored) or from
// FUTURE_UPLOAD_* environment variables (CI secrets). It is never the debug key:
// a release build without credentials stops with an explanation instead.
val keyProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

fun signingValue(property: String, env: String): String? =
    (keyProperties.getProperty(property) ?: System.getenv(env))?.takeIf { it.isNotBlank() }

val releaseStoreFile = signingValue("storeFile", "FUTURE_UPLOAD_KEYSTORE_PATH")

android {
    namespace = "app.future2035.future_os"
    // flutter_local_notifications 23 (androidx.core 1.19) requires compileSdk 37.
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by flutter_local_notifications (java.time on older Android).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.deepfocus.study"
        minSdk = flutter.minSdkVersion
        // Google Play (as of 2026-08-31, extension closed 2026-11-01) requires
        // new apps and updates to target Android 16 (API 36) or higher.
        // Force the floor while still allowing Flutter to raise it further.
        targetSdk = maxOf(36, flutter.targetSdkVersion)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (releaseStoreFile != null) {
                storeFile = file(releaseStoreFile)
                storePassword = signingValue("storePassword", "FUTURE_UPLOAD_STORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "FUTURE_UPLOAD_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "FUTURE_UPLOAD_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (releaseStoreFile != null) signingConfigs.getByName("release") else null
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    // Ensure native libraries are stored uncompressed and properly aligned for 16 KB page sizes.
    // Required for Google Play updates targeting API 35+ starting February 1, 2027.
    // Works with AGP 8.5.1+ / Flutter NDK r28+ (already in use).
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.google.android.play:integrity:1.4.0")
    // Enables Baseline Profiles for faster cold starts and smoother scrolling.
    // Generate profiles with Macrobenchmark; ProfileInstaller applies them on install.
    implementation("androidx.profileinstaller:profileinstaller:1.4.1")
}

// Fail release packaging early and clearly when no upload key is configured.
gradle.taskGraph.whenReady {
    val packagingRelease = allTasks.any { t ->
        t.project == project && (t.name == "packageRelease" || t.name == "bundleRelease" || t.name == "signReleaseBundle")
    }
    if (packagingRelease && releaseStoreFile == null) {
        throw GradleException(
            "Release signing is not configured. Create android/key.properties (storeFile, storePassword, " +
                "keyAlias, keyPassword) or set FUTURE_UPLOAD_KEYSTORE_PATH, FUTURE_UPLOAD_STORE_PASSWORD, " +
                "FUTURE_UPLOAD_KEY_ALIAS and FUTURE_UPLOAD_KEY_PASSWORD. Release builds are never debug-signed."
        )
    }
}
