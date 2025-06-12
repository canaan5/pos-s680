package com.teqpace.kashpay_pos.helper;

import android.util.Log;

/**
 * Created by Canaan on 2019/02/27.
 * @author Eanaan Etai
 * SDK Logger
 */

public class Logger {

    public static final String TAG = "KOLOMONI::::::: " ;

    private static StackTraceElement getCallerStackTraceElement() {
        return Thread.currentThread().getStackTrace()[4];
    }

    private static String newTag(StackTraceElement caller) {
        String callerClazzName = caller.getClassName();
        callerClazzName = callerClazzName.substring(callerClazzName.lastIndexOf(".") + 1);
        //caller.getMethodName()
        //caller.getLineNumber()
        return TAG+"_"+callerClazzName ;
    }

    public static void debug(String msg){
//        if(TMConfig.getInstance().isDebug()){
            Log.i(TAG, msg);
//        }
    }

    public static void error(String msg){
        Log.e(TAG , msg);
    }
}
