package com.trendit.tradedemo.ui;

import android.content.Context;
import android.graphics.Rect;
import androidx.annotation.Nullable;
import android.text.method.TransformationMethod;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.trendit.tradedemo.R;



/**
 * @author PVer
 */
public class PasswordView extends LinearLayout{

    private EditText edPsw;
    private TextView tvPswNum;
    private TextView tvHint;

    public PasswordView(Context context) {
        super(context);
        init(context);
    }

    public PasswordView(Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context);
    }

    public PasswordView(Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
    }

    private void init(Context context) {
        LayoutInflater.from(context).inflate(R.layout.weight_password_view,this,true);
        edPsw = findViewById(R.id.ed_psw);
        tvPswNum = findViewById(R.id.tv_psw_num);
        tvHint = findViewById(R.id.tv_hint);
        edPsw.setTransformationMethod(new TransformationMethod() {
            @Override
            public CharSequence getTransformation(CharSequence source, View view) {
                return new MyPswChar(source);
            }

            @Override
            public void onFocusChanged(View view, CharSequence sourceText, boolean focused, int direction, Rect previouslyFocusedRect) {

            }
        });
    }

    class MyPswChar implements CharSequence{
        private CharSequence charSequence;

        MyPswChar(CharSequence source) {
            this.charSequence = source;
        }

        @Override
        public int length() {
            return charSequence.length();
        }

        @Override
        public char charAt(int index) {
            return '●';
        }

        @Override
        public CharSequence subSequence(int start, int end) {
            return charSequence.subSequence(start,end);
        }
    }

    public void setPsw(String psw){
        if (psw.length()==0){
            tvPswNum.setVisibility(GONE);
            tvHint.setVisibility(VISIBLE);
        }else {
            tvPswNum.setVisibility(VISIBLE);
            tvHint.setVisibility(GONE);
        }
        edPsw.setText(psw);
        tvPswNum.setText(String.valueOf(psw.length()));
    }

}
