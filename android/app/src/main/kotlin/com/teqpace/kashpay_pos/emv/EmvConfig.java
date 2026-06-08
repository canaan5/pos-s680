package com.teqpace.kashpay_pos.emv;

import com.teqpace.kashpay_pos.utils.ByteUtils;
import com.trendit.basesdk.device.emv.TerminalType;

public class EmvConfig {
    public static final String TAG = "EmvProcess";

    public static final int TMK_INDEX = 1;
    public static final int TPK_INDEX = 2;

    public static final int SEARCH_IC_TIME_OUT = 4 * 6000;

    public static final byte[] MERCHANT_CATE_CODE = ByteUtils.hexString2ByteArray("1234");
    public static final byte[] COUNTRY_CODE = ByteUtils.hexString2ByteArray("0566");
    public static final byte[] TRANS_CURRENCY_CODE = ByteUtils.hexString2ByteArray("0566");
    public static final byte TRANS_CURRENCY_EXP = 0x02;
    public static final byte[] TERMINAL_TRANS_PREDICABLE = ByteUtils.hexString2ByteArray("36000000");
    // Terminal Capabilities (tag 9F33), 3 bytes: card-input | CVM | security.
    // CVM byte forced to 0x40 = "enciphered PIN for online verification" ONLY.
    // It used to be 0xF0 (offline plaintext PIN + online PIN + signature +
    // offline enciphered PIN). Because offline PIN was advertised, most NGN
    // debit cards selected offline PIN from their CVM list, so the kernel
    // verified on-card and produced NO online PIN block — and cash-out then
    // cancelled at EMV_Result_OnlineWait with "PIN is required". Advertising
    // online PIN only makes the card fall through its CVM list to online PIN,
    // which yields the ISO-9564-0 PIN block the cash-out host auth needs.
    public static final byte[] TERMINAL_CAPABILITIES = ByteUtils.hexString2ByteArray("E040C8");
    public static final byte[] TRANS_REFER_CURRENCY_CODE = ByteUtils.hexString2ByteArray("0566");
    public static final byte TRANS_REFER_CURRENCY_EXP = 0x02;
    public static final boolean FORCE_ONLINE = true;
    public static final TerminalType TERMINAL_TYPE = TerminalType.TYPE_M_SERVER_ON_OFF;
    // Contactless kernels (PayPass / PayWave / qPBOC). Cash-out is contact-only
    // for this terminal, so disable them to avoid PayPass torn-log recovery
    // callbacks (onTornTransRecoverData) firing on every contact transaction
    // due to stale torn-records the kernel persists from prior interrupted
    // sessions. If contactless support is needed later, re-enable per kernel
    // and ensure processEnd() is called after every transaction.
    public static final boolean SUPPORT_QPBOC = false;
    public static final boolean SUPPORT_PAYPASS = false;
    public static final boolean SUPPORT_PAYWAVE = false;
    public static final byte[] PAYPASS_MERCHANT_CUSTOM_DATA = ByteUtils.hexString2ByteArray("1122334455667788990011223344556677889900");
    public static final byte PAYPASS_CARD_DATA_INPUT_CAPABILITY = 0x00;
    public static final byte PAYPASS_SECURITY_CAPABILITY = 0x08;
    public static final byte CVM_CAP_CVM_REQ = 0x60;
    public static final byte CVM_CAP_NO_CVM_REQ = 0x60;
    public static final byte MAG_CVM_CAP_CVM_REQ = 0x20;
    public static final byte MAG_CVM_CAP_NO_CVM_REQ = 0x20;
    public static final byte PAYPASS_KERNEL_CFG = 0x20;
    public static final boolean SUPPORT_PAYWAVE_DRL_CHECK = true;
    public static final boolean SUPPORT_DISCOVER_DPAS = true;
    public static final boolean SUPPORT_EXPRESS_PAY = true;
    public static final boolean SUPPORT_PURE_PAY = true;
    public static final byte[] DISCOVER_TERM_TRANS_PREDICABLE = ByteUtils.hexString2ByteArray("3700C000");
    public static final byte[] EXPRESS_ENHANCED_CTL_RD_CAP = ByteUtils.hexString2ByteArray("DCE00003");
    public static final byte[] PURE_TERM_CLS_CAP = ByteUtils.hexString2ByteArray("3600C003F9");
}
