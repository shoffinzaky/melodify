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

subprojects {
    val configureNamespace = Action<Project> {
        if (plugins.hasPlugin("com.android.library") || plugins.hasPlugin("com.android.application")) {
            val android = extensions.findByName("android")
            if (android != null) {
                try {
                    val getNamespace = android.javaClass.getMethod("getNamespace")
                    val currentNamespace = getNamespace.invoke(android)
                    if (currentNamespace == null || currentNamespace.toString().isEmpty()) {
                        // Parse the package attribute from AndroidManifest.xml if available
                        var packageNamespace: String? = null
                        val manifestFile = file("src/main/AndroidManifest.xml")
                        if (manifestFile.exists()) {
                            val contents = manifestFile.readText()
                            val matcher = java.util.regex.Pattern.compile("package=\"([^\"]+)\"").matcher(contents)
                            if (matcher.find()) {
                                packageNamespace = matcher.group(1)
                            }
                        }

                        val fallbackNamespace = packageNamespace ?: "com.melodify.fallback.${name.replace("-", "_").replace(".", "_")}"
                        val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                        setNamespace.invoke(android, fallbackNamespace)
                        logger.quiet("Melodify build patch: Injected namespace '$fallbackNamespace' into project '$name'")
                    }
                } catch (e: Exception) {
                    // Ignore
                }
            }
        }
    }
    if (state.executed) {
        configureNamespace.execute(this)
    } else {
        afterEvaluate {
            configureNamespace.execute(this)
        }
    }

    // Aligns JVM Target Compatibility between Java and Kotlin tasks dynamically
    tasks.configureEach {
        if (this.javaClass.name.contains("KotlinCompile")) {
            try {
                val android = project.extensions.findByName("android")
                if (android != null) {
                    val compileOptions = android.javaClass.getMethod("getCompileOptions").invoke(android)
                    val targetJavaVersion = compileOptions.javaClass.getMethod("getTargetCompatibility").invoke(compileOptions)
                    if (targetJavaVersion != null) {
                        val targetVersionString = targetJavaVersion.toString()
                        val kotlinOptions = this.javaClass.getMethod("getKotlinOptions").invoke(this)
                        val setJvmTarget = kotlinOptions.javaClass.getMethod("setJvmTarget", String::class.java)
                        setJvmTarget.invoke(kotlinOptions, targetVersionString)
                        logger.quiet("Melodify build patch: Aligned Kotlin JVM target '$targetVersionString' with Java compatibility in project '${project.name}' for task '${this.name}'")
                    }
                }
            } catch (e: Exception) {
                // Ignore if method not found
            }
        }
    }
}


tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
