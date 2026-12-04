package com.jinn.projecty.profile

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * 个人主页的原生数据桥。
 *
 * Dart 侧只依赖 [CHANNEL] 的方法契约，不感知数据来源；接入真实账号/内容接口时替换
 * [profile] 与 [contents] 的实现即可，Flutter 侧无需改动。
 */
object ProfileBridge {

    const val CHANNEL = "com.jinn.projecty/profile"

    private const val PAGE_SIZE = 6

    /** Dart 侧未传 tab 时的默认内容分类。 */
    private const val TAB_ARTICLE = "article"

    /** 演示数据源固定页数，返回空页即表示没有更多。 */
    private const val MAX_PAGE = 3

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getProfile" -> result.success(profile())
                "getContents" -> result.success(
                    contents(
                        tab = call.argument<String>("tab") ?: TAB_ARTICLE,
                        page = call.argument<Int>("page") ?: 0,
                    ),
                )
                else -> result.notImplemented()
            }
        }
    }

    private fun profile(): Map<String, Any> = mapOf(
        "nickname" to "jinnlee",
        "uid" to "10086",
        "bio" to "客户端 / 架构与性能",
        "avatarUrl" to "",
        "following" to 28,
        "followers" to 1024,
        "likes" to 3680,
    )

    /** @return 该页内容列表，空列表表示没有更多数据。 */
    private fun contents(tab: String, page: Int): List<Map<String, Any>> {
        if (page >= MAX_PAGE) return emptyList()
        val offset = page * PAGE_SIZE
        return (0 until PAGE_SIZE).map { index ->
            val position = offset + index
            mapOf(
                "id" to "$tab-$position",
                "title" to "$tab 标题 $position",
                "coverUrl" to "",
                "readCount" to (position + 1) * 137,
            )
        }
    }
}
