package com.trendit.tradedemo.emv;

import android.app.AlertDialog;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.text.TextUtils;

import androidx.annotation.NonNull;

import com.trendit.basesdk.POSDeviceManager;
import com.trendit.basesdk.card.CardConstants;
import com.trendit.basesdk.device.emv.AIDSelect;
import com.trendit.basesdk.device.emv.EMVDevice;
import com.trendit.basesdk.device.emv.EMVTransData;
import com.trendit.basesdk.device.emv.EMVTransListener;
import com.trendit.basesdk.device.emv.EmvConstants;
import com.trendit.basesdk.device.emv.OnlineResponse;
import com.trendit.basesdk.device.emv.PINResult;
import com.trendit.basesdk.device.emv.TornTransData;
import com.trendit.basesdk.device.picc.OnPICCCardHandleListener;
import com.trendit.basesdk.device.picc.PICCCardDevice;
import com.trendit.basesdk.device.picc.PICCCardSearchResult;
import com.trendit.tradedemo.R;
import com.trendit.tradedemo.utils.ByteUtils;
import com.trendit.tradedemo.utils.LockUtils;
import com.trendit.tradedemo.utils.TLV;
import com.trendit.tradedemo.utils.TLVUtils;

import java.util.List;
import java.util.Map;

public class EmvProcessHandler {
    private final EMVDevice emvDevice;
    private final EMVTransData transData;
    private final EMVTransListener listener;
    private byte[] responseCode = null;
    private String field55;

    private static final int MSG_ID_SHOW_READ_CARD_DIALOG = 0x01;
    private static final int MSG_ID_HIDE_READ_CARD_DIALOG = 0x02;
    private static final int MSG_ID_SHOW_WAIT_DIALOG = 0x03;

    public EmvProcessHandler(EMVTransData emvTransData, EMVTransListener transListener, byte[] responseCode, String field55) {
        emvDevice = POSDeviceManager.getInstance().getEmvDevice();
        this.transData = emvTransData;
        this.listener = transListener;
        this.responseCode = responseCode;
        this.field55 = field55;
    }

    private static class EmvHandler extends Handler {
        private final Context mContext;
        private AlertDialog readCardDialog;

        public EmvHandler(Context context, Looper looper) {
            super(looper);
            this.mContext = context;
        }

        @Override
        public void handleMessage(@NonNull Message msg) {
            super.handleMessage(msg);
            switch (msg.what) {
                case MSG_ID_SHOW_READ_CARD_DIALOG: {
                    AlertDialog.Builder builder = new AlertDialog.Builder(mContext);
                    builder.setTitle(mContext.getString(R.string.emv_issuer_script_process));
                    builder.setMessage(mContext.getString(R.string.emv_wave_card));
                    readCardDialog = builder.create();
                    readCardDialog.setOnCancelListener(dialogInterface -> POSDeviceManager.getInstance().getPICCCardDevice().cancel());
                    readCardDialog.show();
                    break;
                }
                case MSG_ID_HIDE_READ_CARD_DIALOG: {
                    if (readCardDialog != null) {
                        readCardDialog.dismiss();
                        readCardDialog = null;
                    }
                    break;
                }
                case MSG_ID_SHOW_WAIT_DIALOG: {
                    if (readCardDialog != null && readCardDialog.isShowing()) {
                        readCardDialog.setMessage(mContext.getString(R.string.emv_pls_wait));
                    }
                    break;
                }
            }
        }
    }

    private OnlineResponse getOnlineResponse() {
        Map<String, TLV> map;
        if (responseCode == null || (TextUtils.isEmpty(field55))) {
            return null;
        }

        OnlineResponse onlineResponse = new OnlineResponse();
        onlineResponse.setRspCode(responseCode);

        map = TLVUtils.parseTLVMap(field55);
        if(map != null && map.size() != 0) {
            TLV authCodeTLV = map.get("89");
            TLV authDataTLV = map.get("91");
            TLV script71TLV = map.get("71");
            TLV script72TLV = map.get("72");
            byte[] authCode = authCodeTLV == null ? null : authCodeTLV.getByteValue();
            byte[] authData = authDataTLV == null ? null : authDataTLV.getByteValue();
            byte[] script71 = script71TLV == null ? null : script71TLV.getByteValue();
            byte[] script72 = script72TLV == null ? null : script72TLV.getByteValue();
            onlineResponse.setAuthCode(authCode);
            onlineResponse.setAuthData(authData);
            onlineResponse.setScript71(script71);
            onlineResponse.setScript72(script72);
        }
        return onlineResponse;
    }

    public boolean requiresEmvSecondGac() {
        if (transData.getChannelType() != EMVTransData.Channel_Type_IC) {
            return false;
        }
        TLV tlv = TLVUtils.parseTLV(ByteUtils.byteArray2HexString(emvDevice.getTLV(0x9F27)));
        byte[] value;
        if (tlv == null || (value = tlv.getByteValue()) == null) {
            return false;
        }
        return (value[0] & 0xC0) == 0x80;
    }

    public int emvSecondGacProcess() {
        OnlineResponse onlineResponse = getOnlineResponse();
        if (onlineResponse == null || !emvDevice.setOnlineResponse(onlineResponse)) {
            return EmvConstants.EMV_Result_TransOnlineDeclineErr;
        }
        final int[] retCode = new int[1];
        emvDevice.processSecondGAC(transData, new EMVTransListener() {
            @Override
            public int onRFCardRemove() {
                return listener.onRFCardRemove();
            }

            @Override
            public PINResult onInputPwd(int pinRetryCount, int pinMode, byte[] arith) {
                return listener.onInputPwd(pinRetryCount, pinMode, arith);
            }

            @Override
            public int onWaitAppSelect(List<AIDSelect> appList) {
                return listener.onWaitAppSelect(appList);
            }

            @Override
            public int onShowPrompt(int promptType) {
                return listener.onShowPrompt(promptType);
            }

            @Override
            public int onCredentialVerify() {
                return listener.onCredentialVerify();
            }

            @Override
            public int onEmvProcessRefer(int referType) {
                return listener.onEmvProcessRefer(referType);
            }

            @Override
            public int onTornTransRecoverData(TornTransData transData) {
                return listener.onTornTransRecoverData(transData);
            }

            @Override
            public void onTransResult(int code) {
                retCode[0] = code;
                LockUtils.toNotify();
            }
        });
        LockUtils.toWait(0);
        return retCode[0];
    }

    public boolean requiresSecondTap() {
        return transData.getChannelType() == EMVTransData.Channel_Type_RF;
    }

    /**
     * Contactless transaction, second wave card process.
     */
    public void emvSecondTapProcess(Context context) {
        OnlineResponse onlineResponse = getOnlineResponse();
        if (onlineResponse == null || !emvDevice.setOnlineResponse(onlineResponse)) {
            return;
        }

        if(!emvDevice.isNeedSecondTap()) {
            return;
        }
        
        EmvHandler handler = new EmvHandler(context, Looper.getMainLooper());
        handler.sendEmptyMessage(MSG_ID_SHOW_READ_CARD_DIALOG);
        PICCCardDevice piccCardDevice = POSDeviceManager.getInstance().getPICCCardDevice();
        piccCardDevice.listenForCard(new OnPICCCardHandleListener() {
            @Override
            public void handleCardReaderResult(int retCode, PICCCardSearchResult result) {
                if (retCode != CardConstants.RESULT_SUCCESS) {
                    handler.sendEmptyMessage(MSG_ID_HIDE_READ_CARD_DIALOG);
                    LockUtils.toNotify();
                    return;
                }
                handler.sendEmptyMessage(MSG_ID_SHOW_WAIT_DIALOG);
                emvDevice.processSecondTap(transData, new EMVTransListener() {
                    @Override
                    public int onRFCardRemove() {
                        return listener.onRFCardRemove();
                    }

                    @Override
                    public PINResult onInputPwd(int pinRetryCount, int pinMode, byte[] arith) {
                        return listener.onInputPwd(pinRetryCount, pinMode, arith);
                    }

                    @Override
                    public int onWaitAppSelect(List<AIDSelect> appList) {
                        return listener.onWaitAppSelect(appList);
                    }

                    @Override
                    public int onShowPrompt(int promptType) {
                        return listener.onShowPrompt(promptType);
                    }

                    @Override
                    public int onCredentialVerify() {
                        return listener.onCredentialVerify();
                    }

                    @Override
                    public int onEmvProcessRefer(int referType) {
                        return listener.onEmvProcessRefer(referType);
                    }

                    @Override
                    public int onTornTransRecoverData(TornTransData transData) {
                        return listener.onTornTransRecoverData(transData);
                    }

                    @Override
                    public void onTransResult(int code) {
                        LockUtils.toNotify();
                    }
                });
            }
        }, Integer.MAX_VALUE);
        LockUtils.toWait(0);
        handler.sendEmptyMessage(MSG_ID_HIDE_READ_CARD_DIALOG);
    }
}
