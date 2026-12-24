allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// Pin all Android library subprojects (Flutter plugins) to the host's installed
// SDK platform (android-37.0) and build-tools (36.0.0) AFTER their build.gradle
// evaluates, so plugins using `flutter.compileSdkVersion` (36) never fail or
// trigger extra SDK downloads onto /home.
subprojects {
    if (project.name != "app") {
        project.afterEvaluate {
            val ext = project.extensions.findByName("android")
            if (ext != null) {
                try {
                    ext.javaClass.methods
                        .firstOrNull {
                            it.name == "setCompileSdk" &&
                                it.parameterTypes.size == 1 &&
                                it.parameterTypes[0] == Int::class.javaObjectType
                        }
                        ?.invoke(ext, 37)
                } catch (_: Exception) {}
                try {
                    ext.javaClass.methods
                        .firstOrNull {
                            it.name == "setBuildToolsVersion" &&
                                it.parameterTypes.size == 1 &&
                                it.parameterTypes[0] == String::class.java
                        }
                        ?.invoke(ext, "36.0.0")
                } catch (_: Exception) {}
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
