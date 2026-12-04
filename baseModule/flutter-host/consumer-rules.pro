# Flutter embedding：插件注册与引擎装配存在反射调用，宿主开 R8 时必须保留
-dontwarn io.flutter.plugin.**
-dontwarn android.**

# https://github.com/flutter/flutter/issues/154580
-if class * implements io.flutter.embedding.engine.plugins.FlutterPlugin
-keep,allowshrinking,allowobfuscation class <1>

-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# 各业务模块的宿主 Fragment 由 FragmentManager 反射重建
-keep class * extends com.jinn.projecty.flutterhost.FlutterHostFragment { public <init>(); }
