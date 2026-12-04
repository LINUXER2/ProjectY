# ProjectY
平时的一些代码练习
整体使用MVVM的设计思想搭配模块化架构仿新闻客户端

- 包名：`com.jinn.projecty`
- 语言：Kotlin 为主，框架层部分 Java
- 定位：学习/实验性质的架构 Demo，非生产应用

## 技术栈

| 分类 | 技术 |
|---|---|
| 架构 | MVVM、模块化（app / frame-api / baseModule / businessModule） |
| UI | Material Design、ViewBinding、Navigation (2.3.5)、Lottie |
| 网络 | Retrofit 2.9.0 + converter-gson / adapter-rxjava2、OkHttp logging-interceptor |
| 异步 | Kotlin Coroutines（1.7.0）+ lifecycle-runtime-ktx |
| 存储 | Room 2.6.1（协程查询）、MMKV |
| 播放器 | GSYVideoPlayer 7.0.1、ExoPlayer (cn.jiajunhui:exoplayer) |
| 混合开发 | Flutter add-to-app（个人主页，Flutter 3.32.8 / embedding v2，全工程共享单引擎） |
| 构建 | AGP 8.2.2、Gradle 8.2，`config.gradle` 统一收敛 SDK 版本与依赖声明 |

编译目标：compileSdk/targetSdk 34，minSdk 26，Java 8。

## 模块结构

```
ProjectY
├── app                    # 壳工程：MyApplication / SplashActivity / MainActivity
├── frame-api              # 框架层：ServiceManager、模块服务接口、BaseApplication
├── baseModule             # 基础能力
│   ├── base               # 基础类、MVVM 支撑
│   ├── network            # 网络封装（Retrofit BaseResponse 封装）
│   ├── utils              # 工具集
│   ├── res                # 公共资源
│   ├── widgets            # 自定义控件
│   ├── flutter-host       # Flutter 共享引擎宿主（全工程唯一依赖 :flutter 的模块）
│   └── databases          # Room 数据库
└── businessModule         # 业务模块
    ├── main               # 新闻主页（NewsApi、BusinessMainService）
    ├── video              # 视频流
    ├── profile            # 个人主页（Flutter 实现，原生提供 ProfileActivity 宿主与 IProfileService 路由）
    └── settings           # 设置页
```

另含独立的 `baseModule/plugins` 子工程（独立 Gradle 构建），用于插件化/动态加载实验。

## 核心设计

### 1. 模块间通信：反射式服务路由

`frame-api` 定义服务接口（`IMainAppService`、`IBusinessMainService` 等），`ServiceManager` 通过类名反射加载各模块的实现（如 `com.jinn.projecty.main.api.BusinessMainService`），业务模块之间不直接依赖，只依赖接口所在框架层。

### 2. 动态加载实验

在 `ServiceManager` 路由之外，项目还尝试过 ClassLoader 动态加载 View、ContentProvider 注册 App 前后台监听等插件化手段（见 `baseModule/plugins` 与提交历史）。

### 3. 统一依赖管理

根目录 `config.gradle` 集中声明所有第三方库版本，各模块通过 `rootProject.ext.dependencies.xxx` 引用，避免版本漂移。

## 构建与运行

```bash
# 需要本地 Android SDK（local.properties 中指定 sdk.dir）
# 首次克隆或切换 Flutter 版本后，先生成 :flutter 工程胶水（.android 不入库）
# 必须用 fvm 且在该目录下执行：.fvmrc 锁 3.32.8，裸 flutter 可能是其它版本
cd businessModule/profile/flutter && fvm flutter pub get && cd ../../..
./gradlew :app:assembleDebug
```

仓库使用阿里云 Maven 镜像 + google()/mavenCentral()，无需额外私有源。

### 个人主页（Flutter add-to-app）

- `businessModule/profile/flutter/` 是 `flutter create -t module` 产物，`settings.gradle` 通过它的
  `.android/include_flutter.groovy` 注入 `:flutter` 库工程。全工程只有 `baseModule/flutter-host`
  依赖 `:flutter`：`FlutterEngineHost` 负责创建/缓存唯一共享引擎，`FlutterHostFragment` 是各 Flutter
  页面的宿主基类。业务模块（如 profile）只写一个空的 `ProfileFragment : FlutterHostFragment` 加一个
  Activity，不再各自起引擎。
- 入口在**设置页的「个人主页（Flutter）」按钮**，不是底部 Tab：`SettingFragment` 通过
  `ServiceManager.getService(SERVICE_BUSINESS_PROFILE)` 拿到 `IProfileService` 调 `openProfilePage()`，
  设置页不依赖 profile 模块；同一接口在页面可见时调 `prewarm()`，用首帧后的空闲时机预热引擎。
- 数据通过 MethodChannel `com.jinn.projecty/profile`（`getProfile` / `getContents`）由原生提供，
  Dart 侧不感知数据来源。模块用 `FlutterEngineHost.registerBridge { ... }` 登记自己的 channel，
  `ProfileService` 在构造函数里登记（应用启动期、引擎创建之前）——晚于 Dart 入口执行会得到
  `MissingPluginException`。
- 再加一个 Flutter 业务模块时：在同一个 Flutter module 里加 Dart 分包，新建的 Android 模块依赖
  `:baseModule:flutter-host`、继承 `FlutterHostFragment`、登记自己的 channel。**不要**再开第二个
  Flutter module——`.android/include_flutter.groovy` 把工程名写死成 `:flutter`，且一个引擎只能加载
  一份 Dart 快照，第二个 module 必然要第二个引擎。
- 固定使用 Flutter 3.32.8（见 `flutter/.fvmrc`）：3.35 的 Gradle 插件用到了 `filePermissions` 等
  Gradle 8.6+ API，与本工程 Gradle 8.2 / AGP 8.2.2 不兼容，升级 Flutter 需要连带升级 Gradle。
- **debug 包刻意关掉 Impeller**（`baseModule/flutter-host/src/debug/AndroidManifest.xml`）：模拟器上
  Impeller 走软件 OpenGLES，首帧要编译整套渲染管线，实测首次进入个人页主线程被占满约 7 秒
  （`Skipped 411 frames`），回退 Skia 后同一操作 `Displayed +541ms`。release 不加这条，保持默认
  Impeller；真机 release 的实际开销本仓库还没测过（release 未配签名，装不上设备）。
