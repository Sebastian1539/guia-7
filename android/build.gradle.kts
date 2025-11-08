plugins {
    // Mantén los plugins que ya tengas (ej: org.jetbrains.kotlin.jvm, etc.)
    id("com.google.gms.google-services") version "4.4.4" apply false
}

buildscript {
    // si tu proyecto lo usa, puedes dejarlo o eliminar si ya gestionas todo con plugins {}
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
