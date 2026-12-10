import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.theinkhathu.parcel"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    flavorDimensions += "environment"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.theinkhathu.parcel"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appName"] = "TKT Parcel"
    }

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appName"] = "TKT Parcel Dev"
        }
        create("prod") {
            dimension = "environment"
            manifestPlaceholders["appName"] = "TKT Parcel"
        }
        create("fixture") {
            dimension = "environment"
            applicationIdSuffix = ".fixture"
            versionNameSuffix = "-fixture"
            manifestPlaceholders["appName"] = "TKT Parcel Picker Test"
        }
    }

    signingConfigs {
        create("release") {
            val storeFilePath = keystoreProperties.getProperty("storeFile")
            if (!storeFilePath.isNullOrBlank()) {
                storeFile = file(storeFilePath)
            }
            storePassword = keystoreProperties.getProperty("storePassword")
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            isShrinkResources = false
            val storeFilePath = keystoreProperties.getProperty("storeFile")
            val hasReleaseSigning =
                storeFilePath != null &&
                storeFilePath.isNotBlank() &&
                keystoreProperties.getProperty("storePassword")?.isNotBlank() == true &&
                keystoreProperties.getProperty("keyAlias")?.isNotBlank() == true &&
                keystoreProperties.getProperty("keyPassword")?.isNotBlank() == true &&
                file(storeFilePath).exists()

            if (!hasReleaseSigning) {
                throw GradleException(
                    "Release signing is not configured. Create android/key.properties with valid storeFile, storePassword, keyAlias, and keyPassword before building a release APK."
                )
            }

            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}
