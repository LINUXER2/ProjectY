package com.jinn.projecty.profile.api

import android.content.Context
import android.content.Intent
import com.jinn.projecty.frameapi.service.IProfileService
import com.jinn.projecty.profile.ProfileActivity
import com.jinn.projecty.profile.ProfileFlutterEngine

/**
 * profile 模块对外暴露的服务实现，类名登记在 `ServiceManager` 中由反射加载。
 */
class ProfileService : IProfileService {

    override fun openProfilePage(context: Context) {
        context.startActivity(Intent(context, ProfileActivity::class.java))
    }

    override fun prewarm(context: Context) {
        ProfileFlutterEngine.scheduleWarmUp(context)
    }

    override fun init() {
        //引擎在 prewarm 或首次进入页面时创建，无需应用启动期初始化
    }
}
