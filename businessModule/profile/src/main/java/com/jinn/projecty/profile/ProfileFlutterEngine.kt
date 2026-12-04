package com.jinn.projecty.profile

import android.content.Context
import android.os.Looper
import com.jinn.projecty.utils.LogUtils
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * 个人主页 Flutter 引擎的创建与缓存。
 *
 * 引擎只能由主线程创建（embedding 内部有 UI 线程断言），所以预热挂在 idle 上，
 * 避免挤占首帧；`ProfileActivity` finish 后引擎仍留在缓存里，下次进入直接复用。
 */
object ProfileFlutterEngine {

    const val ENGINE_ID = "projecty_profile_engine"

    private const val TAG = "ProfileFlutterEngine"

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
        val appContext = context.applicationContext
        val engine = FlutterEngine(appContext)
        ProfileBridge.attach(engine.dartExecutor.binaryMessenger)
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
        LogUtils.d(TAG, "flutter engine created")
    }
}
