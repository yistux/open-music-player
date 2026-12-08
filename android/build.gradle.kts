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

// Workaround for plugins that predate AGP 7's mandatory `namespace` field
// (e.g. on_audio_query_android, archived upstream — see ADR-001 in
// openspec/changes/local-library-playback/design.md). Reads the legacy
// `package` attribute from each plugin's own AndroidManifest.xml and uses it
// as the namespace when the plugin's build.gradle doesn't declare one.
subprojects {
    val injectNamespaceIfMissing = {
        val androidExtension = extensions.findByName("android") as? com.android.build.gradle.BaseExtension
        if (androidExtension != null && androidExtension.namespace == null) {
            val manifestFile = file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                val packageAttr = Regex("package=\"([^\"]+)\"").find(manifestFile.readText())
                if (packageAttr != null) {
                    androidExtension.namespace = packageAttr.groupValues[1]
                }
            }
        }
    }
    // :app is eagerly evaluated above via evaluationDependsOn(":app"), so
    // afterEvaluate would throw for it — run immediately for already-evaluated
    // projects, defer for the rest.
    if (state.executed) {
        injectNamespaceIfMissing()
    } else {
        afterEvaluate { injectNamespaceIfMissing() }
    }
}

// Workaround for plugins whose build.gradle predates AGP's modern Java/Kotlin
// compileOptions defaults (e.g. on_audio_query_android, built against AGP
// 4.1.3/Kotlin 1.6.10 — see ADR-001). Without an explicit target, their Java
// compile task defaults to 1.8 while the project's Kotlin tasks target JVM
// 17, which Gradle rejects as inconsistent. Force both to 17 for every
// Android library subproject.
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.gradle.BaseExtension> {
            compileOptions {
                sourceCompatibility = JavaVersion.VERSION_17
                targetCompatibility = JavaVersion.VERSION_17
            }
        }
    }
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
