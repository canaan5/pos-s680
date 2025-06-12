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
 */

package com.trendit.tradedemo.ui;

import android.annotation.TargetApi;
import android.content.Context;
import android.graphics.Typeface;
import android.media.AudioManager;
import android.media.SoundPool;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;


import com.trendit.tradedemo.R;
import com.trendit.tradedemo.utils.HandlerUtils;
import com.trendit.tradedemo.utils.ToastUtils;

import org.javia.arity.Symbols;
import org.javia.arity.SyntaxException;

import java.util.Locale;


public class CashReckonNumericKeyboardLayout extends LinearLayout {
    private final static int INPUT_MODE_NORMAL = 0;
    private final static int INPUT_MODE_CALCULATE = 1;
    private final static int INPUT_MODE_WAITING_PAY = 2;
    private int mCurrentMode = INPUT_MODE_NORMAL;

    private android.widget.FrameLayout mDeleteImgBtn;
    private StringBuffer mAmountText;
    private StringBuffer mCalculateText;
    private OnKeyboardInputListener mInputListener;
    private OnPaymentButtonClickListener mPaymentButtonListener;
    private Symbols mSymbols = new Symbols();
    private Typeface mFace;
    private SoundPool sp;//声明一个SoundPool
    private int music;//定义一个整型用load（）；来设置suondID

    @Override
    public boolean isInEditMode() {
        return true;
    }

    public CashReckonNumericKeyboardLayout(Context context) {
        this(context, null);
    }

    public CashReckonNumericKeyboardLayout(Context context, AttributeSet attrs) {
        this(context, attrs, 0);
    }

    @TargetApi(11)
    public CashReckonNumericKeyboardLayout(Context context, AttributeSet attrs, int defStyle) {
        super(context, attrs, defStyle);
        init(context);
    }

    public void setOnKeyboardInputListener(OnKeyboardInputListener listener) {
        this.mInputListener = listener;
    }

    public void setOnPaymentButtonClickListener(OnPaymentButtonClickListener listener) {
        this.mPaymentButtonListener = listener;
    }

    private void init(Context context) {
        setOrientation(VERTICAL);
        LayoutInflater.from(context).inflate(R.layout.layout_numeric_cash_reckon_keyboard, this, true);
        mFace = Typeface.createFromAsset(context.getAssets(), "font/Roboto-Thin.ttf");
        mAmountText = new StringBuffer();
        mCalculateText = new StringBuffer();

        sp= new SoundPool(10, AudioManager.STREAM_SYSTEM, 5);//第一个参数为同时播放数据流的最大个数，第二数据流类型，第三为声音质量
        music = sp.load(context, R.raw.click_sound, 1); //把你的声音素材放到res/raw里，第2个参数即为资源文件，第3个为音乐的优先级

        setListener(this,
                R.id.btn_one,
                R.id.btn_two,
                R.id.btn_three,
                R.id.btn_four,
                R.id.btn_five,
                R.id.btn_six,
                R.id.btn_seven,
                R.id.btn_eight,
                R.id.btn_nine,
                R.id.btn_zero,
                R.id.imgBtn_del,
                R.id.btn_dot
        );

        mDeleteImgBtn = this.findViewById(R.id.imgBtn_del);
        mDeleteImgBtn.setOnLongClickListener(new OnLongClickListener() {
            @Override
            public boolean onLongClick(View v) {
                clearZero();
                return true;
            }
        });
    }

    private OnClickListener mOnNumberClick = new OnClickListener() {

        @Override
        public void onClick(View v) {
//            if (Utils.isFastDoubleClick()) {
//                return;
//            }
            int id = v.getId();
            sp.play(music, 1, 1, 0, 0, 1);
            switch (id) {
                case R.id.btn_one:
                    insert('1');
                    break;
                case R.id.btn_two:
                    insert('2');
                    break;
                case R.id.btn_three:
                    insert('3');
                    break;
                case R.id.btn_four:
                    insert('4');
                    break;
                case R.id.btn_five:
                    insert('5');
                    break;
                case R.id.btn_six:
                    insert('6');
                    break;
                case R.id.btn_seven:
                    insert('7');
                    break;
                case R.id.btn_eight:
                    insert('8');
                    break;
                case R.id.btn_nine:
                    insert('9');
                    break;
                case R.id.btn_zero:
                    insert('0');
                    break;
                case R.id.btn_dot:
                    insert('.');
                    break;
                case R.id.imgBtn_del://删除
                    onDelete();
                    break;
                default:
                    break;
            }
        }
    };

    private void setListener(View v, int... viewIds) {
        for (int id : viewIds) {
            View iView = v.findViewById(id);
            if (iView instanceof TextView) {
                setViewTypeface((TextView) iView);
            }
            iView.setOnClickListener(mOnNumberClick);
        }
    }

    public void setViewTypeface(TextView tv) {
//        tv.setTypeface(mFace);
    }

    private boolean passInputFilter(String input) {
        if (TextUtils.isEmpty(input)) {
            return true;
        }

        if (!input.contains(".")) {
            return input.length() < 7;
        } else {
            String[] sub = input.split("\\.");
            return input.length() < 10 && (sub.length < 2 || sub[1].length() < 2);
        }
    }

    private void insert(char value) {
        if (!checkValid(value)) {
            return;
        }
        if ('+' == value) {
            if (mAmountText.length() == 0 && mCalculateText.length() == 0
                    || TextUtils.equals("0", mAmountText) || TextUtils.equals("0.0",
                    mAmountText) || TextUtils.equals("0.", mAmountText) || isTooManyPlus()) {
                return;
            }

            if ('+' == (mCalculateText.charAt(mCalculateText.length() - 1))) {
                return;
            }

            if (mCalculateText.indexOf("+") > 0) {
                onDynamicCalculate();
            }

            mCalculateText.append(value);
            mCurrentMode = INPUT_MODE_CALCULATE;
        } else if ('.' == value) {
            if (mCurrentMode == INPUT_MODE_NORMAL) {
                if (mAmountText.length() > 0 && mAmountText.indexOf(".") < 0) {
                    mAmountText.append(value);
                    mCalculateText.append(value);
                } else if (mAmountText.length() == 0) {
                    mAmountText.append('0');
                    mAmountText.append('.');
                    mCalculateText.append('0');
                    mCalculateText.append('.');
                }
            } else if (mCurrentMode == INPUT_MODE_CALCULATE) {
                if (mCalculateText.length() > 0 &&
                        '+' == (mCalculateText.charAt(mCalculateText.length() - 1))) {
                    return;
                } else if (mCalculateText.length() > 0) {
                    String[] array = mCalculateText.toString().split("\\+");
                    String endNumerical = array[array.length - 1];
                    if (!endNumerical.contains(".")) {
                        mCalculateText.append(value);
                    }
                }
            }
        } else {
            if (mCurrentMode == INPUT_MODE_NORMAL) {
                if (TextUtils.isEmpty(mAmountText.toString()) && value == '0') {
                    return;
                }

                if (passInputFilter(mAmountText.toString())) {
                    mAmountText.append(value);
                    mCalculateText.append(value);
                }
            } else if (mCurrentMode == INPUT_MODE_CALCULATE) {
                if (mCalculateText.length() > 0 &&
                        '+' == (mCalculateText.charAt(mCalculateText.length() - 1))) {
                    mCalculateText.append(value);
                } else if (mCalculateText.length() > 0) {
                    String[] array = mCalculateText.toString().split("\\+");
                    String endNumerical = array[array.length - 1];
                    if (passInputFilter(endNumerical)) {
                        mCalculateText.append(value);
                    }
                } else {
                    mCalculateText.append(value);
                }
            } else if (mCurrentMode == INPUT_MODE_WAITING_PAY) {

            }

            // 自动执行计算
//            HandlerUtils.handleSendMessageDelayedLatest(getInternalHandler(), MESSAGE_POST_PLUS, null, 2000);
            HandlerUtils.handleSendMessage(getInternalHandler(), MESSAGE_POST_PLUS, null);
        }

        if (mInputListener == null) {
            return;
        }

        if (mCurrentMode == INPUT_MODE_NORMAL) {
            mInputListener.onAmountInput(mAmountText.toString());
        } else if (mCurrentMode == INPUT_MODE_CALCULATE) {
            mInputListener.onCalculate(mCalculateText.toString());
        }
    }

    private boolean checkValid(char value) {
        if (((mCurrentMode == INPUT_MODE_NORMAL) && '0' == value)) {
            if ("0".equals(mAmountText.toString()) || "0.0".equals(mAmountText.toString())) {
                return false;
            }
        } else if (mCurrentMode == INPUT_MODE_CALCULATE) {
            if ('0' == value && mCalculateText.toString().endsWith("+0")) {
                return false;
            }
        }

        return true;
    }

    private void onDelete() {
        if (mCalculateText.length() == 0) {
            return;
        }

        if (mCurrentMode == INPUT_MODE_NORMAL) {
            if (mAmountText.length() > 0) {
                mAmountText.delete(mAmountText.length() - 1, mAmountText.length());
                mCalculateText.delete(mCalculateText.length() - 1, mCalculateText.length());
                if(mCalculateText.toString().equals("0")){
                    onClear();
                }
            }

            if (TextUtils.isEmpty(mAmountText)) {
                if (mInputListener != null) mInputListener.onAmountDelete("0");
                return;
            }

            if (mInputListener != null) mInputListener.onAmountDelete(mAmountText.toString());
        } else {
            mCurrentMode = INPUT_MODE_CALCULATE;
            if (mCalculateText.length() > 0 &&
                    '+' == mCalculateText.charAt(mCalculateText.length() - 1)) {
                mCalculateText = mCalculateText.delete(mCalculateText.length() - 1, mCalculateText.length());

            }

            if (mCalculateText.length() > 0) {
                String[] values = mCalculateText.toString().split("\\+");
                if (values.length == 1) {
                    onClear();
                } else {
                    mCalculateText
                            .delete(mCalculateText.length() - (values[values.length - 1].length()),
                                    mCalculateText.length());
                    if (mInputListener != null) mInputListener.onCalculateDelete(mCalculateText.toString());
                    onDynamicCalculate();
                }
            }
        }
    }

    public void clearZero() {
        onClear();
    }

    private void onClear() {
        mCurrentMode = INPUT_MODE_NORMAL;
        mAmountText.delete(0, mAmountText.length());
        mCalculateText.delete(0, mCalculateText.length());
        if (mInputListener != null) mInputListener.onClear();
    }

    private void onDynamicCalculate() {
        String result = calculateResult();
        mAmountText.delete(0, mAmountText.length());
        mAmountText.append(result);
        if (mInputListener != null) mInputListener.onDynamicCalculate(result);
    }

    private void onEqual() {
        onEqual(true);
    }

    private void onEqual(boolean needChangeCurrentMode) {
        String result = calculateResult();
        if(result.equals("0")) {
            mAmountText.delete(0, mAmountText.length());
            mCalculateText.delete(0, mCalculateText.length());//修复输入0.0，缓存不清空问题
            if (mInputListener != null) mInputListener.onEqual(result);
            return;
        } else {
            if(needChangeCurrentMode) {
                mCurrentMode = INPUT_MODE_WAITING_PAY;
            }
        }
        if (mCalculateText.length() > 0 && '+' == mCalculateText.charAt(mCalculateText.length()
                - 1)) {
            mCalculateText.delete(mCalculateText.length() - 1,
                    mCalculateText.length());
        }
        if (mInputListener != null) mInputListener.onEqual(result);
        mAmountText.delete(0, mAmountText.length());
        mAmountText.append(result);
    }

    private String calculateResult() {
        String temp = mCalculateText.toString();
        double value;

        if (TextUtils.isEmpty(temp)) {
            return "0";
        }

        if ('+' == temp.charAt(temp.length() - 1)) {
            temp = temp.substring(0, temp.length() - 1);
        }

        String result = "0";
        try {
            value = mSymbols.eval(temp);
            for (int precision = 10; precision > 6; precision--) {
                result = tryFormattingWithPrecision(value, precision);
                if (result.length() <= 10) {
                    break;
                }
            }
        } catch (SyntaxException e) {
            e.printStackTrace();
        }
        return result;
    }

    private String tryFormattingWithPrecision(double value, int precision) {
        // The standard scientific formatter is basically what we need. We will
        // start with what it produces and then massage it a bit.
        String result = String.format(Locale.US, "%" + 10 + "." + precision + "g", value);
        String mantissa;
        String exponent = null;

        int e = result.indexOf('e');
        if (e != -1) {
            mantissa = result.substring(0, e);

            // Strip "+" and unnecessary 0's from the exponent
            exponent = result.substring(e + 1);
            if (exponent.startsWith("+")) {
                exponent = exponent.substring(1);
            }
            exponent = String.valueOf(Integer.parseInt(exponent));
        } else {
            mantissa = result;
        }

        int period = mantissa.indexOf('.');
        if (period == -1) {
            period = mantissa.indexOf(',');
        }
        if (period != -1) {
            // Strip trailing 0's
            while (mantissa.length() > 0 && mantissa.endsWith("0")) {

                mantissa = mantissa.substring(0, mantissa.length() - 1);
            }
            if (mantissa.length() == period + 1) {
                mantissa = mantissa.substring(0, mantissa.length() - 1);
            }
        }

        if (exponent != null) {
            result = mantissa + 'e' + exponent;
        } else {
            result = mantissa;
        }

        return result;
    }


    private boolean isTooManyPlus() {
        String calculateStr = mCalculateText.toString();
        int count = 0;
        if (!TextUtils.isEmpty(calculateStr)) {
            count = calculateStr.split("[+]").length;
        }
        if (count > 19) {
            ToastUtils.showToast(getContext().getString(R.string.too_many_plus_tip));
            return true;
        } else {
            return false;
        }
    }

    public interface OnKeyboardInputListener {
        void onAmountInput(String amount);

        void onCalculate(String value);

        void onCalculateDelete(String result);

        void onAmountDelete(String result);

        void onClear();

        void onAmountLimit();

        void onDynamicCalculate(String result);

        void onEqual(String result);
    }

    public interface OnPaymentButtonClickListener {
        void onSwipeCardPaymentClicked(View view);

        void onWeChatQrCodePaymentClicked(View view);

        void onAliPayQrcodePaymentClicked(View view);
    }

    private Handler getInternalHandler() {
        synchronized (CashReckonNumericKeyboardLayout.class) {
            if (sHandler == null) {
                sHandler = new InternalHandler();
            }
            return sHandler;
        }
    }

    private class InternalHandler extends Handler {
        public InternalHandler() {
            super(Looper.getMainLooper());
        }

        @SuppressWarnings({"unchecked", "RawUseOfParameterizedType"})
        @Override
        public void handleMessage(Message msg) {
            switch (msg.what) {
                case MESSAGE_POST_PLUS:
                    if (mCalculateText.indexOf("+") > 0) {
                        onDynamicCalculate();
                    }
                    break;
                default:
                    break;
            }
        }
    }

    private InternalHandler sHandler;
    private static final int MESSAGE_POST_PLUS = 0x01;

    public InternalHandler getHandler() {
        return sHandler;
    }
}