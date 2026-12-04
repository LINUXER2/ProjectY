package com.jinn.projecty.flutterhost

import android.content.Context
import android.os.Looper
import com.jinn.projecty.utils.LogUtils
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BinaryMessenger

/**
 * 全工程共享的 Flutter 引擎。
 *
 * 一个引擎对应一个 Dart isolate，所有 Flutter 业务模块复用同一个实例，不再各自起引擎。
 * 约束：引擎只能在主线程创建，且同一时刻只能 attach 一个 FlutterView。
 */
object FlutterEngineHost {

    const val ENGINE_ID = "projecty_shared_engine"

    private const val TAG = "FlutterEngineHost"

    /** Dart 入口执行前统一挂载的原生 channel 实现。 */
    private val bridges = mutableListOf<(BinaryMessenger) -> Unit>()

    /**
     * 业务模块注册自己的 MethodChannel 实现，需在引擎创建之前调用（一般放在模块服务的构造函数里）。
     *
     * 晚于 Dart 入口执行会拿到 MissingPluginException；引擎已存在时立即补挂，供后接入的模块使用。
     */
    @JvmStatic
    fun registerBridge(bridge: (BinaryMessenger) -> Unit) {
        bridges.add(bridge)
        FlutterEngineCache.getInstance().get(ENGINE_ID)?.let { engine ->
            bridge(engine.dartExecutor.binaryMessenger)
        }
    }

    /** 主线程调用：在当前消息队列空闲时预热引擎。 */
    @JvmStatic
    fun scheduleWarmUp(context: Context) {
        val appContext = context.applicationContext
        Looper.myQueue().addIdleHandler {
            ensure(appContext)
            false
        }
    }

    @JvmStatic
    fun ensure(context: Context) {
        if (FlutterEngineCache.getInstance().get(ENGINE_ID) != null) return
        val engine = FlutterEngine(context.applicationContext)
        val messenger = engine.dartExecutor.binaryMessenger
        bridges.forEach { it(messenger) }
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
        LogUtils.d(TAG, "flutter engine created")
    }
}
