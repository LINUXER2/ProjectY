package com.jinn.projecty.profile

import android.content.Context
import io.flutter.embedding.android.FlutterFragment

/**
 * 个人主页的宿主 Fragment，内容全部由 Flutter 渲染。
 *
 * 复用 [ProfileFlutterEngine.ENGINE_ID] 对应的缓存引擎：引擎创建成本远高于 Fragment，
 * 每次进入页面都重建引擎会有明显白屏等待。
 */
class ProfileFragment : FlutterFragment() {

    override fun onAttach(context: Context) {
        ProfileFlutterEngine.ensure(context.applicationContext)
        super.onAttach(context)
    }

    override fun getCachedEngineId(): String = ProfileFlutterEngine.ENGINE_ID

    override fun shouldDestroyEngineWithHost(): Boolean = false
}
