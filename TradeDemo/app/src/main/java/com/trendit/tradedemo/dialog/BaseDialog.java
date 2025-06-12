package com.trendit.tradedemo.dialog;

import android.app.Dialog;
import android.content.Context;
import android.view.View;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.trendit.tradedemo.R;

/**
 * time 2018/4/13.
 *
 * @author panxing
 */

public class BaseDialog extends Dialog{


    private BaseDialog(@NonNull Context context) {
        super(context);
    }

    private BaseDialog(@NonNull Context context, int themeResId) {
        super(context, themeResId);
    }

    private BaseDialog(@NonNull Context context, boolean cancelable, @Nullable OnCancelListener cancelListener) {
        super(context, cancelable, cancelListener);
    }
    public static class Builder{
        private Builder mBuilder;
        private Context mContext;
        private BaseDialog dialog;
        private int layoutId;
        private boolean canCancel;
        private View contentView;
        public BaseDialog create() {
            dialog = new BaseDialog(mContext, R.style.MyDialog);
            dialog.setContentView(contentView);
            dialog.setCancelable(canCancel);
            return dialog;
        }
        public Builder(Context context){
            mContext = context;
        }
        public Builder setContentView(int layoutId){
            this.layoutId = layoutId;
            return this;
        }
        public Builder setContentView(View contentView){
            this.contentView = contentView;
            return this;
        }
        public Builder setCanCancel(boolean canCancel){
            this.canCancel = canCancel;
            return this;
        }
        public void show(){
            if (dialog!=null && !dialog.isShowing()){
                dialog.show();
            }
        }
        public void dismiss(){
            if (dialog!=null && dialog.isShowing()){
                dialog.dismiss();
            }
        }
    }
}
