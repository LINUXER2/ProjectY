package com.jinn.projecty.profile

import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity

/**
 * 个人主页的页面入口，承载 Flutter 实现的 [ProfileFragment]。
 *
 * 由其它模块经 `IProfileService.openProfilePage` 打开，调用方不需要依赖本模块。
 */
class ProfileActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.profile_activity)
        if (savedInstanceState == null) {
            supportFragmentManager.beginTransaction()
                .replace(R.id.profile_container, ProfileFragment())
                .commit()
        }
        supportActionBar?.setDisplayHomeAsUpEnabled(true)
    }

    override fun onSupportNavigateUp(): Boolean {
        finish()
        return true
    }
}
