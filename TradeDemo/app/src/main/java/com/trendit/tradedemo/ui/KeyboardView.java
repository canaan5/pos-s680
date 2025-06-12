package com.trendit.tradedemo.ui;

import android.content.Context;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.trendit.tradedemo.R;

public class KeyboardView extends LinearLayout implements View.OnClickListener{
    private static final int TAG_NUM = -1;
    private static final int NUM_CANCEL = -1;
    private static final int NUM_CONFIRM = -2;
    private OnInputListener inputListener;
    private byte[] pinPadKeyNums;
    private TextView btnOne;
    private TextView btnTwo;
    private TextView btnThree;
    private TextView btnFour;
    private TextView btnFive;
    private TextView btnSix;
    private TextView btnSeven;
    private TextView btnEight;
    private TextView btnNine;
    private TextView btnConfirm;
    private TextView btnCancel;
    private TextView btnZero;

    public void setInputListener(OnInputListener inputListener) {
        this.inputListener = inputListener;
    }

    public KeyboardView(@NonNull Context context) {
        super(context);
        init(context);
    }

    private void init(Context context) {
        LayoutInflater.from(context).inflate(R.layout.layout_base_keyboard, this, true);
        initView();
    }

    public void setPinPadKeyNums(byte[] pinPadKeyNums){
        this.pinPadKeyNums = pinPadKeyNums;
        resetKeyboardNum();
    }

    public KeyboardView(@NonNull Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context);
    }

    public KeyboardView(@NonNull Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
    }

    private void initView() {
        btnOne = findViewById(R.id.btn_one);
        btnTwo = findViewById(R.id.btn_two);
        btnThree = findViewById(R.id.btn_three);
        btnFour = findViewById(R.id.btn_four);
        btnFive = findViewById(R.id.btn_five);
        btnSix = findViewById(R.id.btn_six);
        btnSeven = findViewById(R.id.btn_seven);
        btnEight = findViewById(R.id.btn_eight);
        btnNine = findViewById(R.id.btn_nine);
        btnConfirm = findViewById(R.id.btn_confirm);
        btnCancel = findViewById(R.id.btn_cancel);
        btnZero = findViewById(R.id.btn_zero);
        resetKeyboardNum();
    }

    public void resetKeyboardNum(){
        if (pinPadKeyNums == null || pinPadKeyNums.length <= 0) {
            pinPadKeyNums = new byte[10];
            for (int i = 0; i < pinPadKeyNums.length ; i++) {
                pinPadKeyNums[i] = (byte) i;
            }
        }
        setTextAndTag(btnCancel, NUM_CANCEL);
        setTextAndTag(btnConfirm, NUM_CONFIRM);
        setTextAndTag(btnOne,pinPadKeyNums[1]);
        setTextAndTag(btnTwo,pinPadKeyNums[2]);
        setTextAndTag(btnThree,pinPadKeyNums[3]);
        setTextAndTag(btnFour,pinPadKeyNums[4]);
        setTextAndTag(btnFive,pinPadKeyNums[5]);
        setTextAndTag(btnSix,pinPadKeyNums[6]);
        setTextAndTag(btnSeven,pinPadKeyNums[7]);
        setTextAndTag(btnEight,pinPadKeyNums[8]);
        setTextAndTag(btnNine,pinPadKeyNums[9]);
        setTextAndTag(btnZero,pinPadKeyNums[0]);
    }

    private void setTextAndTag(TextView tvNum,int num){
        if (num != NUM_CONFIRM && num!= NUM_CANCEL){
            tvNum.setText(String.valueOf(num));
        }
        tvNum.setTag(TAG_NUM,num);
        tvNum.setOnClickListener(this);
    }

    @Override
    public void onClick(View v) {
        if (inputListener == null){
            return;
        }
        int num = (int) v.getTag(TAG_NUM);
        switch (num){
            case NUM_CANCEL:
                inputListener.onCancel();
                break;
            case NUM_CONFIRM:
                inputListener.onConfirm();
                break;
            default:
                inputListener.onInput(num);
                break;
        }
    }

    public interface OnInputListener{
        void onInput(int num);
        void onCancel();
        void onConfirm();
    }
}
