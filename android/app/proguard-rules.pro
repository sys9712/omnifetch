# Keep youtubedl-android, Jackson, and Apache Commons reflection classes
-keep class com.yausername.** { *; }
-keep class com.fasterxml.jackson.** { *; }
-keep class org.apache.commons.** { *; }
-keep class org.tukaani.** { *; }
-keep class com.omnifetch.** { *; }

-dontwarn com.yausername.**
-dontwarn com.fasterxml.jackson.**
-dontwarn org.apache.commons.**
-dontwarn org.tukaani.**
