package com.trendit.tradedemo.ui;


import android.content.Context;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.FrameLayout;

import com.trendit.tradedemo.BaseApplication;
import com.trendit.tradedemo.R;

import java.util.ArrayList;
import java.util.List;

/**
 * @author panxing
 */
public class PasswordKeyboardView extends FrameLayout implements View.OnClickListener {
    private List<String> data;
    public static final String CLEAR = BaseApplication.getInstance().getString(R.string.clear);
    public static final String CANCLE = BaseApplication.getInstance().getString(R.string.cancel_deal);
    public static final int KEYBORAD_AFFRIM = 11;
    public static final int KEYBORAD_0 = 10;
    public static final int KEYBORAD_CANCLE = 9;
    public static final int KEYBORAD_9 = 8;
    public static final int KEYBORAD_8 = 7;
    public static final int KEYBORAD_7 = 6;
    public static final int KEYBORAD_6 = 5;
    public static final int KEYBORAD_5 = 4;
    public static final int KEYBORAD_4 = 3;
    public static final int KEYBORAD_3 = 2;
    public static final int KEYBORAD_2 = 1;
    public static final int KEYBORAD_1 = 0;
    public static final int TRUE_LENGTH = 6;
    public static final int MAX_PSW_NUM = 12;
    private StringBuilder psw = new StringBuilder();
    private PasswordAdapter passwordAdapter;
    private PasswordListener passwordListener;

    public void setPasswordListener(PasswordListener passwordListener) {
        this.passwordListener = passwordListener;
    }

    public PasswordKeyboardView(@NonNull Context context) {
        super(context);
        init(context);
    }

    public PasswordKeyboardView(@NonNull Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context);
    }

    public PasswordKeyboardView(@NonNull Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
    }

    private void init(Context context) {
        LayoutInflater.from(context).inflate(R.layout.weight_password_keyboard,this);
        getData();
        passwordAdapter = new PasswordAdapter();
        RecyclerView recyclerView = findViewById(R.id.recycler_view_password_keyboard);
        recyclerView.setLayoutManager(new GridLayoutManager(context,3));
        recyclerView.setAdapter(passwordAdapter);
    }


    @Override
    public void onClick(View v) {
        int position = (int) v.getTag();
        switch (position){
            case KEYBORAD_AFFRIM:
                if (psw.length() >= TRUE_LENGTH) {
                    passwordListener.onAffirm();
                }
                break;
            case KEYBORAD_CANCLE:
                if (psw.length()==0) {
                    passwordListener.onCancel();
                }else {
                    psw.deleteCharAt(psw.length()-1);
                    passwordListener.onPasswordChange(psw.toString());
                }
                onPswLengthChange();
                break;
            default:
                if (psw.length() >= MAX_PSW_NUM){
                    return;
                }
                psw.append(data.get(position));
                passwordListener.onPasswordChange(psw.toString());
                onPswLengthChange();
                break;
        }

    }

    private void onPswLengthChange(){
        passwordAdapter.notifyItemChanged(KEYBORAD_AFFRIM);
        passwordAdapter.notifyItemChanged(KEYBORAD_CANCLE);
    }

    class PasswordAdapter extends RecyclerView.Adapter<PasswordAdapter.PasswordViewHolder>{

        @Override
        public PasswordViewHolder onCreateViewHolder(ViewGroup parent, int viewType) {
            return new PasswordViewHolder(LayoutInflater.from(getContext()).inflate(R.layout.item_password_keyboard,parent,false));
        }

        @Override
        public void onBindViewHolder(final PasswordViewHolder holder, final int position) {
            holder.btKeyboard.setTag(position);
            holder.btKeyboard.setOnClickListener(PasswordKeyboardView.this);
            switch (position){
                case KEYBORAD_AFFRIM:
                    holder.btKeyboard.setText(data.get(position));
                    holder.btKeyboard.setTextSize(getResources().getDimensionPixelSize(R.dimen.txt_13_sp));
                    if (psw.length() >= TRUE_LENGTH){
                        holder.btKeyboard.setTextColor(getColor(R.color.psw_keyboard_affirm));
                        holder.btKeyboard.setClickable(true);
                    }else {
                        holder.btKeyboard.setTextColor(getColor(R.color.psw_keyboard_useless_affirm));
                        holder.btKeyboard.setClickable(false);
                    }
                    break;
                case KEYBORAD_CANCLE:
                    holder.btKeyboard.setTextSize(getResources().getDimensionPixelSize(R.dimen.txt_8_sp));
                    holder.btKeyboard.setTextColor(getColor(R.color.psw_keyboard_clear));
                    holder.btKeyboard.setOnLongClickListener(new OnLongClickListener() {
                        @Override
                        public boolean onLongClick(View v) {
                            if ((int)holder.btKeyboard.getTag()==KEYBORAD_CANCLE){
                                if (psw.length()!=0){
                                    psw.delete(0,psw.length());
                                    passwordListener.onPasswordChange(psw.toString());
                                    onPswLengthChange();
                                }
                            }
                            return false;
                        }
                    });
                    if (psw.length() == 0){
                        holder.btKeyboard.setText(CANCLE);
                    }else {
                        holder.btKeyboard.setText(CLEAR);
                    }
                    break;
                default:
                    holder.btKeyboard.setText(data.get(position));
                    break;
            }

        }

        @Override
        public int getItemCount() {
            return data.size();
        }

        class PasswordViewHolder extends RecyclerView.ViewHolder{
            Button btKeyboard;
            PasswordViewHolder(View itemView) {
                super(itemView);
                btKeyboard = itemView.findViewById(R.id.bt_keyboard);
            }
        }
    }

    private void getData(){
        data = new ArrayList<>();
        for (int i = 1; i < 10; i++) {
            data.add(String.valueOf(i));
        }
        data.add(BaseApplication.getInstance().getString(R.string.cancel_deal));
        data.add("0");
        data.add(BaseApplication.getInstance().getString(R.string.confirm));
    }

    private int getColor(int colorResId){
        return getContext().getResources().getColor(colorResId);
    }

    public interface PasswordListener{
        /**
         * 键盘确认按钮被触发
         */
        void onAffirm();

        /**
         *  密码变更触发
         * @param psw 密码
         */
        void onPasswordChange(String psw);
        /**
         * 取消
         */
        void onCancel();
    }

}
