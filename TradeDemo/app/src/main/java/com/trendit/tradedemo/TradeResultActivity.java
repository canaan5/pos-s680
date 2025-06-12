package com.trendit.tradedemo;

import android.app.Activity;
import android.os.Bundle;
import androidx.annotation.Nullable;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;

/**
 * Created by PVer on 2017/12/27
 */

public class TradeResultActivity extends Activity {
    private TextView tv_upload_data_status,tv_upload_data_detail_two,tv_upload_data_detail_three;
    private ImageView iv_upload_trans_data_logo,image_go_back;
    String pinBlock="";
    String trackData="";
    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_normal_result);
        tv_upload_data_detail_three=findViewById(R.id.tv_upload_data_detail_three);
        tv_upload_data_detail_two=findViewById(R.id.tv_upload_data_detail_two);
        tv_upload_data_status=findViewById(R.id.tv_upload_data_status);
        iv_upload_trans_data_logo=findViewById(R.id.iv_upload_trans_data_logo);
        image_go_back=findViewById(R.id.image_go_back);
        image_go_back.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                finish();
            }
        });
        Bundle bundle=getIntent().getExtras();
        int result=bundle.getInt("result");
        if(result==0){
            iv_upload_trans_data_logo.setImageResource(R.drawable.ic_success);
            tv_upload_data_status.setText(R.string.upload_pay_data_success);
            pinBlock=bundle.getString("pinblock");
            trackData=bundle.getString("trackdata");
            tv_upload_data_detail_two.setText(trackData);
            tv_upload_data_detail_three.setText(pinBlock);
        }else{
            iv_upload_trans_data_logo.setImageResource(R.drawable.upload_pay_data_fail);
            String name=bundle.getString("name");
            tv_upload_data_status.setText(name);
        }
    }
}
