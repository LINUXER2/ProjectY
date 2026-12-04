package com.jinn.projecty.frameapi.service;

import android.content.Context;

import com.jinn.projecty.frameapi.interfaces.IServiceInterface;

/**
 * business-profile module 对外提供的接口。
 *
 * 个人主页由 Flutter 实现，宿主页面在 profile 模块内部；调用方（如设置页）只依赖本接口，
 * 不感知 Flutter 引擎与 Activity 的存在。
 */
public interface IProfileService extends IServiceInterface {

    /** 打开个人主页。 */
    void openProfilePage(Context context);

    /** 预热 Flutter 引擎，调用方在入口可见时提前触发，避免首次进入等待引擎创建。 */
    void prewarm(Context context);
}
