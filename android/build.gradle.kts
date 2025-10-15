allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// ✅ Firebase & Google Services setup
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Google Services plugin
        classpath("com.google.gms:google-services:4.4.2")

        // Firebase Crashlytics plugin (optional, if needed)
        classpath("com.google.firebase:firebase-crashlytics-gradle:2.9.9")

        // Firebase Performance Monitoring plugin (optional)
        classpath("com.google.firebase:perf-plugin:1.4.2")
    }
}
