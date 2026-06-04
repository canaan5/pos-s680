package com.teqpace.kashpay_pos.helper

import java.util.regex.Pattern


enum class CardType {
    UNKNOWN,
    VERVE,
    VISA("^4[0-9]{12}(?:[0-9]{3}){0,2}$"),
    MASTERCARD("^(?:5[1-5]|2(?!2([01]|20)|7(2[1-9]|3))[2-7])\\d{14}$"),
    AMERICAN_EXPRESS("^3[47][0-9]{13}$"),
    DINERS_CLUB("^3(?:0[0-5]\\d|095|6\\d{0,2}|[89]\\d{2})\\d{12,15}$"),
    DISCOVER("^6(?:011|[45][0-9]{2})[0-9]{12}$"),
    JCB("^(?:2131|1800|35\\d{3})\\d{11}$"),
    CHINA_UNION_PAY("^62[0-9]{14,17}$");

    private var pattern: Pattern?

    constructor() {
        pattern = null
    }

    constructor(pattern: String) {
        this.pattern = Pattern.compile(pattern)
    }

    companion object {
        // 6-digit Verve BINs (most specific — checked first).
        private val VERVE_BIN_6 = setOf(
            "506099", "506100", "506101", "506102", "506103", "506104",
            "506105", "506106", "506107", "506108", "506109", "506110",
            "627878", "628020", "628051", "639352", "650002", "650003"
        )

        // 4-digit Verve prefixes (catch-all for issuers under these ranges).
        // Must be checked before DISCOVER (65xx) and MASTERCARD/JCB patterns to
        // avoid mis-classifying Verve cards under overlapping ranges.
        private val VERVE_BIN_4 = setOf(
            "5060", "5061", "5078", "5079",
            "6280", "6371", "6390", "6500"
        )

        fun detect(cardNumber: String): CardType {
            if (cardNumber.length < 6) {
                return UNKNOWN
            }

            val bin6 = cardNumber.substring(0, 6)
            val bin4 = cardNumber.substring(0, 4)
            if (bin6 in VERVE_BIN_6 || bin4 in VERVE_BIN_4) {
                return VERVE
            }

            for (cardType in values()) {
                val p = cardType.pattern ?: continue
                if (p.matcher(cardNumber).matches()) {
                    return cardType
                }
            }
            return UNKNOWN
        }
    }
}
