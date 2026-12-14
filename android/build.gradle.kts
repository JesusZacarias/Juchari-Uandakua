allprojects {
    repositories {
        google()
        mavenCentral()
    }
    configurations.configureEach {
        resolutionStrategy.eachDependency {
            // integration_test del SDK declara versiones dinámicas. Fijamos las
            // versiones compatibles ya resueltas para hacer reproducible el build.
            // Revisar estos valores al actualizar el SDK de pruebas.
            if (requested.group == "androidx.test" &&
                requested.name in listOf("runner", "rules") &&
                requested.version == "1.2+") {
                useVersion("1.2.0")
            }
            if (requested.group == "androidx.test.espresso" &&
                requested.name == "espresso-core" && requested.version == "3.3+") {
                useVersion("3.3.0")
            }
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
