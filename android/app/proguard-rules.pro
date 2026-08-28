# ============================================================
# ML Kit Text Recognition - R8 Rules
# ============================================================

# Keep ML Kit Text Recognition classes
-keep class com.google.mlkit.vision.text.** { *; }

# Keep Flutter ML Kit Text Recognition plugin
-keep class com.google_mlkit_text_recognition.** { *; }

# Keep ML Kit GenAI classes
-keep class com.google.mlkit.genai.** { *; }

# Keep Google ML Kit common classes
-keep class com.google.mlkit.common.** { *; }

# Keep annotations
-keepattributes *Annotation*

# Keep generic signatures
-keepattributes Signature

# Do not fail R8 because optional ML Kit language recognizer
# classes are not included in the final APK.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
