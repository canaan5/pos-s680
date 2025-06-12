/*
 * Copyright (c) 2011-2015. ShenZhen iBOXPAY Information Technology Co.,Ltd.
 *
 * All right reserved.
 *
 * This software is the confidential and proprietary
 * information of iBoxPay Company of China.
 * ("Confidential Information"). You shall not disclose
 * such Confidential Information and shall use it only
 * in accordance with the terms of the contract agreement
 * you entered into with iBoxpay inc.
 * ConnectorView.java ,Created by: wangxiunian ,2015-02-12 19:47:44 ,lastModified:2015-02-12 19:47:44
 */

package com.trendit.tradedemo.ui;

import android.content.Context;
import android.util.AttributeSet;
import android.view.animation.Animation;
import android.view.animation.TranslateAnimation;
import androidx.appcompat.widget.AppCompatTextView;
import com.trendit.tradedemo.R;


/**
 * connector button  in keyboardFragment
 * when button clicked it will start to connect box
 */
public class BoxConnectorView extends AppCompatTextView {
    public static final int STATUS_CONNECT_WAITING = 1;
    public static final int STATUS_CONNECTED_BT = 2;
    public static final int STATUS_CONNECTED_AD = 3;
    public static final int STATUS_CONNECTED_NO_SN = 4;

    private static final int STATUS_IC_MOVING = 1;
    private static final int STATUS_IC_HALF = 2;
    private static final int STATUS_IC_SHOW = 3;

    private boolean isAnimating = false; // if this view is in animating we couldn't click this view
    private int mConnectStatus = STATUS_CONNECT_WAITING;
    private int mIcMovingStatus;
    private int width;
    private int height;

    public BoxConnectorView(final Context context, final AttributeSet attrs) {
        super(context, attrs);
        setBackgroundResource(R.drawable.btn_connect_add_selector);
    }

    @Override
    protected void onLayout(boolean changed, int left, int top, int right, int bottom) {
        super.onLayout(changed, left, top, right, bottom);
        this.width = right - left;
        this.height = bottom - top;
    }

    //@Override
    //public void layout(int l, int t, int r, int b) {
    //    if (isAnimating) {
    //        return;
    //    }
    //
    //    super.layout(l, t, r, b);
    //}

    public void onConnectedState(int connectypeType) {
        if (mConnectStatus != connectypeType && connectypeType == STATUS_CONNECTED_BT) {
            setText(R.string.connected_by_bluetooth);
            setBackgroundResource(R.drawable.btn_connect_bluetooth_selector);
            showAndHideHalf();
        } else if (mConnectStatus != connectypeType && connectypeType == STATUS_CONNECTED_AD) {
            setText(R.string.connected_by_audio);
            setBackgroundResource(R.drawable.btn_connect_audio_selector);
            showAndHideHalf();
        } else if (connectypeType == STATUS_CONNECT_WAITING) {
            setBackgroundResource(R.drawable.btn_connect_selector);
            setText(R.string.connect_immediately);
            resetPosition();
            if (mConnectStatus != STATUS_CONNECT_WAITING) {
                showAll();
            }
        } else if (connectypeType == STATUS_CONNECTED_NO_SN) {
            setBackgroundResource(R.drawable.btn_connect_add_selector);
            setText(R.string.connect_add_device);
            resetPosition();
        }
        mConnectStatus = connectypeType;
    }

    public void showAll() {
        if (!isAnimating) {
            isAnimating = true;
            resetPosition();
            postDelayed(new Runnable() {
                @Override
                public void run() {
                    showHalf();
                }
            }, 1000);
        }
    }

    public void showAndHideHalf() {
        if (!isAnimating) {
            isAnimating = true;
            resetPosition();
            postDelayed(new Runnable() {
                @Override
                public void run() {
                    hideHalf(width);
                }
            }, 1000);
        }
    }

    private void resetPosition() {
        mIcMovingStatus = STATUS_IC_SHOW;
        layout(0, getTop(), width, getTop() + height);
    }

    private void hideHalf(final int width) {
        TranslateAnimation animation = new TranslateAnimation(0, (0 - width / 2) + 5, 0, 0);
        animation.setDuration(2000);
        animation.setFillAfter(true);
        animation.setAnimationListener(new Animation.AnimationListener() {
            @Override
            public void onAnimationStart(Animation animation) {
            }

            @Override
            public void onAnimationEnd(Animation animation) {
                //  layout((0 - width / 2) + 5, getTop(), width / 2 + 5, getBottom());

                isAnimating = false;
                mIcMovingStatus = STATUS_IC_HALF;
            }

            @Override
            public void onAnimationRepeat(Animation animation) {

            }
        });

        startAnimation(animation);
    }

    private void showHalf() {
        TranslateAnimation animation = new TranslateAnimation((0 - width / 2) + 5, 0, 0, 0);
        animation.setDuration(1000);
        animation.setFillAfter(true);
        animation.setAnimationListener(new Animation.AnimationListener() {
            @Override
            public void onAnimationStart(Animation animation) {
                mIcMovingStatus = STATUS_IC_MOVING;
            }

            @Override
            public void onAnimationEnd(Animation animation) {
                isAnimating = false;
                mIcMovingStatus = STATUS_IC_SHOW;
            }

            @Override
            public void onAnimationRepeat(Animation animation) {

            }
        });

        startAnimation(animation);
    }
}
