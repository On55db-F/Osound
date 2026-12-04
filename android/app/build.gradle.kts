plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing key (official builds only). GitHub Actions decodes the
// keystore from the repository secrets and passes its path and passwords
// through these environment variables. The same key must sign every release:
// Android only installs an update signed with the key of the installed app,
// and the built-in updater checks it too. Without these variables (local
// builds, forks), release builds are signed with the debug key.
val releaseKeystore = System.getenv("OSOUND_KEYSTORE_PATH")
    ?.takeIf { it.isNotBlank() }
    ?.let { file(it) }
    ?.takeIf { it.exists() }

android {
    namespace = "org.osound.osound"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "org.osound.osound"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // audio_service/just_audio: Android 7.0+ recommended (audio offload from 10).
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseKeystore != null) {
            create("release") {
                storeFile = releaseKeystore
                storePassword = System.getenv("OSOUND_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("OSOUND_KEY_ALIAS")
                keyPassword = System.getenv("OSOUND_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // No release key in the repository (open source project).
            //  - Official builds: the release key from the environment (above).
            //  - Otherwise: signed with the DEBUG key => the APK produced by
            //    `flutter build apk --release` installs directly.
            //  - Truly UNSIGNED APK (to sign yourself with apksigner,
            //    or for F-Droid):
            //      cd android && ./gradlew assembleRelease -Punsigned=true
            //    -> build/app/outputs/apk/release/app-release-unsigned.apk
            signingConfig = when {
                project.hasProperty("unsigned") -> null
                releaseKeystore != null -> signingConfigs.getByName("release")
                else -> signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("com.github.teamnewpipe:newpipeextractor:v0.27.1")

    // Ajoutez ici votre dépendance ou module local d'extracteur (PipePipe / NewPipeExtractor) :
    // implementation(project(":pipepipe-extractor"))
    // ou une dépendance Maven/JitPack compatible avec votre projet.
}
