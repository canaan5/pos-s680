package com.teqpace.kashpay_pos.utils;

import android.os.Handler;
import android.os.Message;

/**
 * Created by Administrator on 2015/9/16.
 */
public class HandlerUtils {

    /**
     * 释放Handler
     *
     * @param handler
     */
    public static void releaseHandler(Handler handler) {
        if (handler != null) {
            handler.removeCallbacksAndMessages(null);
        }
    }

    /**
     * Handler通知
     *
     * @param handler
     * @param what
     * @param obj
     */
    public static void handleSendMessage(Handler handler, int what, Object obj) {
        if (handler != null) {
            Message message = handler.obtainMessage(what, obj);
            handler.sendMessage(message);
        }
    }

    /**
     * Handler延时通知
     *
     * @param handler
     * @param what
     * @param obj
     * @param delayMillis
     */
    public static void handleSendMessageDelayed(Handler handler, int what, Object obj, long delayMillis) {
        if (handler != null) {
            Message message = handler.obtainMessage(what, obj);
            handler.sendMessageDelayed(message, delayMillis);
        }
    }

    /**
     * Handler延时通知，并清除之前的消息，保留最新一条消息
     * @param handler
     * @param what
     * @param obj
     * @param delayMillis
     */
    public static void handleSendMessageDelayedLatest(Handler handler, int what, Object obj, long delayMillis) {
        if (handler != null) {
            handler.removeMessages(what);
            Message message = handler.obtainMessage(what, obj);
            handler.sendMessageDelayed(message, delayMillis);
        }
    }
}
