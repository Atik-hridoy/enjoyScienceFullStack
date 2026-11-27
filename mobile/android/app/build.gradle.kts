import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeyFile = rootProject.file("key.properties")
val releaseKeys = Properties()
if (releaseKeyFile.exists()) releaseKeyFile.inputStream().use { releaseKeys.load(it) }

val isPreview = providers.gradleProperty("sutroPreview").orNull == "true"
val previewKeyFile = rootProject.file("preview-key.properties")
val previewKeys = Properties()
if (previewKeyFile.exists()) previewKeyFile.inputStream().use { previewKeys.load(it) }

android {
    namespace = "co.innovationark.sutro"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "co.innovationark.sutro"
        manifestPlaceholders["sutroLabel"] = "সূত্র"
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
        if (previewKeyFile.exists()) {
            create("preview") {
                keyAlias = previewKeys.getProperty("keyAlias")
                keyPassword = previewKeys.getProperty("keyPassword")
                storeFile = file(previewKeys.getProperty("storeFile"))
                storePassword = previewKeys.getProperty("storePassword")
            }
        }
        if (releaseKeyFile.exists()) {
            create("release") {
                keyAlias = releaseKeys.getProperty("keyAlias")
                keyPassword = releaseKeys.getProperty("keyPassword")
                storeFile = file(releaseKeys.getProperty("storeFile"))
                storePassword = releaseKeys.getProperty("storePassword")
            }
        }
    }
    buildTypes {
        if (isPreview) {
            debug {
                applicationIdSuffix = ".preview"
                if (previewKeyFile.exists()) signingConfig = signingConfigs.getByName("preview")
                manifestPlaceholders["sutroLabel"] = "সূত্র Preview"
            }
        }
        release {
            if (isPreview && previewKeyFile.exists()) {
                applicationIdSuffix = ".preview"
                manifestPlaceholders["sutroLabel"] = "সূত্র Preview"
                signingConfig = signingConfigs.getByName("preview")
                isMinifyEnabled = false
                isShrinkResources = false
            } else if (releaseKeyFile.exists()) signingConfig = signingConfigs.getByName("release")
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

gradle.taskGraph.whenReady {
    if (!releaseKeyFile.exists() && !(isPreview && previewKeyFile.exists()) && allTasks.any { it.name == "assembleRelease" || it.name == "bundleRelease" }) {
        throw GradleException("Configure android/key.properties with your own release signing key.")
    }
}
