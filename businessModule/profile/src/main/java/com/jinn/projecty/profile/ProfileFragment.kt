package com.jinn.projecty.profile

import com.jinn.projecty.flutterhost.FlutterHostFragment

/**
 * 个人主页的宿主 Fragment，引擎与 Flutter 挂载逻辑见 [FlutterHostFragment]。
 *
 * 数据桥接由 [com.jinn.projecty.profile.api.ProfileService] 在引擎创建前注册。
 */
class ProfileFragment : FlutterHostFragment()
