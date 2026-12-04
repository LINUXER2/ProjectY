package com.jinn.projecty.settings

import android.content.Intent
import android.view.View
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.jinn.projecty.base.BaseFragment
import com.jinn.projecty.frameapi.service.IProfileService
import com.jinn.projecty.frameapi.service.ServiceManager
import com.jinn.projecty.settings.client.AidlClientManager
import com.jinn.projecty.settings.client.MessengerClientManager
import com.jinn.projecty.settings.databinding.SettingFragmentBinding
import com.jinn.projecty.settings.ktx.onClick
import com.jinn.projecty.settings.model.SettingViewModel
import com.jinn.projecty.settings.ui.CustomViewActivity
import com.jinn.projecty.utils.LogUtils
import kotlinx.coroutines.*

class SettingFragment : BaseFragment<SettingViewModel>(), CoroutineScope by MainScope() {

    companion object {
        fun newInstance() = SettingFragment()
        private const val TAG = "SettingFragment"
    }

    private lateinit var mViewBinding: SettingFragmentBinding


    private fun initView() {
        mViewBinding.button1.onClick(wait = 100) {
            activity?.let { it1 -> RestartActivity.launch(it1) }
        }


        mViewBinding.button2.onClick {
            mViewModel.insertStudentData()
            //mViewModel.queryContentProvider()
            mViewModel.queryAllStudent().observe(viewLifecycleOwner) {
                LogUtils.d(TAG, "getStudentLiveData,size:${it.size}")
            }
        }

        mViewBinding.button3.onClick {
            activity?.let { it1 -> AidlClientManager.bindService(it1) }
        }

        mViewBinding.button4.onClick {
            activity?.let { it1 ->
                MessengerClientManager.getInstance(it1).sendMessage()
            }
        }

        mViewBinding.button5.onClick {
            activity?.let { it1 ->
                val intent = Intent()
                intent.setClass(it1, CustomViewActivity::class.java)
                it1.startActivity(intent)
            }
        }

        mViewBinding.button6.onClick {
            mViewModel.getServerData()
            mViewModel.getServerData2()
        }

        mViewBinding.button7.onClick{
            this.activity?.let { it1 -> mViewModel.getRemoteView(it1) }
        }

        mViewBinding.button8.onClick {
            profileService()?.openProfilePage(requireContext())
        }

        mViewModel.getListLiveData().observe(viewLifecycleOwner) {
            LogUtils.d(TAG, "get data from server:${it.size}")
        }

        //入口可见时预热 Flutter 引擎，点击后直接进入已就绪的个人主页
        profileService()?.prewarm(requireContext())
    }

    /** 个人主页在 businessModule/profile，经 ServiceManager 路由，设置页不直接依赖该模块。 */
    private fun profileService(): IProfileService? {
        return ServiceManager.getInstance().getService(ServiceManager.SERVICE_BUSINESS_PROFILE)
    }

    override fun onBindViewModelFactory(): ViewModelProvider.Factory? {
        return null
    }

    override fun getLayoutId(): Int {
        return R.layout.setting_fragment
    }

    override fun initView(view: View) {
        mViewBinding = SettingFragmentBinding.bind(view)
        initView()
    }

    override fun onBindViewModel(): Class<SettingViewModel> {
        return SettingViewModel::class.java;
    }



}