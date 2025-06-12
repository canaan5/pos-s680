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

import android.text.TextUtils;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;


public class TLVUtils {

    public static List<TLV> parseTLVList(String tlvListData) {
        if (TextUtils.isEmpty(tlvListData)) {
            return null;
        }
        return builderTLV(tlvListData.toUpperCase());
    }

    public static TLV parseTLV(String hexString) {
        if(TextUtils.isEmpty(hexString)) {
            return null;
        }
        int position = 0;
        String _hexTag = getUnionTag(hexString, position);
        position += _hexTag.length();
        LPositon l_position = getUnionLAndPosition(hexString, position);
        int _vl = l_position.get_vL();
        position = l_position.get_position();
        String _value = hexString.substring(position, position + _vl * 2);
        return new TLV(_hexTag, _vl, _value);
    }

    private static List<TLV> builderTLV(String hexString) {
        List<TLV> tlvs = new ArrayList<TLV>();

        int position = 0;
        while (position != hexString.length()) {
            String _hexTag = getUnionTag(hexString, position);
            position += _hexTag.length();

            LPositon l_position = getUnionLAndPosition(hexString, position);
            int _vl = l_position.get_vL();

            position = l_position.get_position();

            String _value = hexString.substring(position, position + _vl * 2);

            position = position + _value.length();

            tlvs.add(new TLV(_hexTag, _vl, _value));
        }
        return tlvs;
    }

    public static Map<String, TLV> parseTLVMap(String tlvListData) {
        if (TextUtils.isEmpty(tlvListData)) {
            return null;
        }
        return builderKeyAndTLV(tlvListData.toUpperCase());
    }

    public static String dumpTLVMap(Map<String, TLV> tlvMap) {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, TLV> entry : tlvMap.entrySet()) {
            TLV tlv = entry.getValue();
            if (tlv != null) {
                sb.append(tlv.getTag());
                sb.append(ByteUtils.toHex(tlv.getLength()));
                sb.append(tlv.getValue());
            }
        }
        return sb.toString().toUpperCase();
    }

    private static Map<String, TLV> builderKeyAndTLV(String hexString) {

        Map<String, TLV> tlvs = new HashMap<String, TLV>();

        int position = 0;
        while (position != hexString.length()) {
            String _hexTag = getUnionTag(hexString, position);
            position += _hexTag.length();
            LPositon l_position = getUnionLAndPosition(hexString, position);
            int _vl = l_position.get_vL();
            position = l_position.get_position();
            String _value = hexString.substring(position, position + _vl * 2);
            position = position + _value.length();
            tlvs.put(_hexTag, new TLV(_hexTag, _vl, _value));
        }
        return tlvs;
    }

    /**
     * return the len of the last Value
     *
     * @param hexString
     * @param position
     * @return
     */
    private static LPositon getUnionLAndPosition(String hexString, int position) {

        String firstByteString = hexString.substring(position, position + 2);
        int i = Integer.parseInt(firstByteString, 16);
        String hexLength = "";

        if (((i >>> 7) & 1) == 0) {
            hexLength = hexString.substring(position, position + 2);
            position = position + 2;

        } else {
            //When the leftmost bit is 1, obtain the value of the following 7 bits
            int _L_Len = i & 127;
            position = position + 2;
            hexLength = hexString.substring(position, position + _L_Len * 2);
            //Position represents the first byte, and the following indicates
            //how many bytes are used to represent the subsequent Value.
            position = position + _L_Len * 2;

        }
        return new LPositon(Integer.parseInt(hexLength, 16), position);

    }

    private static String get3ByteTag(String hexString, int position) {
        if (hexString == null || hexString.length() < position + 6) {
            return null;
        }
        String firstByte = hexString.substring(position, position + 6);
        if (firstByte.equals("DF8101")
                || firstByte.equals("DF8102")
                || firstByte.equals("DF8103")
                || firstByte.equals("DF8104")
                || firstByte.equals("DF8105")
                || firstByte.equals("DF8106")
                || firstByte.equals("DF8107")
                || firstByte.equals("DFC108")
                || firstByte.equals("DFC109")
                || firstByte.equals("DFC10A")
        ) {
            return firstByte;
        }
        return null;
    }

    private static String getUnionTag(String hexString, int position) {
        String threeByteTag = get3ByteTag(hexString, position);
        if (threeByteTag != null) {
            return threeByteTag;
        }
        String firstByte = hexString.substring(position, position + 2);
        int i = Integer.parseInt(firstByte, 16);
        if ((i & 0x1f) == 0x1f) {
            String secondByte = hexString.substring(position + 2, position + 4);
            i = Integer.parseInt(secondByte, 16);
            if ((i & 0x80) == 0x80){//three byte tag
                return hexString.substring(position, position + 6);
            }
            return hexString.substring(position, position + 4);

        } else {
            return hexString.substring(position, position + 2);
        }

    }

    public static int[] getTagList(String[] tags) {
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

    static class LPositon {
        private int _vL;
        private int _position;

        public LPositon(int _vL, int position) {
            this._vL = _vL;
            this._position = position;
        }

        public int get_vL() {
            return _vL;
        }

        public void set_vL(int _vL) {
            this._vL = _vL;
        }

        public int get_position() {
            return _position;
        }

        public void set_position(int _position) {
            this._position = _position;
        }

    }
}
