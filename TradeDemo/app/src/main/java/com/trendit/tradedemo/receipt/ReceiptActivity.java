package com.trendit.tradedemo.receipt;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import androidx.annotation.Nullable;
import android.text.TextUtils;
import android.view.View;
import android.widget.TextView;
import android.widget.EditText;
import android.widget.Toast;

import com.trendit.tradedemo.R;
import com.trendit.tradedemo.constants.Constants;
import com.trendit.tradedemo.payment.PaymentActivity;
import com.trendit.tradedemo.ui.CashReckonNumericKeyboardLayout;
import com.trendit.tradedemo.ui.TitleBar;
import com.trendit.tradedemo.utils.Phrase;
import com.trendit.tradedemo.utils.StringUtil;

import butterknife.BindView;
import butterknife.ButterKnife;
/**
 * @author panxing
 * @date 2018/3/27
 * 收款界面
 */
public class ReceiptActivity extends Activity {

    @BindView(R.id.title_bar)
    TitleBar titleBar;
    @BindView(R.id.et_pay_amount_integer)
    EditText etPayAmountInteger;
    @BindView(R.id.et_pay_amount_decimal)
    EditText etPayAmountDecimal;
    @BindView(R.id.ll_numeric_keyboard)
    CashReckonNumericKeyboardLayout llNumericKeyboard;
    @BindView(R.id.bt_affirm_receipt)
    TextView btAffirmReceipt;
    private String mPayMoney;
    private static final int MAX_MONEY_NUM = 9;
    private static final char POINT = '.';

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_receipt);
        ButterKnife.bind(this);
        init();
    }

    private void init() {
        titleBar.setTitle(getResources().getString(R.string.receipt));
        llNumericKeyboard.setOnKeyboardInputListener(mOnKeyboardInputListener);
        btAffirmReceipt.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (mPayMoney == null || getString(R.string.money_0).equals(mPayMoney)) {
                    showToast(R.string.error_money_no_zero);
                    return;
                }
                if (mPayMoney.indexOf(getString(R.string.point)) > 0) {
                    int pos = mPayMoney.indexOf(getString(R.string.point));
                    int wei = mPayMoney.substring(pos, mPayMoney.length() - 1).length();
                    if (wei == 0) {
                        showToast(R.string.error_money);
                        return;
                    }
                    double d = Double.parseDouble(mPayMoney);
                    if (d == 0) {
                        showToast(R.string.error_money_no_zero);
                        return;
                    }
                }
                Intent intent = new Intent();
                intent.setClass(ReceiptActivity.this, PaymentActivity.class);
                Bundle bundle = new Bundle();
                bundle.putString(Constants.PAY_MONEY, mPayMoney);
                intent.putExtras(bundle);
                startActivity(intent);
            }
        });
        disableBtAffirm();
    }


    /**
     * 键盘操作监听器
     */
    CashReckonNumericKeyboardLayout.OnKeyboardInputListener mOnKeyboardInputListener = new CashReckonNumericKeyboardLayout.OnKeyboardInputListener() {

        @Override
        public void onAmountInput(String amount) {
            showContent(amount);
        }

        @Override
        public void onCalculate(String value) {

        }

        @Override
        public void onCalculateDelete(String result) {

        }

        @Override
        public void onAmountDelete(String result) {
            showContent(result);
        }

        @Override
        public void onClear() {
            etPayAmountInteger.setText(Phrase.from(getString(R.string.input_pay_amount_intger)).put("value", "0").format());
            etPayAmountDecimal.setVisibility(View.GONE);
            etPayAmountDecimal.setText("");
            mPayMoney = "0";
            disableBtAffirm();
        }

        @Override
        public void onAmountLimit() {

        }

        @Override
        public void onDynamicCalculate(String result) {
            showContent(result);
        }

        @Override
        public void onEqual(String result) {
            showContent(result);
        }
    };

    private void showContent(String amount) {
        if (TextUtils.isEmpty(amount)) {
            mPayMoney = "0";
            disableBtAffirm();
            return;
        }
        if (StringUtil.toFenByYuan(amount).length() > MAX_MONEY_NUM) {
            showToast(R.string.amount_too_large);
            return;
        }
        String[] value = amount.split("\\.");
        if (value.length>1){
            enableBtAffirm();
            etPayAmountInteger.setVisibility(View.VISIBLE);
            etPayAmountDecimal.setVisibility(View.VISIBLE);
            etPayAmountInteger.setText(Phrase.from(getString(R.string.input_pay_amount_intger)).put("value", value[0]).format());
            etPayAmountDecimal
                    .setText(Phrase.from(getString(R.string.input_pay_amount_decimal))
                            .put("value", value[1]).format());
        }else {
            etPayAmountInteger.setVisibility(View.VISIBLE);
            if (amount.charAt(amount.length() - 1) == POINT) {
                disableBtAffirm();
                etPayAmountDecimal.setVisibility(View.VISIBLE);
                etPayAmountDecimal
                        .setText(Phrase.from(getString(R.string.input_pay_amount_decimal))
                                .put("value", "").format());
            } else {
                etPayAmountDecimal.setVisibility(View.GONE);
                etPayAmountInteger
                        .setText(Phrase.from(getString(R.string.input_pay_amount_intger))
                                .put("value", value[0]).format());
                if (getString(R.string.money_0).equals(amount)){
                    disableBtAffirm();
                }else {
                    enableBtAffirm();
                }
            }
        }
        mPayMoney = amount;
    }

    private void showToast(int stringId) {
        Toast.makeText(getApplicationContext(), getResources().getString(stringId), Toast.LENGTH_SHORT).show();
    }

    private void enableBtAffirm(){
        btAffirmReceipt.setClickable(true);
        btAffirmReceipt.setBackgroundResource(R.drawable.btn_receipt_selector);
        btAffirmReceipt.setTextColor(getResources().getColor(R.color.affirm_text));
    }

    private void disableBtAffirm(){
        btAffirmReceipt.setClickable(false);
        btAffirmReceipt.setBackgroundResource(R.drawable.btn_receipt_useless);
        btAffirmReceipt.setTextColor(getResources().getColor(R.color.affirm_text));
    }
}
