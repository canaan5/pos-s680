package com.trendit.tradedemo.payment;

import static com.trendit.basesdk.device.emv.KernelID.ICC_KERNEL_ID_9_PURE;
import static com.trendit.basesdk.device.pinpad.PINPadConstants.KEY_ALGORITHM_TYPE_DES_2;
import static com.trendit.basesdk.device.pinpad.PINPadConstants.PINBLOCK_MODE_ISO_9564_0;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Message;
import androidx.annotation.Nullable;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;

import com.trendit.basesdk.POSDeviceManager;
import com.trendit.basesdk.card.CardConstants;
import com.trendit.basesdk.device.emv.EMVDevice;
import com.trendit.basesdk.device.emv.EMVTransData;
import com.trendit.basesdk.device.emv.EmvConstants;
import com.trendit.basesdk.device.emv.EntryPointOutcomeParam;
import com.trendit.basesdk.device.emv.KernelID;
import com.trendit.basesdk.device.emv.PINResult;
import com.trendit.basesdk.device.emv.TradeResult;
import com.trendit.basesdk.device.emv.TransFlow;
import com.trendit.basesdk.device.emv.TransType;
import com.trendit.basesdk.device.icc.ICCCardDevice;
import com.trendit.basesdk.device.icc.ICCCardSearchResult;
import com.trendit.basesdk.device.icc.OnICCCardHandlerListener;
import com.trendit.basesdk.device.msr.MSRDevice;
import com.trendit.basesdk.device.msr.MSRTrackData;
import com.trendit.basesdk.device.msr.OnMSRCardHandlerListener;
import com.trendit.basesdk.device.picc.OnPICCCardHandleListener;
import com.trendit.basesdk.device.picc.PICCCardDevice;
import com.trendit.basesdk.device.picc.PICCCardSearchResult;
import com.trendit.basesdk.device.pinpad.OnPinPadEventListener;
import com.trendit.basesdk.device.pinpad.PINPadConstants;
import com.trendit.basesdk.device.pinpad.PINPadDevice;
import com.trendit.basesdk.device.pinpad.PinBlockBuildInfo;
import com.trendit.basesdk.device.printer.OnPrintTaskListener;
import com.trendit.basesdk.device.printer.PrinterConstants;
import com.trendit.basesdk.device.printer.PrinterDevice;
import com.trendit.basesdk.device.printer.format.PrintAlign;
import com.trendit.basesdk.device.printer.format.PrintFontSize;
import com.trendit.basesdk.device.printer.format.TextFormat;
import com.trendit.tradedemo.BaseApplication;
import com.trendit.tradedemo.R;
import com.trendit.tradedemo.constants.Constants;
import com.trendit.tradedemo.dialog.HintDialog;
import com.trendit.tradedemo.emv.EmvCallbackListener;
import com.trendit.tradedemo.emv.EmvProcessHandler;
import com.trendit.tradedemo.emv.EmvUtils;
import com.trendit.tradedemo.payment.config.SearchCardConfig;
import com.trendit.tradedemo.result.TransactionResultActivity;
import com.trendit.tradedemo.ui.TitleBar;
import com.trendit.tradedemo.utils.ByteUtils;
import com.trendit.tradedemo.utils.LedControl;
import com.trendit.tradedemo.utils.LockUtils;
import com.trendit.tradedemo.utils.StringUtil;
import com.trendit.tradedemo.utils.ToastUtils;
import com.trendit.tradedemo.utils.VoiceHelper;

import java.text.DecimalFormat;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

import butterknife.BindView;
import butterknife.ButterKnife;


/**
 * @author PVer
 */
public class PaymentActivity extends Activity implements Handler.Callback {
    @BindView(R.id.title_bar)
    TitleBar titleBar;
    @BindView(R.id.et_pay_amount_integer)
    EditText etPayAmountInteger;
    @BindView(R.id.et_pay_amount_decimal)
    EditText etPayAmountDecimal;
    @BindView(R.id.lly_root)
    LinearLayout llyRoot;
    private static final int SEARCH_MSR_TIME_OUT = 5 * 6000;
    private static final int SEARCH_IC_TIME_OUT = 4 * 6000;
    private static final int SEARCH_RF_TIME_OUT = 6 * 6000;
    private static final int SEARCH__TRADE_TIME_OUT = 5 * 6000;
    private static final String TAG = PaymentActivity.class.getSimpleName();
    private HintDialog hintDialog;
    private Handler handler = new Handler(this);
    private static final int DIALOG_SHOW = 1;
    private static final int DIALOG_DISMISS = 2;
    private VoiceHelper voiceHelper = new VoiceHelper();
    private ICCCardDevice smartCardDevice;
    private PICCCardDevice rfCardDevice;
    private EMVDevice emvDevice;
    private PINPadDevice pinPadDevice;
    private MSRDevice msrDevice;
    private POSDeviceManager posDeviceManager;
    private long amountPayMoney;
    private String cardNum;
    private String sysDate;
    private EmvCallbackListener emvCallbackListener;

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_payment_methods);
        ButterKnife.bind(this);
        EmvUtils.loadKey();
        initView();
        posDeviceManager = POSDeviceManager.getInstance();
        emvDevice = POSDeviceManager.getInstance().getEmvDevice();
        pinPadDevice = POSDeviceManager.getInstance().getPINPadDevice();
        startSearchCard(SearchCardConfig.CARD_IC, SearchCardConfig.CARD_MSR, SearchCardConfig.CARD_RF);
    }

    @Override
    protected void onStart() {
        super.onStart();
    }

    @Override
    protected void onPause() {
        super.onPause();
        dismissDialog();
    }

    @Override
    protected void onStop() {
        super.onStop();
        cancelALLCardSearch();
        handler.removeCallbacksAndMessages(null);
        this.finish();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
    }

    public void startSearchCard(int... cards) {
        if (null == cards || cards.length == 0){
            throw new RuntimeException(getString(R.string.please_configure_read_card));
        }
        for (int card : cards) {
            switch (card) {
                case SearchCardConfig.CARD_IC:
                    startSearchIc();
                    break;
                case SearchCardConfig.CARD_MSR:
                    startSearchMsr();
                    break;
                case SearchCardConfig.CARD_RF:
                    startSearchRf();
                    break;
                default:
                    break;
            }
        }
    }

    private void startSearchRf() {
        rfCardDevice = posDeviceManager.getPICCCardDevice();
        rfCardDevice.listenForCard(rfCardHandleListener, SEARCH_RF_TIME_OUT);
    }

    private void startSearchMsr() {
        msrDevice = posDeviceManager.getMsrDevice();
        msrDevice.listenForSwipe(msrCardHandlerListener, SEARCH_MSR_TIME_OUT);
    }

    private void startSearchIc() {
        smartCardDevice = posDeviceManager.getICCCardDevice();
        smartCardDevice.listenForCard(smartCardHandlerListener, SEARCH_IC_TIME_OUT);
    }

    /**
     * ic卡寻卡监听
     */
    private OnICCCardHandlerListener smartCardHandlerListener = new OnICCCardHandlerListener() {
        @Override
        public void handleCardReaderResult(int resultCode, ICCCardSearchResult result) {
            switch (resultCode) {
                case CardConstants.RESULT_SUCCESS:
                    searchCardSuccess();
                    startEmv(SearchCardConfig.CARD_IC);
                    break;
                case CardConstants.RESULT_ERROR_MULTI_CARD:
                    log("BaseSDKOperationResult.ERROR_MULTI_CARD");
                    break;
                case CardConstants.RESULT_ERR_READFAIL:
                    log("BaseSDKOperationResult.ERR_READFAIL");
                    break;
                case CardConstants.RESULT_ERR_GENERAL_ERROR:
                    log("BaseSDKOperationResult.ERR_GENERAL_ERROR");
                    break;
                case CardConstants.RESULT_ERR_TIMEOUT:
                    tradeFailure(resultCode);
                    log("BaseSDKOperationResult.ERR_TIMEOUT");
                    break;
                case CardConstants.RESULT_ERR_CANCEL:
                    log("BaseSDKOperationResult.CANCEL");
                    break;
                default:
                    break;
            }
        }
    };
    /**
     * 非接卡监听
     */
    private OnPICCCardHandleListener rfCardHandleListener = new OnPICCCardHandleListener() {
        @Override
        public void handleCardReaderResult(int resultCode, PICCCardSearchResult rfCardSearchResult) {
            switch (resultCode) {
                case CardConstants.RESULT_SUCCESS:
                    searchCardSuccess();
                    startEmv(SearchCardConfig.CARD_RF);
                    break;
                case CardConstants.RESULT_ERROR_MULTI_CARD:
                    log("BaseSDKOperationResult.ERROR_MULTI_CARD");
                    break;
                case CardConstants.RESULT_ERR_READFAIL:
                    log("BaseSDKOperationResult.ERR_READFAIL");
                    break;
                case CardConstants.RESULT_ERR_GENERAL_ERROR:
                    log("BaseSDKOperationResult.ERR_GENERAL_ERROR");
                    break;
                case CardConstants.RESULT_ERR_TIMEOUT:
                    tradeFailure(resultCode);
                    log("BaseSDKOperationResult.ERR_TIMEOUT");
                    break;
                case CardConstants.RESULT_ERR_CANCEL:
                    log("BaseSDKOperationResult.CANCEL");
                    break;
                default:
                    break;

            }
        }
    };
    /**
     * 磁条卡寻卡监听
     */
    private OnMSRCardHandlerListener msrCardHandlerListener = new OnMSRCardHandlerListener() {
        @Override
        public void handleCardReaderResult(int resultCode, MSRTrackData msrTrackData) {
            switch (resultCode) {
                case CardConstants.RESULT_SUCCESS:
                    if (msrTrackData != null) {
                        cardNum = msrTrackData.getCardNo();
                        startEmv(SearchCardConfig.CARD_MSR);
                    } else {
                        searchCardFailure();
                    }
                    break;
                case CardConstants.RESULT_ERROR_MULTI_CARD:
                    log("BaseSDKOperationResult.ERROR_MULTI_CARD");
                    break;
                case CardConstants.RESULT_ERR_READFAIL:
                    log("BaseSDKOperationResult.ERR_READFAIL");
                    break;
                case CardConstants.RESULT_ERR_GENERAL_ERROR:
                    log("BaseSDKOperationResult.ERR_GENERAL_ERROR");
                    break;
                case CardConstants.RESULT_ERR_TIMEOUT:
                    tradeFailure(resultCode);
                    log("BaseSDKOperationResult.ERR_TIMEOUT");
                    break;
                case CardConstants.RESULT_ERR_CANCEL:
                    log("BaseSDKOperationResult.CANCEL");
                    break;
                default:
                    break;

            }
        }
    };

    private PINResult inputPin(long amount, String cardNO) {
        final PINResult pinResult = new PINResult();
        startPinPad(amount, cardNO, new OnPinPadEventListener() {
            @Override
            public void onInputResult(int retCode, byte[] data) {
                if (retCode == PINPadConstants.RESULT_SUCCESS) {
                    pinResult.setResultCode(PINResult.PIN_Input_Success);
                    pinResult.setPinBlock(data);
                } else {
                    pinResult.setResultCode(PINResult.PIN_Input_Failure);
                }
                LockUtils.toNotify();
            }

            @Override
            public void onSendKey(int len, byte keyCode) {

            }
        });
        LockUtils.toWait(30 * 1000);
        return pinResult;
    }

    public void startEmv(int cardType) {
        if (cardType == SearchCardConfig.CARD_IC || cardType == SearchCardConfig.CARD_RF) {
            EmvUtils.loadAID();
            EmvUtils.loadCAPK();
            EmvUtils.loadTerminalConfig();
            EMVTransData transData = new EMVTransData();
            transData.setAmount(amountPayMoney);
            transData.setOtherAmount(0);
            transData.setKernelID(KernelID.ICC_KERNEL_ID_0_EMV);
            transData.setTransType(TransType.TRANS_TYPE_PURCHASE);
            transData.setFlow(TransFlow.SDK_ICC_ALL_FLOW);
            transData.setTransDate(getCurrentDate());
            transData.setTransTime(getCurrentTime());
            transData.setTraceNo("000001");
            transData.setFixAID(null);
            transData.setChannelType(cardType == SearchCardConfig.CARD_IC ? EMVTransData.Channel_Type_IC : EMVTransData.Channel_Type_RF);
            emvCallbackListener = new EmvCallbackListener(this, transData, new EmvCallbackListener.EmvOnTransResultListener() {
                @Override
                public void onTransResult(PINResult pinResult, int code) {
                    if (code == EmvConstants.EMV_Result_OnlineWait) {
                        byte[] pinBlock = null;
                        //If the EMV process does not request a PIN,it will be requested based on business requirements.
                        if (pinResult == null) {
                            //TODO Maybe in the EMV process, a PIN is not requested
                            // If you want to force the PIN entry, it should be invoked for password input at this point.
                        } else {
                            pinBlock = pinResult.getPinBlock();
                        }
                        LedControl.processing();
                        //TODO add your online request

                        //TODO Continue If online response is successfully,
                        byte[] responseCode = null;//field39
                        String field55 = null;//field55
                        EmvProcessHandler emvHandler = new EmvProcessHandler(transData, emvCallbackListener, responseCode, field55);
                        int secondProcessResult = EmvConstants.EMV_Result_TransOnlineApprove;
                        if (emvHandler.requiresEmvSecondGac()) {
                            showDialog(getString(R.string.emv_second_gac_process));
                            secondProcessResult = emvHandler.emvSecondGacProcess();
                            dismissDialog();
                        }
                        if (emvHandler.requiresSecondTap()) {
                            emvHandler.emvSecondTapProcess(PaymentActivity.this);
                        }

                        TradeResult result = emvDevice.getTradeResult();
                        if (result.getKernelID() == ICC_KERNEL_ID_9_PURE && secondProcessResult == EmvConstants.EMV_Result_TransOnlineApprove) {
                            int tapFlowResult = emvDevice.purePayGetSecondTapFlowTransResult();
                            if (tapFlowResult != -1) {
                                secondProcessResult = tapFlowResult;
                            }
                        }
                        /**
                         * TODO:
                         * Due to simulated script data, in the event of script execution failure,
                         * a reversal will be initiated. In the testing environment, it will be treated as
                         * a successful transaction, but in the production environment, this behavior should be removed.
                         */
                        if (secondProcessResult == EmvConstants.EMV_Result_NeedReversal) {
                            secondProcessResult = EmvConstants.EMV_Result_TransOnlineApprove;
                        }
                        if (secondProcessResult == EmvConstants.EMV_Result_TransOnlineApprove || secondProcessResult == EmvConstants.EMV_Result_TransOK_ARPCErr) {
                            tradeSuccess();
                            printResult();
                        } else {
                            tradeFailure(EmvUtils.getErrorMsgByErrorCode(PaymentActivity.this, secondProcessResult));
                        }
                    } else if (code == EmvConstants.EMV_Result_TransOfflineApprove) {
                        //TODO Offline transactions successfully deal.
                        tradeSuccess();
                    } else if ((code == EmvConstants.EMV_Result_SeePhoneErr || code == EmvConstants.EMV_Result_IccCommandErr)) {
                        EntryPointOutcomeParam outcomeParam = emvDevice.entryPointGetOutcome();
                        if (outcomeParam != null && outcomeParam.getStart() == 0x01) {
                            ToastUtils.showToast(getString(code == EmvConstants.EMV_Result_SeePhoneErr ?
                                    R.string.emv_see_phone_retry : R.string.emv_icc_cmd_err_retry));
                            dismissDialog();
                            cancelALLCardSearch();
                            startSearchCard(SearchCardConfig.CARD_RF);
                        } else {
                            tradeFailure(EmvUtils.getErrorMsgByErrorCode(PaymentActivity.this, code));
                        }
                    } else {
                        tradeFailure(EmvUtils.getErrorMsgByErrorCode(PaymentActivity.this, code));
                    }
                }
            });
            emvDevice.process(transData, emvCallbackListener);
        } else {
            PINResult pinResult = inputPin(amountPayMoney, cardNum);
            if (pinResult.getResultCode() == PINResult.PIN_Input_Success){
                tradeSuccess();
                printResult();
            }else {
                tradeFailure(getString(R.string.pay_fail_pin_input));
            }
        }
    }

    private int[] getTagList(String[] tags) {
        List<Integer> list = new ArrayList<>();
        for (String tag : tags) {
            try {
                int iTag = Integer.parseInt(tag, 16);
                list.add(iTag);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        int[] iTags = new int[list.size()];
        for (int i = 0; i < iTags.length; i++) {
            iTags[i] = list.get(i);
        }
        return iTags;
    }

    private String getTagString(String tag) {
        int[] tags = new int[1];
        tags[0] = Integer.parseInt(tag, 16);
        return ByteUtils.byteArray2HexString(emvDevice.getTLVList(tags));
    }

    private String getPrintEmvTagInfo() {
        return "ARQC:" + getTagString("9F26") + " TVR:" + getTagString("95") + " CSN:" + getTagString("5F34") + "\n"
                + "AID:" + getTagString("84") + " TSI:" + getTagString("9B") + " ATC:" + getTagString("9F36") + "\n"
                + "APPLAB:" + getTagString("50") + " APPName:" + getTagString("9F12") + "\n"
                + "NUM:" + getTagString("9F37") + "\n"
                + "AIP:" + getTagString("82") + " TermCAP:" + getTagString("9F33") + " CVMR:" + getTagString("9F34") + "\n"
                + "IAD:" + getTagString("9F10") + "\n";
    }

    private void initView() {
        titleBar.setTitle(getString(R.string.choose_payment_methods));
        String payMoney = getIntent().getStringExtra(Constants.PAY_MONEY);
        formatMoney(payMoney);
    }

    private void startPinPad(long amount, String cardNO, OnPinPadEventListener listener) {
        if (pinPadDevice == null) {
            tradeFailure(-2);
            return;
        }
        PinBlockBuildInfo pinBlockBuildInfo = new PinBlockBuildInfo(KEY_ALGORITHM_TYPE_DES_2, 2,
                PINBLOCK_MODE_ISO_9564_0, cardNO, ByteUtils.hexString2ByteArray(StringUtil.getCardPan(cardNO)),
                6, 6);
        pinBlockBuildInfo.setAmount(amount);
        pinPadDevice.listenForPinBlock(pinBlockBuildInfo, listener, SEARCH__TRADE_TIME_OUT);
    }

    public void formatMoney(String payMoney) {
        if (!TextUtils.isEmpty(payMoney)){
            String[] split = payMoney.split("\\.");
            long yuan;
            if (split.length <= 1) {
                yuan = Long.parseLong(payMoney);
                amountPayMoney = yuan * 100;
                showMoneyWithDecimal(payMoney,null);
            } else {
                yuan = Long.parseLong(split[0]);
                int fen = Integer.parseInt(split[1]);
                String decimals = "." + split[1];
                if (split[1].length()==1){
                    amountPayMoney = yuan * 100 + fen * 10L;
                }else {
                    amountPayMoney = yuan * 100 + fen;
                }
                showMoneyWithDecimal(split[0],decimals);
            }
        }else {
            throw new RuntimeException(BaseApplication.getInstance().getString(R.string.amount_cannot_be_empty));
        }
    }

    private String getCurrentDate() {
        SimpleDateFormat formatter = new SimpleDateFormat("yyMMdd", Locale.CHINA);
        Date date = new Date(System.currentTimeMillis());
        return formatter.format(date);
    }

    private String getCurrentTime() {
        SimpleDateFormat formatter = new SimpleDateFormat("HHmmss", Locale.CHINA);
        Date date = new Date(System.currentTimeMillis());
        return formatter.format(date);
    }

    public void showMoneyWithDecimal(String money, String decimal) {
        if (TextUtils.isEmpty(decimal)) {
            etPayAmountDecimal.setVisibility(View.GONE);
        }
        etPayAmountDecimal.setVisibility(View.VISIBLE);
        etPayAmountInteger.setText(money);
        etPayAmountDecimal.setText(decimal);
    }

    private void cancelALLCardSearch(){
        cancelMsrDevice();
        cancelSmartDevice();
        cancelRfCardDevice();
    }

    private void cancelSmartDevice() {
        if (smartCardDevice != null) {
            smartCardDevice.cancel();
        }
    }

    private void cancelRfCardDevice() {
        if (rfCardDevice != null) {
            rfCardDevice.cancel();
        }
    }

    private void cancelMsrDevice() {
        if (msrDevice != null) {
            msrDevice.cancel();
        }
    }

    public void searchCardSuccess() {
        voiceHelper.play();
        showDialog(getString(R.string.please_donot_move_or_pull_out_bank_card));
    }

    public void searchCardFailure() {
        showDialog(getString(R.string.card_search_failed));
    }

    public void tradeSuccess() {
        LedControl.close();
        Intent intent = new Intent();
        intent.setClass(this, TransactionResultActivity.class);
        intent.putExtra(Constants.EXTRA_TRANSACTION_RESULT, Constants.TRANSACTION_SUCCESS);
        startActivity(intent);
        finish();
    }

    public void tradeFailure(int errorCode) {
        LedControl.close();
        Log.d("reason", errorCode + "");
        Intent intent = new Intent();
        intent.setClass(this, TransactionResultActivity.class);
        intent.putExtra(Constants.EXTRA_TRANSACTION_RESULT, Constants.TRANSACTION_FAIL);
        intent.putExtra(Constants.EXTRA_ERROR_CODE, errorCode);
        startActivity(intent);
        finish();
    }

    public void tradeFailure(String errorMsg) {
        LedControl.close();
        Log.d("reason", errorMsg + "");
        Intent intent = new Intent();
        intent.setClass(this, TransactionResultActivity.class);
        intent.putExtra(Constants.EXTRA_TRANSACTION_RESULT, Constants.TRANSACTION_FAIL);
        intent.putExtra(Constants.EXTRA_ERROR_MSG, errorMsg);
        startActivity(intent);
        finish();
    }

    private void showDialog(final String msg) {
        Message message = Message.obtain();
        message.what = DIALOG_SHOW;
        message.obj = msg;
        handler.sendMessage(message);
    }

    private void dismissDialog() {
        Message message = Message.obtain();
        message.what = DIALOG_DISMISS;
        handler.sendMessage(message);
    }

    private void log(String msg) {
        Log.d(TAG, msg);
    }

    @Override
    public boolean handleMessage(Message msg) {
        switch (msg.what){
            case DIALOG_SHOW:
                if (hintDialog==null){
                    hintDialog = new HintDialog(PaymentActivity.this,R.style.MyDialog);
                }
                Log.d(TAG, "handleMessage: DIALOG_SHOW");
                hintDialog.setMsg((String) msg.obj);
                hintDialog.show();
                break;
            case DIALOG_DISMISS:
                if (hintDialog!=null) {
                    Log.d(TAG, "handleMessage: DIALOG_DISMISS");
                    hintDialog.dismiss();
                    hintDialog.clearAnim();
                }
                break;
            default:
                break;
        }
        return false;
    }

    private String getPrinterTime() {
        String pattern = "yyyy-MM-dd hh:mm:ss";
        SimpleDateFormat dateFormat = new SimpleDateFormat(pattern, Locale.getDefault());
        sysDate = dateFormat.format(new Date(System.currentTimeMillis()));
        return sysDate;
    }

    private TextFormat getTextFormat(PrintAlign align, int fontSize) {
        TextFormat format = new TextFormat();
        format.setAlign(align);
        format.setFontSize(fontSize);
        return format;
    }

    private void printResult() {
        final PrinterDevice printerDevice = posDeviceManager.getPrinterDevice();
        TextFormat format = new TextFormat();
        format.setAlign(PrintAlign.FORMAT_ALIGN_CENTER);
        format.setFontSize(PrintFontSize.FORMAT_FONT_SIZE_EXTRA_LARGE);
        format.setBold(true);
        //构造方法的字符格式这里如果小数不足2位,会以0补足.
        DecimalFormat decimalFormat = new DecimalFormat("0.00");
        String money = decimalFormat.format(amountPayMoney / 100f);
        log(money);
        printerDevice.printText(format, getString(R.string.purchase_order) + "\n");
        format.setAlign(PrintAlign.FORMAT_ALIGN_LEFT);
        printerDevice.printText(null, getString(R.string.business_name) + "\n");
        printerDevice.printText(null, getString(R.string.merchant_number) + ":83160205411H001\n");
        printerDevice.printText(null, getString(R.string.terminal_number) + ":A0001111\n");
        printerDevice.printText(null, getString(R.string.serial_number) + ":356284618524699019\n");
        printerDevice.printText(null, getString(R.string.issuer) + ":" + getString(R.string.bctc) + "\n");
        printerDevice.printText(null, getString(R.string.acquirer) + ":48316020\n");
        printerDevice.printText(null, getString(R.string.card_number) + ":" + cardNum + "\n");
        printerDevice.printText(format, getString(R.string.transaction_type) + "\n");
        printerDevice.printText(null, getString(R.string.auth_no) + ":633731");
        printerDevice.printMultiText(null, getString(R.string.batch_no) + ":000001", getString(R.string.voucher_no) + ":000001");
        printerDevice.printText(null, getString(R.string.refer_no) + ":309609404521");
        printerDevice.printText(null, getString(R.string.operate_no) + ":01");
        printerDevice.printText(null, getString(R.string.transaction_date) + ":" + getPrinterTime() + "\n");
        printerDevice.printText(format, getString(R.string.transaction_amount) + ":RMB" + money + getString(R.string.yuan) + "\n");
        printerDevice.printDottedLines(null, 1);
        printerDevice.printText(null, getString(R.string.peference) + ":\n");
        printerDevice.printText(getTextFormat(PrintAlign.FORMAT_ALIGN_LEFT, PrintFontSize.FORMAT_FONT_SIZE_SMALL), getPrintEmvTagInfo());
        printerDevice.printText(null, getString(R.string.card_hold_sign) + "\n");
        if (amountPayMoney <= 1000 * 100) {
            printerDevice.printText(getTextFormat(PrintAlign.FORMAT_ALIGN_CENTER, PrintFontSize.FORMAT_FONT_SIZE_SMALL), BaseApplication.getInstance().getString(R.string.amount_limit_free_sign, decimalFormat.format(1000)) + "\n");
        }
        printerDevice.printText(getTextFormat(PrintAlign.FORMAT_ALIGN_CENTER, PrintFontSize.FORMAT_FONT_SIZE_SMALL), getString(R.string.confirm_trade) + "\n");
        printerDevice.printDottedLines(null, 1);
        printerDevice.printText(getTextFormat(PrintAlign.FORMAT_ALIGN_RIGHT, PrintFontSize.FORMAT_FONT_SIZE_MEDIUM), getString(R.string.merchant_copy) + "\n");
        printerDevice.printDottedLines(null, 1);
        printerDevice.printText(null, "\n\n\n\n\n");
        printerDevice.startPrint(new OnPrintTaskListener() {
            @Override
            public void onPrintResult(int i) {
                if (i == PrinterConstants.TASK_STATUS_SUCCESS) {
                    System.out.print("printer success");
                    printerDevice.cancel();
                } else {
                    System.out.println("printer fail");
                }
            }
        });
    }
}
