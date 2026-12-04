package com.jinn.projecty.profile.api

import android.content.Context
import android.content.Intent
import com.jinn.projecty.flutterhost.FlutterEngineHost
import com.jinn.projecty.frameapi.service.IProfileService
import com.jinn.projecty.profile.ProfileActivity
import com.jinn.projecty.profile.ProfileBridge

/**
 * profile 模块对外暴露的服务实现，类名登记在 `ServiceManager` 中由反射加载。
 */
class ProfileService : IProfileService {

    init {
        //ServiceManager 在应用启动时构造本类，此时引擎尚未创建，先把个人页的 channel 登记进宿主
        FlutterEngineHost.registerBridge { messenger -> ProfileBridge.attach(messenger) }
    }

    override fun openProfilePage(context: Context) {
        context.startActivity(Intent(context, ProfileActivity::class.java))
    }

    override fun prewarm(context: Context) {
        FlutterEngineHost.scheduleWarmUp(context)
    }

    override fun init() {
        //引擎由使用方按需创建，应用启动期不做初始化
    }
}
