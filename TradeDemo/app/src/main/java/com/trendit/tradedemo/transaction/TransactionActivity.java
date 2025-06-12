package com.trendit.tradedemo.transaction;

import android.app.Activity;
import android.os.Bundle;
import androidx.annotation.Nullable;
import android.text.TextUtils;
import android.view.View;
import android.widget.EditText;
import android.widget.TextView;

import com.trendit.tradedemo.R;
import com.trendit.tradedemo.constants.Constants;
import com.trendit.tradedemo.ui.PasswordKeyboardView;
import com.trendit.tradedemo.ui.PasswordView;
import com.trendit.tradedemo.ui.TitleBar;
import com.trendit.tradedemo.utils.ToastUtils;

import butterknife.BindView;
import butterknife.ButterKnife;
import butterknife.Unbinder;

/**
 * @author panxing
 * @date 18/3/27
 * 输密码界面
 */
public class TransactionActivity extends Activity implements PasswordKeyboardView.PasswordListener {
    @BindView(R.id.password_keyboard)
    PasswordKeyboardView passwordKeyboard;
    @BindView(R.id.password_view)
    PasswordView passwordView;
    @BindView(R.id.title_bar)
    TitleBar titleBar;
    @BindView(R.id.et_pay_amount_integer)
    EditText etPayAmountInteger;
    @BindView(R.id.et_pay_amount_decimal)
    EditText etPayAmountDecimal;
    @BindView(R.id.tv_card_num)
    TextView tvCardNum;
    private String mPayMoney;
    private Unbinder binder;
    private String psw;
    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_transaction);
        binder = ButterKnife.bind(this);
        initView();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        binder.unbind();
    }

    private void initView() {
        titleBar.setTitle(getString(R.string.input_psw));
        passwordKeyboard.setPasswordListener(this);
        //从上级界面获取到卡号
        String cardNumber = getIntent().getStringExtra(Constants.CARD_NUMBER);
        if (!TextUtils.isEmpty(cardNumber) && cardNumber.length() > 0) {
            StringBuilder cardNumSb = new StringBuilder();
            String start = cardNumber.substring(0, 6);
            String end = cardNumber.substring(cardNumber.length() - 4, cardNumber.length());
            cardNumSb.append(start);
            cardNumSb.append("****");
            cardNumSb.append(end);
            tvCardNum.setText(cardNumSb.toString());
        }
        //从上级界面获取付款金额
        mPayMoney = getIntent().getStringExtra(Constants.PAY_MONEY);
        if (mPayMoney!=null){
            String[] split = mPayMoney.split("\\.");
            //切割字符串
            if (split.length <= 1) {
                etPayAmountInteger.setText(mPayMoney);
                etPayAmountDecimal.setVisibility(View.GONE);
            } else {
                etPayAmountInteger.setText(split[0]);
                String decimals = "." + split[1];
                etPayAmountDecimal.setVisibility(View.VISIBLE);
                etPayAmountDecimal.setText(decimals);
            }
        }
    }

    @Override
    public void onAffirm() {
        //TODO 确认付款
    }

    @Override
    public void onPasswordChange(String psw) {
        passwordView.setPsw(psw);
        this.psw = psw;
    }

    @Override
    public void onCancel() {
        finish();
    }
}
