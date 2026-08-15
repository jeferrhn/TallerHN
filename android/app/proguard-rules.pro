# =====================================================================
# Reglas de ProGuard/R8 para el build de RELEASE (minifyEnabled activado
# en android/app/build.gradle.kts). Sin estas reglas, R8 puede eliminar
# u ofuscar clases que varias dependencias necesitan en tiempo de
# ejecución (aunque el código Dart nunca las nombre directamente).
# =====================================================================

# Flutter Play Store Split (deferred components) — Flutter embebe
# referencias a estas clases aunque el proyecto no las use; sin esta
# regla, R8 puede fallar el build con "Missing class
# com.google.android.play.core...".
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Firebase (Auth, Firestore, Storage, Messaging) y Google Play Services
# — usan reflection/serialización interna en varias partes.
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Google Sign-In
-keep class com.google.android.gms.auth.** { *; }

# flutter_local_notifications
-keep class com.dexterous.** { *; }

# Los modelos propios de la app (lib/Models) se serializan a mano con
# fromJson/toJson — no dependen de reflection, pero se protegen igual
# por si acaso.
-keep class com.example.proyecto_movil2.** { *; }
