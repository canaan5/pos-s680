package com.trendit.tradedemo.result;

import android.app.Activity;
import android.os.Bundle;
import androidx.annotation.Nullable;

import android.text.TextUtils;
import android.view.View;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.TextView;

import com.trendit.basesdk.card.CardConstants;
import com.trendit.basesdk.device.emv.EmvConstants;
import com.trendit.tradedemo.R;
import com.trendit.tradedemo.constants.Constants;
import com.trendit.tradedemo.ui.TitleBar;

import butterknife.BindView;
import butterknife.ButterKnife;
import butterknife.Unbinder;


/**
 * @author panxing
 * @date 18/3/28
 * 交易结果界面
 */
public class TransactionResultActivity extends Activity implements View.OnClickListener {

    @BindView(R.id.title_bar)
    TitleBar titleBar;
    @BindView(R.id.icon_result)
    ImageView iconResult;
    @BindView(R.id.tv_result)
    TextView tvResult;
    @BindView(R.id.tv_hint_result)
    TextView tvHintResult;
    @BindView(R.id.back2receipt)
    Button back2receipt;
    private Unbinder binder;

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_transaction_result);
        binder = ButterKnife.bind(this);
        initView();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        binder.unbind();
    }

    private void initView() {
        titleBar.setmLeftTitle(getString(R.string.title_activity_trad_result));
        back2receipt.setOnClickListener(this);
        int result = getIntent().getIntExtra(Constants.EXTRA_TRANSACTION_RESULT, -1);
        String errorMsg = getIntent().getStringExtra(Constants.EXTRA_ERROR_MSG);
        int errorCode = getIntent().getIntExtra(Constants.EXTRA_ERROR_CODE, -1);
        if (result == Constants.TRANSACTION_SUCCESS){
            tvResult.setText(getString(R.string.upload_pay_data_success));
            tvHintResult.setText(getString(R.string.success_transaction_hint));
            iconResult.setBackgroundResource(R.drawable.icon_transaction_success);
        }else {
            tvResult.setText(getString(R.string.upload_pay_data_fail));
            iconResult.setBackgroundResource(R.drawable.icon_transaction_failure);
            if (!TextUtils.isEmpty(errorMsg)){
                tvHintResult.setText(errorMsg);
            }else {
                switch (errorCode){
                    case CardConstants.RESULT_ERR_CANCEL:
                        tvHintResult.setText(getString(R.string.transaction_fail_cancel));
                        break;
                    case CardConstants.RESULT_ERR_READFAIL:
                        tvHintResult.setText(getString(R.string.pay_fail_read_fail));
                        break;
                    case CardConstants.RESULT_ERR_TIMEOUT:
                        tvHintResult.setText(getString(R.string.pay_fail_timeout));
                        break;
                    case CardConstants.RESULT_ERROR_MULTI_CARD:
                        tvHintResult.setText(getString(R.string.transaction_fail_multi_card));
                        break;
                    default:
                        tvHintResult.setText(getString(R.string.transaction_fail_unknown));
                        break;
                }
            }
        }
    }


    @Override
    public void onClick(View v) {
        finish();
    }

}
