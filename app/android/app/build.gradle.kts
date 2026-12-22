import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The owner's key for the store. The file is never in the repository; store/README.md says how to make it.
val storeKey = Properties().apply { rootProject.file("key.properties").takeIf { it.exists() }?.inputStream()?.use { load(it) } }

android {
    namespace = "com.obssah.harari_dictionary"
    // flutter_local_notifications asks for 37. Which phones can run the app does not change.
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Reminders need newer Java classes on older phones.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.obssah.harari_dictionary"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (!storeKey.isEmpty) create("store") {
            storeFile = file(storeKey.getProperty("storeFile"))
            storePassword = storeKey.getProperty("storePassword")
            keyAlias = storeKey.getProperty("keyAlias")
            keyPassword = storeKey.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            // Without the owner's key, a test key is used. A store refuses that, and test phones accept it.
            signingConfig = signingConfigs.getByName(if (storeKey.isEmpty) "debug" else "store")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
