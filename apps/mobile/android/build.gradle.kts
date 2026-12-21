allprojects {
    repositories {
        google()
        mavenCentral()
        // 2GIS SDK .aar. Only ru.dgis.*: otherwise Gradle asks it for every
        // artifact (io.flutter too) and a slow 2GIS host fails the build.
        maven("https://artifactory.2gis.dev/sdk-maven-release") {
            content { includeGroupByRegex("ru\\.dgis\\..*") }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
