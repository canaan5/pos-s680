package com.teqpace.kashpay_pos.emv;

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

import com.teqpace.kashpay_pos.MainActivity;
import com.teqpace.kashpay_pos.R;
import com.teqpace.kashpay_pos.utils.ByteUtils;
import com.teqpace.kashpay_pos.utils.LedControl;
import com.teqpace.kashpay_pos.utils.LockUtils;
import com.teqpace.kashpay_pos.utils.TLV;
import com.teqpace.kashpay_pos.utils.TLVUtils;
import com.trendit.basesdk.POSDeviceManager;
import com.trendit.basesdk.device.emv.AIDSelect;
import com.trendit.basesdk.device.emv.EMVDevice;
import com.trendit.basesdk.device.emv.EMVTransData;
import com.trendit.basesdk.device.emv.EMVTransListener;
import com.trendit.basesdk.device.emv.EmvConstants;
import com.trendit.basesdk.device.emv.IccCardInfo;
import com.trendit.basesdk.device.emv.PINResult;
import com.trendit.basesdk.device.emv.TornTransData;
import com.trendit.basesdk.device.msr.MSRTrackData;
import com.trendit.basesdk.device.picc.PICCCardDevice;
import com.trendit.basesdk.device.pinpad.OnPinPadEventListener;
import com.trendit.basesdk.device.pinpad.PINPadConstants;
import com.trendit.basesdk.device.pinpad.PINPadDevice;
import com.trendit.basesdk.device.pinpad.PinBlockBuildInfo;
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
                case MSG_ID_SHOW_CREDENTIAL_VERIFY_DIALOG:
                case MSG_ID_SHOW_PROMPT_DIALOG: {
                    break;
                }

                case MSG_ID_SHOW_CALL_BANK_DIALOG: {
                    break;
                }

                case MSG_ID_SHOW_REFERRAL_DIALOG: {
                    break;
                }

                case MSG_ID_SHOW_AID_CHOOSE_DIALOG: {
                    break;
                }

                case MSG_ID_SHOW_REMOVE_RF_CARD_DIALOG: {
                    MainActivity.sendMessage("Please Remove Card");
                    break;
                }

                case MSG_ID_HIDE_REMOVE_RF_CARD_DIALOG: {
                    MainActivity.sendMessage("Loading");
                    break;
                }

                case MSG_ID_SHOW_TOAST: {
                    MainActivity.sendMessage((String) msg.obj);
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
        // No manual cardholder credential verification on this device — auto-approve.
        // (Previous implementation deferred to a UI dialog that was never wired up,
        // causing transactions to hang until the 60s EMV timeout.)
        return EmvConstants.App_Confirm_OK;
    }

    private int showProcessPrompt(int promptType) {
        String message = "";
        if (promptType == EMVTransListener.PROMPT_TYPE_ICC_OFFLINE_PIN_ERR) {
            MainActivity.sendMessage("PIN Error: Incorrect PIN");
        } else if (promptType == EMVTransListener.PROMPT_TYPE_ICC_OFFLINE_PIN_SUC) {
            MainActivity.sendMessage("PIN Ok");
        } else if (promptType == EMVTransListener.PROMPT_TYPE_ICC_INPUT_PIN_AGAIN) {
            message = "Incorrect PIN, Please Retry";
            TLV tlv = getTLV(0x9717);
            if (tlv != null && tlv.getByteValue() != null) {
                if (tlv.getByteValue()[0] == 1) {
                    message = String.format("%s (%s)", message, "Last PIN attempt, you card will be blocked for offline transactions");
                }
            }
        } else {
            message = "Please Wait...";
        }

        mHandler.sendMessage(mHandler.obtainMessage(MSG_ID_SHOW_TOAST, message));
        return EmvConstants.App_Confirm_OK;
    }

    private void setReferResult(String authRespCode, byte controlParameter) {
        if (authRespCode != null) {
            emvDevice.setTLV(0x8A, authRespCode.getBytes());
        }
        emvDevice.setTLV(0xDF8114, new byte[]{controlParameter});
    }

    private int emvProcessRefer(int referType) {
        IccCardInfo cardInfo = emvDevice.getIccCardInfo();
        if (cardInfo == null || TextUtils.isEmpty(cardInfo.getCardNO())) {
            setReferResult(referType == EMVTransListener.REFER_TYPE_ICC ? "Z2" : null, (byte) 0x00);
            return EmvConstants.App_Confirm_Cancel;
        }
        // No manual call-bank/referral step — let the kernel continue.
        setReferResult(referType == EMVTransListener.REFER_TYPE_ICC ? "Y2" : null, (byte) 0x40);
        return EmvConstants.App_Confirm_OK;
    }

    private int chooseAID(List<AIDSelect> appList) {
        if (appList == null || appList.isEmpty()) {
            return 0;
        }
        // Log every candidate so any future EMV_Result_CancelTransErr (-210) is
        // diagnosable from the card's actual AID list.
        for (int i = 0; i < appList.size(); i++) {
            AIDSelect a = appList.get(i);
            String aidHex = a.getAid() == null ? "" : ByteUtils.byteArray2HexString(a.getAid());
            Log.d(EmvConfig.TAG, "AID candidate " + i + ": " + aidHex
                    + " preferName=" + a.getPreferName()
                    + " appLabel=" + a.getAppLabel());
        }
        // Prefer schemes in this order: Verve, Mastercard, Visa, anything else.
        // Index 0 isn't always the issuer-preferred app on co-branded cards
        // (e.g. Verve+Discover), and selecting the wrong one trips the kernel
        // into CancelTransErr because we don't have the matching CAPK / config.
        int chosen = preferredAidIndex(appList);
        Log.d(EmvConfig.TAG, "Auto-selecting AID " + chosen + " of " + appList.size() + " candidates");
        return chosen;
    }

    private static int preferredAidIndex(List<AIDSelect> appList) {
        // RID prefixes (5 bytes, hex).
        final String VERVE_RID   = "A000000371"; // Verve (Discover-issued RID)
        final String VERVE_ISW   = "A000000167"; // Interswitch Verve proprietary
        final String MC_RID      = "A000000004"; // Mastercard
        final String VISA_RID    = "A000000003"; // Visa
        final String[][] priorities = {
                { VERVE_RID, VERVE_ISW },
                { MC_RID },
                { VISA_RID },
        };
        for (String[] tier : priorities) {
            for (int i = 0; i < appList.size(); i++) {
                String aid = ByteUtils.byteArray2HexString(appList.get(i).getAid());
                if (aid == null) continue;
                String aidUpper = aid.toUpperCase();
                for (String rid : tier) {
                    if (aidUpper.startsWith(rid)) {
                        return i;
                    }
                }
            }
        }
        return 0;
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
        String cardNo = iccCardInfo == null ? null : iccCardInfo.getCardNO();
        Log.d(EmvConfig.TAG, "pinpad> input mode=" + pinMode
                + " cardNo=" + (cardNo == null ? "null" : ("len=" + cardNo.length()))
                + " arithLen=" + (arith == null ? -1 : arith.length));
        int pinBlockMode;
        byte[] panBlock;

        if (pinMode == PINResult.PIN_MODE__OFFLINE_PLAIN) {
            MainActivity.instance.setOfflineCard(true);
            pinBlockMode = PINBLOCK_MODE_ISO_9564_1;
            //脱机明文，pan无所谓
            panBlock = new byte[8];
        } else if (pinMode == PINResult.PIN_MODE__OFFLINE_ENCRYPT) {
            MainActivity.instance.setOfflineCard(true);
            pinBlockMode = PINBLOCK_MODE_ISO_9564_2;
            panBlock = arith;
        } else {
            MainActivity.instance.setOfflineCard(false);
            pinBlockMode = PINBLOCK_MODE_ISO_9564_0;
            String pan = getCardPan(cardNo);
            panBlock = ByteUtils.hexString2ByteArray(pan);
        }
        PINResult pinResult = new PINResult();
        PINPadDevice pinPadDevice = posDeviceManager.getPINPadDevice();
        int tpkIndex = EmvConfig.TPK_INDEX;//TODO　your tpk index
        PinBlockBuildInfo pinBlockBuildInfo = new PinBlockBuildInfo(KEY_ALGORITHM_TYPE_DES_2, tpkIndex, pinBlockMode, cardNo, panBlock, 4, 4);
        pinBlockBuildInfo.setEnableByPass(false);//false:disable pass input pin
        pinBlockBuildInfo.setPinRetryCount(pinRetryCount);
        pinBlockBuildInfo.setAmount(amount);

        Log.d(EmvConfig.TAG, "pinpad> listenForPinBlock mode=" + pinBlockMode
                + " tpkIdx=" + tpkIndex + " panLen=" + panBlock.length
                + " amount=" + amount);
        pinPadDevice.listenForPinBlock(pinBlockBuildInfo, new OnPinPadEventListener() {

            @Override
            public void onInputResult(int retCode, byte[] data) {
                Log.d(EmvConfig.TAG, "pinpad> onInputResult retCode=" + retCode
                        + " dataLen=" + (data == null ? -1 : data.length));
                if (retCode == PINPadConstants.RESULT_SUCCESS) {
                    pinResult.setResultCode(PINResult.PIN_Input_Success);
                    pinResult.setPinBlock(data);
                } else if (retCode == PINPadConstants.RESULT_BY_PASS) {
                    pinResult.setResultCode(PINResult.PIN_Input_Success);
                } else if (retCode == PINPadConstants.RESULT_CANCEL) {
                    pinResult.setResultCode(PINResult.PIN_Input_Cancel);
                } else if (retCode == PINPadConstants.RESULT_ERR_TIMEOUT) {
                    pinResult.setResultCode(PINResult.PIN_Input_Timeout);
                } else {
                    pinResult.setResultCode(PINResult.PIN_Input_Failure);
                }
                LockUtils.toNotify();
            }

            @Override
            public void onSendKey(int len, byte keyCode) {
                // Short keypress beep so the cardholder hears each PIN digit
                // register on the secure pad. Best-effort — never let an audio
                // failure disturb PIN entry.
                try {
                    posDeviceManager.getBeeperDevice().beeps(1, 50, 0, 0);
                } catch (Exception e) {
                    Log.w(EmvConfig.TAG, "pinpad> keypress beep failed: " + e.getMessage());
                }
            }
        }, 60 * 1000);
        LockUtils.toWait(0);
        return pinResult;
    }

    @Override
    public int onRFCardRemove() {
        Log.d(EmvConfig.TAG, "cb> onRFCardRemove");
        LedControl.removeCard();
        waitRFCardRemove();
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public PINResult onInputPwd(int pinRetryCount, int pinMode, byte[] arith) {
        Log.d(EmvConfig.TAG, "cb> onInputPwd retry=" + pinRetryCount + " mode=" + pinMode);
        LedControl.processing();
        this.pinMode = pinMode;
        pinResult = inputPassword(transData.getAmount(), pinRetryCount, pinMode, arith);
        return pinResult;
    }

    @Override
    public int onWaitAppSelect(List<AIDSelect> appList) {
        Log.d(EmvConfig.TAG, "cb> onWaitAppSelect count=" + (appList == null ? 0 : appList.size()));
        return chooseAID(appList);
    }

    @Override
    public int onShowPrompt(int promptType) {
        Log.d(EmvConfig.TAG, "cb> onShowPrompt type=" + promptType);
        return showProcessPrompt(promptType);
    }

    @Override
    public int onCredentialVerify() {
        Log.d(EmvConfig.TAG, "cb> onCredentialVerify");
        return credentialVerify();
    }

    @Override
    public int onEmvProcessRefer(int referType) {
        Log.d(EmvConfig.TAG, "cb> onEmvProcessRefer type=" + referType);
        return emvProcessRefer(referType);
    }

    @Override
    public int onTornTransRecoverData(TornTransData transData) {
        // Return OK (the SDK's default semantic) so the kernel proceeds with
        // whatever torn-recovery sequence it thinks is needed. We previously
        // tried Cancel here but the kernel interprets Cancel destructively in
        // some states, immediately producing IccCommandErr (-205) before any
        // card-side work happens. With PayPass kernel disabled in the term
        // config below, this callback shouldn't fire on contact cash-out flows.
        long auth = transData == null ? -1 : transData.getAmountAuth();
        Log.d(EmvConfig.TAG, "cb> onTornTransRecoverData -> OK (auth=" + auth + ")");
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public void onFindMagCard(MSRTrackData msrTrackData) {
        Log.d(EmvConfig.TAG, "cb> onFindMagCard");
    }

    @Override
    public void onFindCPUCard(int channelType) {
        Log.d(EmvConfig.TAG, "cb> onFindCPUCard channel=" + channelType);
    }

    @Override
    public void onReadCardError(int errorCode) {
        // Critical diagnostic — kernel silently calls this on card I/O failures.
        Log.e(EmvConfig.TAG, "cb> onReadCardError code=" + errorCode);
    }

    @Override
    public int onDiscoverOperatorSpecExtendLog() {
        Log.d(EmvConfig.TAG, "cb> onDiscoverOperatorSpecExtendLog");
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public int onDiscoverDPasOperatorSpecProcessBeforeGPO() {
        Log.d(EmvConfig.TAG, "cb> onDiscoverDPasOperatorSpecProcessBeforeGPO");
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public int onDiscoverOperatorSpecPostComplete() {
        Log.d(EmvConfig.TAG, "cb> onDiscoverOperatorSpecPostComplete");
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public int onAppConfigTagSets() {
        Log.d(EmvConfig.TAG, "cb> onAppConfigTagSets");
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public int onTagCheckAfterAppDataRead() {
        Log.d(EmvConfig.TAG, "cb> onTagCheckAfterAppDataRead");
        return EmvConstants.App_Confirm_OK;
    }

    @Override
    public void onTransResult(int code) {
        Log.e(EmvConfig.TAG, "transOnline emv" + code);
        if (code != 0 && code != EmvConstants.EMV_Result_OnlineWait) {
            // Dump card-state tags on any non-success result so EMV_Result_CancelTransErr
            // (-210) and friends are diagnosable without a card-trace rerun.
            // 8F=CAPK index, 9F06=AID, 95=TVR, 9B=TSI, 9F33=Terminal Capabilities,
            // 9F34=CVM Results, 9F27=Cryptogram Information Data, 9F36=ATC,
            // 9F10=Issuer Application Data, 9F26=Application Cryptogram.
            try {
                Log.e(EmvConfig.TAG, "emv-fail dump:"
                        + " aid=" + EmvUtils.getTagString("9F06")
                        + " capkIdx=" + EmvUtils.getTagString("8F")
                        + " tvr=" + EmvUtils.getTagString("95")
                        + " tsi=" + EmvUtils.getTagString("9B")
                        + " termCap=" + EmvUtils.getTagString("9F33")
                        + " cvmRes=" + EmvUtils.getTagString("9F34")
                        + " cid=" + EmvUtils.getTagString("9F27")
                        + " atc=" + EmvUtils.getTagString("9F36")
                        + " iad=" + EmvUtils.getTagString("9F10")
                        + " ac=" + EmvUtils.getTagString("9F26"));
            } catch (Throwable t) {
                Log.e(EmvConfig.TAG, "emv-fail dump failed: " + t.getMessage());
            }
        }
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
