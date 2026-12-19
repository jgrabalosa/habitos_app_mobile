import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Compose para el widget de Nori (Glance). Misma versión que Kotlin.
    id("org.jetbrains.kotlin.plugin.compose")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.norday.habitos"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.norday.habitos"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "entorno"
    productFlavors {
        // La de Play. Su applicationId no cambia nunca: com.norday.habitos.
        create("produccion") {
            dimension = "entorno"
            manifestPlaceholders["appLabel"] = "Norday Habits"
        }
        // La de pruebas contra staging: otro applicationId, para tenerla
        // instalada a la vez que la de Play sin sustituirla.
        create("prueba") {
            dimension = "entorno"
            applicationIdSuffix = ".prueba"
            manifestPlaceholders["appLabel"] = "Habits PRUEBA"
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildFeatures {
        compose = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // Las reglas propias de R8 (proguard-rules.pro): Glance crea las
            // acciones del widget por reflexión y R8 borraría su constructor.
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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
    implementation(platform("com.google.firebase:firebase-bom:33.7.0"))
    implementation("com.google.firebase:firebase-messaging")
    implementation("com.google.firebase:firebase-crashlytics")
    // Widget de Nori (T-009a). 1.2.0 es la última estable y la misma que
    // arrastra home_widget.
    implementation("androidx.glance:glance-appwidget:1.2.0")
    // WindowCompat.enableEdgeToEdge (MainActivity): existe desde la 1.17.0.
    implementation("androidx.core:core-ktx:1.17.0")

    // Tests JVM de la lógica del widget (QuePintar): sin Android.
    testImplementation("junit:junit:4.13.2")
}