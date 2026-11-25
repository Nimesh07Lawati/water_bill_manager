import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.water_bill_manager"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.example.water_bill_manager"
        minSdk = flutter.minSdkVersion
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // For MainActivity's GoogleApiAvailability check. Already present in the
    // APK transitively via the Firebase plugins, but a plugin's own
    // `implementation` dependencies are not on this module's compile
    // classpath, so the app has to ask for it by name.
    implementation("com.google.android.gms:play-services-base:18.5.0")
}

// With built-in Kotlin the jvmTarget is set through the compilerOptions DSL
// rather than the old `android { kotlinOptions { } }` block. Kept at 17 to
// match compileOptions above — Java and Kotlin have to agree.
kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}