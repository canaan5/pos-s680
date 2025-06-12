/*
 * Copyright (c) 2011-2015. ShenZhen iBOXPAY Information Technology Co.,Ltd.
 *
 * All right reserved.
 *
 * This software is the confidential and proprietary
 * information of iBoxPay Company of China.
 * ("Confidential Information"). You shall not disclose
 * such Confidential Information and shall use it only
 * in accordance with the terms of the contract agreement
 * you entered into with iBoxpay inc.
 */

package com.teqpace.kashpay_pos.utils;

public class TLV {

    private String tag;

    private int length;

    private String value;

    public TLV(String tag, int length, String value) {
        this.length = length;
        this.tag = tag;
        this.value = value;
    }

    public String getTag() {
        return tag;
    }

    public void setTag(String tag) {
        this.tag = tag;
    }

    public int getLength() {
        return length;
    }

    public void setLength(int length) {
        this.length = length;
    }

    public String getValue() {
        return value;
    }

    public void setValue(String value) {
        this.value = value;
    }

    public byte[] getByteValue() {
        return value == null ? null : ByteUtils.hexString2ByteArray(value);
    }
    @Override
    public String toString() {

        return "tag=[" + this.tag + "]," + "length=[" + this.length + "],"
                + "value=[" + this.value + "]";
    }

    public String toHexString() {
        String length = getValueLenStr(this.length);
        return tag + length + value;
    }

    private static String getValueLenStr(int len) {
        int offset = 0;
        byte[] temp = new byte[4];
        if (len < 128) {
            temp[offset++] = (byte) len;
        } else if (len < 256) {
            temp[offset++] = (byte) 0x81;
            temp[offset++] = (byte) len;
        } else {
            temp[offset++] = (byte) 0x82;
            temp[offset++] = (byte) (len >> 8);
            temp[offset++] = (byte) len;
        }
        byte[] lenBytes = new byte[offset];
        System.arraycopy(temp, 0, lenBytes, 0, offset);
        return ByteUtils.byteArray2HexString(lenBytes);
    }
}
