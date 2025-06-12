package com.trendit.tradedemo;

import android.app.Application;

/**
 * Created by PVer on 2017/12/27
 */

public class BaseApplication extends Application{


    private static BaseApplication instance;

    @Override
    public void onCreate() {
        super.onCreate();
        instance = this;
    }


    public static BaseApplication getInstance() {
        return instance;
    }

}
