package com.jinn.projecty.flutterhost

import android.content.Context
import io.flutter.embedding.android.FlutterFragment

/**
 * Flutter 页面的原生宿主基类，内容全部由 Flutter 渲染。
 *
 * 复用 [FlutterEngineHost.ENGINE_ID] 的共享引擎：引擎创建成本远高于 Fragment，
 * 每次进入页面都重建引擎会有明显白屏等待。子类只需声明自己是哪个页面。
 */
abstract class FlutterHostFragment : FlutterFragment() {

    override fun onAttach(context: Context) {
        FlutterEngineHost.ensure(context.applicationContext)
        super.onAttach(context)
    }

    override fun getCachedEngineId(): String = FlutterEngineHost.ENGINE_ID

    override fun shouldDestroyEngineWithHost(): Boolean = false
}
