plugins {
    id("com.android.application")
}

android {
    namespace = "net.mobiledevops.sample"
    compileSdk {
        version = release(37) {
            minorApiLevel = 2
        }
    }
    buildToolsVersion = "37.0.0"

    defaultConfig {
        applicationId = "net.mobiledevops.sample"
        minSdk = 24
        targetSdk = 37
        versionCode = 1
        versionName = "1.0"
    }

    // Runs the aidl binary from the SDK build-tools, not only tools bundled with AGP.
    buildFeatures {
        aidl = true
    }
}
