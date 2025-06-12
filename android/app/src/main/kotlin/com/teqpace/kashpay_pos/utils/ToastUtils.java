package com.teqpace.kashpay_pos.utils;

import android.text.TextUtils;
import android.widget.Toast;
import com.teqpace.kashpay_pos.MainActivity;


public class ToastUtils {
	private static Toast toast;

	/**
	 * 
	 * @Description: 弹出Toast
	 * @param @param msg 提示信息
	 * @return void
	 * @author lzz
	 */
	public static void showToast(CharSequence msg) {
		try {
			if (!TextUtils.isEmpty(msg)) {
				if (toast == null) {
					toast = Toast.makeText(MainActivity.instance.getApplicationContext(), msg, Toast.LENGTH_LONG);
				} else {
					toast.setText(msg);
				}
				toast.show();
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

//	private static Toast makeText(Context context, CharSequence text, int duration) {
//		Toast result = new Toast(context);
//
//		LayoutInflater inflate = (LayoutInflater)
//				context.getSystemService(Context.LAYOUT_INFLATER_SERVICE);
//		View v = inflate.inflate(R.layout.toast_common_layout, null);
//		TextView tv = (TextView)v.findViewById(R.id.tv_toast_message);
//		tv.setText(text);
//
//		result.setView(v);
//		result.setDuration(duration);
//
//		return result;
//	}
}
