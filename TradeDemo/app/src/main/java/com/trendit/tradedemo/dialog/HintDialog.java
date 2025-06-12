package com.trendit.tradedemo.dialog;

import android.animation.ObjectAnimator;
import android.app.Dialog;
import android.content.Context;
import androidx.annotation.NonNull;
import android.view.LayoutInflater;
import android.view.View;
import android.view.animation.LinearInterpolator;
import android.widget.ImageView;
import android.widget.TextView;

import com.trendit.tradedemo.R;


/**
 * time 2018/4/13.
 * @author panxing
 */

public class HintDialog extends Dialog{

    private ObjectAnimator objectAnimator;
    private TextView tvHint;

    public HintDialog(@NonNull Context context) {
        super(context);
    }

    public HintDialog(@NonNull Context context, int themeResId) {
        super(context, themeResId);
        setCancelable(false);
        View view = LayoutInflater.from(context).inflate(R.layout.dialog_hint, null, false);
        ImageView ivLoading = view.findViewById(R.id.iv_loading);
        tvHint = view.findViewById(R.id.tv_hint);
        objectAnimator = ObjectAnimator.ofFloat(ivLoading, "rotation", 0f, 360f);
        objectAnimator.setDuration(1000);
        objectAnimator.setInterpolator(new LinearInterpolator());
        objectAnimator.setRepeatCount(ObjectAnimator.INFINITE);
        objectAnimator.setRepeatMode(ObjectAnimator.RESTART);
        objectAnimator.start();
        setContentView(view);
    }
    public void setMsg(String msg){
        tvHint.setText(msg);
    }
    public void clearAnim(){
        objectAnimator.cancel();
    }
}
