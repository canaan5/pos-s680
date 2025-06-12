package com.trendit.tradedemo.payment.config;


/**
 * @author PVer
 */
public class SearchCardConfig {
    public static final int CARD_IC = 0;
    public static final int CARD_RF = 1;
    public static final int CARD_MSR = 2;
    private int[] cards;

    /**
     * 设置需要寻找什么模式的卡
     * @param cards 可变参数 CARD_IC CARD_RF CARD_MSR
     */
    public void setCard(int... cards) {
        this.cards = cards;
    }

    public int[] getCard(){
        return cards;
    }
}
