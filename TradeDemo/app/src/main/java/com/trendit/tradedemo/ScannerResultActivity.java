package com.trendit.tradedemo;

import android.app.Activity;
import android.os.Bundle;
import androidx.annotation.Nullable;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;

/**
 * Created by lenovo-pc on 2017-12-29.
 */

public class ScannerResultActivity extends Activity {
    private ImageView imageBack;
    private TextView textContent;
    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_scanner_result);
        imageBack=findViewById(R.id.image_scanner_result_back);
        textContent=findViewById(R.id.text_scanner_result_content);
        imageBack.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                finish();
            }
        });
        String barcode=getIntent().getExtras().getString("barcode");
        textContent.setText(barcode);
    }
}
