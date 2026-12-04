# Flutter embedding：插件注册与引擎装配存在反射调用，宿主开 R8 时必须保留
-dontwarn io.flutter.plugin.**
-dontwarn android.**

# https://github.com/flutter/flutter/issues/154580
-if class * implements io.flutter.embedding.engine.plugins.FlutterPlugin
-keep,allowshrinking,allowobfuscation class <1>

-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Navigation 通过类名反射实例化宿主 Fragment
-keep class com.jinn.projecty.profile.ProfileFragment { public <init>(); }
