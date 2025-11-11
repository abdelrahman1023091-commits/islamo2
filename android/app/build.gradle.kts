plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle Plugin لازم ييجي بعد Android & Kotlin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.islamo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        // تشغيل Core library desugaring
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.example.islamo"
        minSdk = 21
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // تفعيل MultiDex
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // لحد ما تعمل توقيع رسمي (Keystore)، بيستخدم debug signing
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
        debug {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    packaging {
        resources {
            // يتجنب مشاكل duplicate META-INF
            excludes += "META-INF/LICENSE*"
            excludes += "META-INF/NOTICE*"
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Core library desugaring - آخر إصدار ثابت
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // MultiDex support
    implementation("androidx.multidex:multidex:2.0.1")

    // (اختياري) AndroidX AppCompat و Material Design
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
}
