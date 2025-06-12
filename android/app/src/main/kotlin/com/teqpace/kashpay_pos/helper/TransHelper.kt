package com.teqpace.kashpay_pos.helper

import android.content.Context
import org.jpos.iso.ISOException
import org.jpos.iso.ISOMsg
import org.jpos.iso.ISOUtil
import org.jpos.iso.packager.GenericPackager
import java.math.BigInteger
import java.security.MessageDigest
import java.security.NoSuchAlgorithmException


class TransHelper {

    companion object {
        @JvmStatic fun setMessageHash(msg: ISOMsg, sessionKey: String, context: Context): ISOMsg {
            var hash: String

            try {
                msg.packager = GenericPackager(context.assets.open("fields.xml"))
                val md = MessageDigest.getInstance("SHA-256")
                md.update(ISOUtil.hex2byte(sessionKey))

                val dump = msg.pack()
                md.update(dump, 0, dump.size - 64)

                hash = BigInteger(1, md.digest()).toString(16)
                if (hash.length < 64) {
                    val numberOfZeroes = 64 - hash.length
                    var zeroes = ""

                    for (i in 0 until numberOfZeroes)
                        zeroes += "0"

                    hash = zeroes + hash

                }

                msg.set(128, hash.toUpperCase())
                println("Utilities ::  HashValue with zeroes: $hash")

            } catch (ex: NoSuchAlgorithmException) {
                ex.printStackTrace()
            } catch (ex: ISOException) {
                ex.printStackTrace()
            }

            return msg
        }

        @JvmStatic fun getResponse(code : Int ) : String {
            val response = arrayOf(
                "Approved or completed successfully",
                "Refer to card issuer",
                "Refer to card issuer, special condition",
                "Invalid merchant",
                "Pick-up card",
                "Do not honor",
                "Error",
                "Pick-up card, special condition",
                "Honor with identification",
                "Request in progress",
                "Approved, partial",
                "Approved, VIP",
                "Invalid transaction",
                "Invalid amount",
                "Invalid card number",
                "No such issuer",
                "Approved, update track 3",
                "Customer cancellation",
                "Customer dispute",
                "Re-enter transaction",
                "Invalid response",
                "No action taken",
                "Suspected malfunction",
                "Unacceptable transaction fee",
                "File update not supported",
                "Unable to locate record",
                "Duplicate record",
                "File update edit error",
                "File update file locked",
                "File update failed",
                "Format error",
                "Bank not supported",
                "Completed partially",
                "Expired card, pick-up",
                "Suspected fraud, pick-up",
                "Contact acquirer, pick-up",
                "Restricted card, pick-up",
                "Call acquirer security, pick-up",
                "PIN tries exceeded, pick-up",
                "No credit account",
                "Function not supported",
                "Lost card",
                "No universal account",
                "Stolen card",
                "No investment account",
                "",
                "",
                "",
                "",
                "",
                "",
                "Not sufficient funds",
                "No check account",
                "No savings account",
                "Expired card",
                "Incorrect PIN",
                "No card record",
                "Transaction not permitted to cardholder",
                "Transaction not permitted on terminal",
                "Suspected fraud",
                "Contact acquirer",
                "Exceeds withdrawal limit",
                "Restricted card",
                "Security violation",
                "Original amount incorrect",
                "Exceeds withdrawal frequency",
                "Call acquirer security",
                "Hard capture",
                "Response received too late",
                "",
                "",
                "",
                "",
                "",
                "",
                "PIN tries exceeded",
                "",
                "Intervene, bank approval required",
                "Intervene, bank approval required for partial amount",
                "",
                "",
                "",
                "",
                "",
                "",
                "",
                "",
                "",
                "",
                "",
                "Cut-off in progress",
                "Issuer or switch inoperative",
                "Routing error",
                "Violation of law",
                "Duplicate transaction",
                "Reconcile error",
                "System malfunction",
                "",
                "Exceeds cash limit"
            )

            return response.getOrNull(code) ?: "Withdrawal Failed"
        }
    }
}