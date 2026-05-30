# Garder la bibliothèque TWA intacte
-keep class com.google.androidbrowserhelper.** { *; }
-keep class androidx.browser.** { *; }

# Garder les annotations AndroidX
-keepattributes *Annotation*

# Éviter les avertissements sur les classes manquantes
-dontwarn com.google.androidbrowserhelper.**
