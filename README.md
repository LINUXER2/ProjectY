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
| 构建 | AGP 7.2.2、Gradle，`config.gradle` 统一收敛 SDK 版本与依赖声明 |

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
./gradlew :app:assembleDebug
```

仓库使用阿里云 Maven 镜像 + google()/mavenCentral()，无需额外私有源。
