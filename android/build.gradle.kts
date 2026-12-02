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

    // AGP can leave a stale class in bundleLibRuntimeToDir output directories.
    // Clearing only that task's output immediately before bundling prevents
    // SerializableChange conflicts from being reused across builds.
    tasks.matching {
        it.name.startsWith("bundleLibRuntimeToDir")
    }.configureEach {
        doFirst {
            outputs.files.forEach { output ->
                project.delete(output)
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
