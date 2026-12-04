package com.jinn.projecty.frameapi.service;

import android.app.Service;
import android.content.Context;
import android.util.Log;

import com.jinn.projecty.frameapi.interfaces.IServiceInterface;

import java.lang.reflect.Constructor;
import java.util.HashMap;
import java.util.Map;

/**
 * Created by jinnlee on 2021/1/19.
 */
public class ServiceManager {
    private static ServiceManager sInstance;
    private HashMap<String, IServiceInterface> mModuleServices = new HashMap<>();
    public static final String SERVICE_MAIN_APP = "mainapp";
    public static final String SERVICE_BUSSINESS_MAIN="businessMain";
    public static final String SERVICE_BUSINESS_VIDEO ="businessVideo";
    public static final String SERVICE_BUSINESS_SETTINGS="businessSettings";
    public static final String SERVICE_BUSINESS_PROFILE="businessProfile";

    private ServiceManager(){

    }

    public static ServiceManager getInstance(){
        if(sInstance==null){
            synchronized (Service.class){
                if(sInstance==null){
                    sInstance = new ServiceManager();
                }
            }
        }
        return sInstance;
    }

    /**
     * 反射load各个module，获取构造函数
     * @param context
     */
    public void loadServices(Context context){
         HashMap<String,String>hashMap =new HashMap<>();
         hashMap.put(SERVICE_MAIN_APP,"com.jinn.projecty.api.MainAppService");
         hashMap.put(SERVICE_BUSSINESS_MAIN,"com.jinn.projecty.main.api.BusinessMainService");
         hashMap.put(SERVICE_BUSINESS_PROFILE,"com.jinn.projecty.profile.api.ProfileService");

         for(Map.Entry entry : hashMap.entrySet()){
             String key = (String)entry.getKey();
             String className = (String)entry.getValue();
             Class clazz = null;
             try {
                 clazz = Class.forName(className);
             }catch (ClassNotFoundException e){
                 clazz = null;
                 Log.d("jinn","class not found,"+e.toString());
             }
             if(clazz == null){
                 //单个模块未参与编译时跳过，否则后面的服务都注册不上
                 continue;
             }

             try {
                 Constructor constructor = clazz.getConstructor(Context.class);
                 constructor.setAccessible(true);
                 IServiceInterface iServiceInterface = (IServiceInterface)constructor.newInstance(context);
                 mModuleServices.put(key,iServiceInterface);
                 continue;
             } catch (Exception e) {
                 Log.d("jinn","class not found 2,"+e.toString());
             }

             try {
                 IServiceInterface iServiceInterface =(IServiceInterface) clazz.newInstance();
                 mModuleServices.put(key,iServiceInterface);
             }catch (Exception e){
                 Log.d("jinn","class not found 3,"+e.toString());
             }

         }
    }



    public <T extends IServiceInterface> T getService(String key){
        return (T)mModuleServices.get(key);
    }

}
