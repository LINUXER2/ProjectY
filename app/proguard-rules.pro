# ===== 反射实例化：BaseApplication / ServiceManager 中按类名加载 =====
-keep class com.jinn.projecty.main.MainApplication { *; }
-keep class com.jinn.projecty.network.NetWorkApplication { *; }
-keep class com.jinn.projecty.api.MainAppService { *; }
-keep class com.jinn.projecty.main.api.BusinessMainService { *; }
-keep class com.jinn.projecty.profile.api.ProfileService { *; }

# 模块通信接口
-keep interface com.jinn.projecty.frameapi.interfaces.** { *; }

# ===== Gson 实体：未使用 @SerializedName，反序列化依赖字段名 =====
-keep class com.jinn.projecty.main.bean.** { *; }

# ===== 反射实例化：Navigation / ViewModelProvider =====
-keepclassmembers class * extends androidx.fragment.app.Fragment {
    public <init>();
}
-keepclassmembers class * extends androidx.lifecycle.ViewModel {
    <init>();
}

# ===== WebView JS 接口：按方法名反射调用 =====
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# ===== 自定义 View：布局 XML 反射实例化 =====
-keep public class * extends android.view.View {
    public <init>(android.content.Context);
    public <init>(android.content.Context, android.util.AttributeSet);
    public <init>(android.content.Context, android.util.AttributeSet, int);
}

# ===== AIDL =====
-keep class com.jinn.projecty.settings.IMyAidlInterface { *; }
-keep class com.jinn.projecty.settings.IMyAidlInterface$Stub { *; }
-keep class com.jinn.projecty.settings.IMyAidlInterface$Stub$Proxy { *; }

# ===== Retrofit：R8 full mode 会剥离未 keep 项的泛型 Signature，导致 Unable to create call adapter =====
-keep interface * { @retrofit2.http.* <methods>; }

# ===== androidx.navigation：运行时反射读取 @Navigator.Name，R8 会剥离注解导致启动崩溃 =====
# java.lang.IllegalArgumentException: No @Navigator.Name annotation found for ...
-keepattributes *Annotation*,Signature
-keep @interface androidx.navigation.Navigator$Name { *; }
-keep @androidx.navigation.Navigator$Name class * { *; }

# ===== 保留行号，便于线上堆栈定位 =====
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
