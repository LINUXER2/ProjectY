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
| 混合开发 | Flutter add-to-app（个人主页，Flutter 3.32.8 / embedding v2） |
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
│   └── databases          # Room 数据库
└── businessModule         # 业务模块
    ├── main               # 新闻主页（NewsApi、BusinessMainService）
    ├── video              # 视频流
    ├── profile            # 个人主页（Flutter add-to-app，原生提供 ProfileActivity 宿主与 IProfileService 路由）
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
  `.android/include_flutter.groovy` 注入 `:flutter` 库工程；`businessModule/profile` 本身仍是普通
  Android library，内部由 `ProfileActivity` 承载 `ProfileFragment`（继承 `FlutterFragment`，复用缓存引擎）。
- 入口在**设置页的「个人主页（Flutter）」按钮**，不是底部 Tab：`SettingFragment` 通过
  `ServiceManager.getService(SERVICE_BUSINESS_PROFILE)` 拿到 `IProfileService` 调 `openProfilePage()`，
  设置页不依赖 profile 模块；同一接口在页面可见时调 `prewarm()`，用首帧后的空闲时机预热引擎。
- 数据通过 MethodChannel `com.jinn.projecty/profile`（`getProfile` / `getContents`）由原生提供，
  Dart 侧不感知数据来源。
- 固定使用 Flutter 3.32.8（见 `flutter/.fvmrc`）：3.35 的 Gradle 插件用到了 `filePermissions` 等
  Gradle 8.6+ API，与本工程 Gradle 8.2 / AGP 8.2.2 不兼容，升级 Flutter 需要连带升级 Gradle。
