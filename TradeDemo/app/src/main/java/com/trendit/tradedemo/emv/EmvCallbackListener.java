package com.trendit.tradedemo.emv;

import static com.trendit.basesdk.device.pinpad.PINPadConstants.KEY_ALGORITHM_TYPE_DES_2;
import static com.trendit.basesdk.device.pinpad.PINPadConstants.PINBLOCK_MODE_ISO_9564_0;
import static com.trendit.basesdk.device.pinpad.PINPadConstants.PINBLOCK_MODE_ISO_9564_1;
import static com.trendit.basesdk.device.pinpad.PINPadConstants.PINBLOCK_MODE_ISO_9564_2;

import android.app.AlertDialog;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.text.TextUtils;
import android.util.Log;
import androidx.annotation.NonNull;
import com.trendit.basesdk.POSDeviceManager;
import com.trendit.basesdk.device.emv.AIDSelect;
import com.trendit.basesdk.device.emv.EMVDevice;
import com.trendit.basesdk.device.emv.EMVTransData;
import com.trendit.basesdk.device.emv.EMVTransListener;
import com.trendit.basesdk.device.emv.EmvConstants;
import com.trendit.basesdk.device.emv.IccCardInfo;
import com.trendit.basesdk.device.emv.PINResult;
import com.trendit.basesdk.device.emv.TornTransData;
import com.trendit.basesdk.device.picc.PICCCardDevice;
import com.trendit.basesdk.device.pinpad.OnPinPadEventListener;
import com.trendit.basesdk.device.pinpad.PINPadConstants;
import com.trendit.basesdk.device.pinpad.PINPadDevice;
import com.trendit.basesdk.device.pinpad.PinBlockBuildInfo;
import com.trendit.tradedemo.R;
import com.trendit.tradedemo.utils.ByteUtils;
import com.trendit.tradedemo.utils.LedControl;
import com.trendit.tradedemo.utils.LockUtils;
import com.trendit.tradedemo.utils.TLV;
import com.trendit.tradedemo.utils.TLVUtils;
import com.trendit.tradedemo.utils.ToastUtils;

import java.util.List;

public class EmvCallbackListener extends EMVTransListener {
    private static final int MAX_ID_TYPE_NUM = 5;
    private static final int MSG_ID_SHOW_CREDENTIAL_VERIFY_DIALOG = 0x01;
    private static final int MSG_ID_SHOW_PROMPT_DIALOG = 0x02;
    private static final int MSG_ID_SHOW_CALL_BANK_DIALOG = 0x03;
    private static final int MSG_ID_SHOW_REFERRAL_DIALOG = 0x04;
    private static final int MSG_ID_SHOW_AID_CHOOSE_DIALOG = 0x05;
    private static final int MSG_ID_SHOW_REMOVE_RF_CARD_DIALOG = 0x06;
    private static final int MSG_ID_HIDE_REMOVE_RF_CARD_DIALOG = 0x07;

    private static final int MSG_ID_SHOW_TOAST = 0x08;
    private final POSDeviceManager posDeviceManager;
    private final EMVDevice emvDevice;
    private final EmvHandler mHandler;
    private final Context mContext;
    private PINResult pinResult;
    private int pinMode;
    private final EMVTransData transData;
    private final EmvOnTransResultListener listener;

    public interface EmvOnTransResultListener {
        void onTransResult(PINResult pinResult, int code);
    }

    public EmvCallbackListener(Context context, EMVTransData transData, EmvOnTransResultListener listener) {
        mHandler = new EmvHandler(context, Looper.getMainLooper());
        this.mContext = context;
        posDeviceManager = POSDeviceManager.getInstance();
        emvDevice = posDeviceManager.getEmvDevice();
        this.transData = transData;
        this.listener = listener;
    }


    private static class EmvHandler extends Handler {

        private final Context mContext;
        private int result;
        private AlertDialog rfRemoveDialog;

        public EmvHandler(Context context, Looper looper) {
            super(looper);
            this.mContext = context;
        }

        public int getResult() {
            return result;
        }

        @Override
        public void handleMessage(@NonNull Message msg) {
            super.handleMessage(msg);
            switch (msg.what) {
                case MSG_ID_SHOW_CREDENTIAL_VERIFY_DIALOG: {
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    String[] idTypes = mContext.getResources().getStringArray(R.array.id_types);
                    builder.setTitle(mContext.getString(R.string.emv_credential) + idTypes[msg.arg1]);
                    builder.setMessage(mContext.getString(R.string.emv_credential_no) + msg.obj);
                    builder.setPositiveButton(mContext.getString(R.string.emv_correct), (dialog, which) -> {
                        result = EmvConstants.App_Confirm_OK;
                        LockUtils.toNotify();
                    });
                    builder.setNegativeButton(mContext.getString(R.string.emv_incorrect), (dialog, which) -> {
                        dialog.dismiss();
                        result = EmvConstants.App_Confirm_Cancel;
                        LockUtils.toNotify();
                    });
                    builder.show();
                    break;
                }

                case MSG_ID_SHOW_PROMPT_DIALOG: {
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    builder.setTitle(mContext.getString(R.string.emv_prompt));
                    builder.setMessage((String) msg.obj);
                    builder.setPositiveButton(mContext.getString(R.string.emv_ok), (dialog, which) -> {
                        result = EmvConstants.App_Confirm_OK;
                        LockUtils.toNotify();
                    });
                    builder.setNegativeButton(mContext.getString(R.string.emv_cancel), (dialog, which) -> {
                        dialog.dismiss();
                        result = EmvConstants.App_Confirm_Cancel;
                        LockUtils.toNotify();
                    });
                    builder.show();
                    break;
                }

                case MSG_ID_SHOW_CALL_BANK_DIALOG: {
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    builder.setTitle(mContext.getString(R.string.emv_pls_call_bank));
                    builder.setMessage(mContext.getString(R.string.emv_card_no) + msg.obj);
                    builder.setPositiveButton(mContext.getString(R.string.emv_continue), (dialog, which) -> LockUtils.toNotify());
                    builder.show();
                    break;
                }

                case MSG_ID_SHOW_REFERRAL_DIALOG: {
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    builder.setTitle(mContext.getString(R.string.emv_referral));
                    builder.setMessage(mContext.getString(R.string.emv_accept_transaction));
                    builder.setPositiveButton(mContext.getString(R.string.emv_ok), (dialog, which) -> {
                        result = EmvConstants.App_Confirm_OK;
                        LockUtils.toNotify();
                    });
                    builder.setNegativeButton(mContext.getString(R.string.emv_cancel), (dialog, which) -> {
                        dialog.dismiss();
                        result = EmvConstants.App_Confirm_Cancel;
                        LockUtils.toNotify();
                    });
                    builder.show();
                    break;
                }

                case MSG_ID_SHOW_AID_CHOOSE_DIALOG: {
                    result = 0;
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    builder.setTitle(mContext.getString(R.string.emv_app_select));
                    builder.setSingleChoiceItems((String[]) msg.obj, result, (dialog, which) -> result = which);
                    builder.setPositiveButton(mContext.getString(R.string.emv_ok), (dialog, which) -> LockUtils.toNotify());
                    builder.setNegativeButton(mContext.getString(R.string.emv_cancel), (dialog, which) -> {
                        dialog.dismiss();
                        LockUtils.toNotify();
                    });
                    builder.show();
                    break;
                }

                case MSG_ID_SHOW_REMOVE_RF_CARD_DIALOG: {
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    builder.setTitle(mContext.getString(R.string.emv_prompt));
                    builder.setMessage(mContext.getString(R.string.emv_pls_remove_card));
                    rfRemoveDialog = builder.create();
                    rfRemoveDialog.show();
                    break;
                }

                case MSG_ID_HIDE_REMOVE_RF_CARD_DIALOG: {
                    if (rfRemoveDialog != null) {
                        rfRemoveDialog.dismiss();
                        rfRemoveDialog = null;
                    }
                    break;
                }

                case MSG_ID_SHOW_TOAST: {
                    ToastUtils.showToast((String) msg.obj);
                    break;
                }
            }
        }
    }

    private TLV getTLV(int tag) {
        byte[] tlv = emvDevice.getTLV(tag);
        if (tlv == null) {
            return null;
        }
        return TLVUtils.parseTLV(ByteUtils.byteArray2HexString(tlv));
    }

    private int credentialVerify() {
        TLV tlvCardHolderType = getTLV(0x9F62);
        if (tlvCardHolderType == null || tlvCardHolderType.getLength() == 0 || tlvCardHolderType.getByteValue() == null) {
            return EmvConstants.App_Confirm_Failure;
        }
        int cardHolderType = tlvCardHolderType.getByteValue()[0];
        if (cardHolderType >= MAX_ID_TYPE_NUM) {
            return EmvConstants.App_Confirm_Failure;
        }
        TLV tlvCardHolderNO = getTLV(0x9F61);
        if (tlvCardHolderNO == null || tlvCardHolderNO.getByteValue() == null) {
            return EmvConstants.App_Confirm_Failure;
        }
        Message message = mHandler.obtainMessage(MSG_ID_SHOW_CREDENTIAL_VERIFY_DIALOG, cardHolderType, 0, new String(tlvCardHolderNO.getByteValue()));
        mHandler.sendMessage(message);
        LockUtils.toWait(0);
        return mHandler.getResult();
    }

    private int showProcessPrompt(int promptType) {
        String message;
        boolean showToast = false;
        if (promptType == EMVTransListener.PROMPT_TYPE_ICC_OFFLINE_PIN_ERR) {
            message = mContext.getString(R.string.emv_password_incorrect);
        } else if (promptType == EMVTransListener.PROMPT_TYPE_ICC_OFFLINE_PIN_SUC) {
            message = mContext.getString(R.string.emv_password_correct);
            showToast = true;
        } else if (promptType == EMVTransListener.PROMPT_TYPE_ICC_INPUT_PIN_AGAIN) {
            message = mContext.getString(R.string.emv_try_again);
            TLV tlv = getTLV(0x9717);
            if (tlv != null && tlv.getByteValue() != null) {
                if (tlv.getByteValue()[0] == 1) {
                    message = String.format("%s (%s)", message, mContext.getString(R.string.emv_last_chance));
                }
            }
        } else {
            message = mContext.getString(R.string.emv_pls_wait);
            showToast = true;
        }

        if (showToast) {
            mHandler.sendMessage(mHandler.obtainMessage(MSG_ID_SHOW_TOAST, message));
            return EmvConstants.App_Confirm_OK;
        } else {
            mHandler.sendMessage(mHandler.obtainMessage(MSG_ID_SHOW_PROMPT_DIALOG, message));
            LockUtils.toWait(0);
            return mHandler.getResult();
        }
    }

    private void setReferResult(String authRespCode, byte controlParameter) {
        if (authRespCode != null) {
            emvDevice.setTLV(0x8A, authRespCode.getBytes());
        }
        emvDevice.setTLV(0xDF8114, new byte[]{controlParameter});
    }

    private int emvProcessRefer(int referType) {
        IccCardInfo cardInfo = emvDevice.getIccCardInfo();
        if (cardInfo == null) {
            setReferResult(referType == EMVTransListener.REFER_TYPE_ICC ? "Z2" : null, (byte) 0x00);
            return EmvConstants.App_Confirm_Cancel;
        }
        if (TextUtils.isEmpty(cardInfo.getCardNO())) {
            setReferResult(referType == EMVTransListener.REFER_TYPE_ICC ? "Z2" : null, (byte) 0x00);
            return EmvConstants.App_Confirm_Cancel;
        }

        mHandler.sendMessage(mHandler.obtainMessage(MSG_ID_SHOW_CALL_BANK_DIALOG, cardInfo.getCardNO()));
        LockUtils.toWait(0);

        mHandler.sendMessage(mHandler.obtainMessage(MSG_ID_SHOW_REFERRAL_DIALOG));
        LockUtils.toWait(0);
        if (mHandler.getResult() == EmvConstants.App_Confirm_OK) {
            setReferResult(referType == EMVTransListener.REFER_TYPE_ICC ? "Y2" : null, (byte) 0x40);
        } else {
            setReferResult(referType == EMVTransListener.REFER_TYPE_ICC ? "Z2" : null, (byte) 0x00);
        }
        return EmvConstants.App_Confirm_OK;
    }

    private int chooseAID(List<AIDSelect> appList) {
        if (appList == null || appList.size() == 0) {
            return 0;
        }
        String[] aids = new String[appList.size()];
        for (int i = 0; i < aids.length; i++) {
            String value;
            if (!TextUtils.isEmpty(appList.get(i).getPreferName())) {
                value = appList.get(i).getPreferName();
            } else if (!TextUtils.isEmpty(appList.get(i).getAppLabel())) {
                value = appList.get(i).getAppLabel();
            } else {
                value = ByteUtils.byteArray2HexString(appList.get(i).getAid());
            }
            aids[i] = value;
        }
        mHandler.sendMessage(mHandler.obtainMessage(MSG_ID_SHOW_AID_CHOOSE_DIALOG, aids));
        LockUtils.toWait(0);
        return mHandler.getResult();
    }

    private void waitRFCardRemove() {
        mHandler.sendEmptyMessage(MSG_ID_SHOW_REMOVE_RF_CARD_DIALOG);
        posDeviceManager.getBeeperDevice().beeps(1, 100, 100, 0);
        PICCCardDevice piccCardDevice = posDeviceManager.getPICCCardDevice();
        piccCardDevice.getCPUCard().disconnect();
        try {
            Thread.sleep(1000);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
        mHandler.sendEmptyMessage(MSG_ID_HIDE_REMOVE_RF_CARD_DIALOG);
    }

    private String getCardPan(String cardNO) {
        String zero = "0000000000000000";
        String pan = cardNO.substring(0, cardNO.length() - 1);
        if (pan.length() >= 12) {
            pan = pan.substring(pan.length() - 12);
        } else {
            pan = zero.substring(zero.length() - (12 - pan.length())) + pan;
        }
        return "0000" + pan;
    }

    private PINResult inputPassword(long amount, int pinRetryCount, int pinMode, byte[] arith) {
        IccCardInfo iccCardInfo = emvDevice.getIccCardInfo();
        String cardNo = iccCardInfo.getCardNO();
        int pinBlockMode;
        byte[] panBlock;
        if (pinMode == PINResult.PIN_MODE__OFFLINE_PLAIN) {
            pinBlockMode = PINBLOCK_MODE_ISO_9564_1;
            //脱机明文，pan无所谓
            panBlock = new byte[8];
        } else if (pinMode == PINResult.PIN_MODE__OFFLINE_ENCRYPT) {
            pinBlockMode = PINBLOCK_MODE_ISO_9564_2;
            panBlock = arith;
        } else {
            pinBlockMode = PINBLOCK_MODE_ISO_9564_0;
            String pan = getCardPan(cardNo);
            panBlock = ByteUtils.hexString2ByteArray(pan);
        }
        PINResult pinResult = new PINResult();
        PINPadDevice pinPadDevice = posDeviceManager.getPINPadDevice();
        int tpkIndex = 2;//TODO　your tpk index
        PinBlockBuildInfo pinBlockBuildInfo = new PinBlockBuildInfo(KEY_ALGORITHM_TYPE_DES_2, tpkIndex, pinBlockMode, cardNo, panBlock, 4, 12);
        pinBlockBuildInfo.setEnableByPass(false);//false:disable pass input pin
        pinBlockBuildInfo.setPinRetryCount(pinRetryCount);
        pinBlockBuildInfo.setAmount(amount);

        pinPadDevice.listenForPinBlock(pinBlockBuildInfo, new OnPinPadEventListener() {

            @Override
            public void onInputResult(int retCode, byte[] data) {
                if (retCode == PINPadConstants.RESULT_SUCCESS) {
                    pinResult.setResultCode(PINResult.PIN_Input_Success);
                    pinResult.setPinBlock(data);
                } else if (retCode == PINPadConstants.RESULT_BY_PASS) {
                    pinResult.setResultCode(PINResult.PIN_Input_Success);
                } else {
                    pinResult.setResultCode(PINResult.PIN_Input_Failure);
                }
                LockUtils.toNotify();
            }

            @Override
            public void onSendKey(int len, byte keyCode) {

            }
        }, 60 * 1000);
        LockUtils.toWait(0);
        return pinResult;
    }

    @Override
    public int onRFCardRemove() {
        LedControl.removeCard();
        waitRFCardRemove();
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public PINResult onInputPwd(int pinRetryCount, int pinMode, byte[] arith) {
        LedControl.processing();
        this.pinMode = pinMode;
        pinResult = inputPassword(transData.getAmount(), pinRetryCount, pinMode, arith);
        return pinResult;
    }

    @Override
    public int onWaitAppSelect(List<AIDSelect> appList) {
        return chooseAID(appList);
    }

    @Override
    public int onShowPrompt(int promptType) {
        return showProcessPrompt(promptType);
    }

    @Override
    public int onCredentialVerify() {
        return credentialVerify();
    }

    @Override
    public int onEmvProcessRefer(int referType) {
        return emvProcessRefer(referType);
    }

    @Override
    public int onTornTransRecoverData(TornTransData transData) {
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public void onTransResult(int code) {
        Log.e(EmvConfig.TAG, "transOnline emv" + code);
        if (listener != null) {
            if(pinMode == PINResult.PIN_MODE__OFFLINE_PLAIN || pinMode == PINResult.PIN_MODE__OFFLINE_ENCRYPT) {
                //Offline plaintext processes do not require pinBlock
                if(pinResult != null) {
                    pinResult.setPinBlock(null);
                }
            }
            listener.onTransResult(pinResult, code);
        }
    }
}
