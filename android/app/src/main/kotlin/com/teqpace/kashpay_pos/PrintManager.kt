package com.teqpace.kashpay_pos

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import com.trendit.basesdk.POSDeviceManager
import com.trendit.basesdk.device.printer.OnPrintTaskListener
import com.trendit.basesdk.device.printer.PrinterConstants
import com.trendit.basesdk.device.printer.PrinterDevice
import com.trendit.basesdk.device.printer.format.BitmapFormat
import com.trendit.basesdk.device.printer.format.PrintAlign
import com.trendit.basesdk.device.printer.format.PrintDensity
import com.trendit.basesdk.device.printer.format.PrintFontSize
import com.trendit.basesdk.device.printer.format.TextFormat

class PrintManager {

    private val printer: PrinterDevice = POSDeviceManager.getInstance().printerDevice

    fun printCashout(context: Context, data: HashMap<String, Any>) {

        // Darkest density for a bold, legible receipt
        printer.setPrintDensity(PrintDensity.FORMAT_DENSITY_DARKER)

        val format = TextFormat()
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false

        var status = "DECLINED"
        if (data["response_code"] == "00") {
            status = "APPROVED"
        }

        //Print Logo
        val bitmap = BitmapFactory.decodeResource(context.resources, R.drawable.print_logo)
        val logoWidth = 370
        val logoHeight = bitmap.height * logoWidth / bitmap.width
        val logo = Bitmap.createScaledBitmap(bitmap, logoWidth, logoHeight, true)
        val bitmapFormat = BitmapFormat()
        bitmapFormat.align = PrintAlign.FORMAT_ALIGN_CENTER
        bitmapFormat.height = logoHeight
        bitmapFormat.width = logoWidth
        printer.printBitmap(bitmapFormat, logo)

        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        printer.printText(format, "${data["address"]}\n")

        printer.printDottedLines(format, 1)

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE
        printer.printText(format, "WITHDRAWAL\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE
        printer.printText(format, "CUSTOMER'S COPY\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_EXTRA_LARGE
        printer.printText(format, status + "\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        printer.printDottedLines(format, 1)

        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        printer.printMultiText(format, "AGENT:", "${data["agent_name"]}\n")

        printer.printMultiText(format, "TID:", "${data["tid"]}\n")
//        printer.printMultiText(format, "MID:", "${data["mid"]}\n")
        printer.printMultiText(format, "RRN:", "${data["rrn"]}\n")
        printer.printMultiText(format, "DATE:", "${data["date"]}\n")
        printer.printDottedLines(format, 1)

        printer.printMultiText(format, "PAN:", "${data["pan"]}\n")
        printer.printMultiText(format, "STAN:", "${data["stan"]}\n")
        printer.printMultiText(format, "AUTH ID:", "${data["auth_id"]}\n")
        printer.printMultiText(format, "CARD TYPE:", "${data["card_type"]}\n")
        printer.printMultiText(format, "NAME:", "${data["name"]}\n")
        printer.printMultiText(format, "Expiry Date:", "${data["expiry_date"]}\n")
        printer.printMultiText(format, "AID:", "${data["aid"]}\n")

        printer.printDottedLines(format, 1)

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE

        printer.printText(format, "${data["amount"]}")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        printer.printDottedLines(format, 1)

        printer.printMultiText(format, "REFERENCE:", "${data["reference"]}\n")

        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        printer.printDottedLines(format, 1)

        printer.printText(format, BuildConfig.VERSION_NAME)
        printer.printText(format, "Powered by Cashbridge MFB")

        printer.printText(null, "\n\n\n\n\n")

        printer.startPrint(object : OnPrintTaskListener() {
            override fun onPrintResult(i: Int) {
                if (i == PrinterConstants.TASK_STATUS_SUCCESS) {
                    MainActivity.sendAction("PRINTED", "Printed successfully")
                    printer.cancel()
                } else {
                    MainActivity.sendAction("CANCELLED", "Print failed")
                }
            }
        })
    }


    fun printTransaction(context: Context, data: HashMap<String, Any>) {

        // Darkest density for a bold, legible receipt
        printer.setPrintDensity(PrintDensity.FORMAT_DENSITY_DARKER)

        var provider = "WALLET FUNDING"
        if (data["type"] != "fundinginboud") {
            provider = data["provider"].toString()
        }

        val format = TextFormat()
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false

        //Print Logo
        val bitmap = BitmapFactory.decodeResource(context.resources, R.drawable.print_logo)
        val logoWidth = 370
        val logoHeight = bitmap.height * logoWidth / bitmap.width
        val logo = Bitmap.createScaledBitmap(bitmap, logoWidth, logoHeight, true)
        val bitmapFormat = BitmapFormat()
        bitmapFormat.align = PrintAlign.FORMAT_ALIGN_CENTER
        bitmapFormat.height = logoHeight
        bitmapFormat.width = logoWidth
        printer.printBitmap(bitmapFormat, logo)

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_SMALL
        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        printer.printText(format, "${data["address"]}\n")

        printer.printDottedLines(format, 1)

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE
        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        printer.printText(format, "${data["type"]}\n")

        format.isBold = true
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        printer.printText(format, "CUSTOMER'S COPY\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_EXTRA_LARGE
        printer.printText(format, "${data["status"]}\n")
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false

        format.align = PrintAlign.FORMAT_ALIGN_LEFT

        printer.printDottedLines(format, 1)
        printer.printMultiText(format, "AGENT:", "${data["agent_name"]}\n")
        printer.printMultiText(format, "TID:", "${data["tid"]}\n")
        printer.printMultiText(format, "DATE:", "${data["date"]}\n")
        printer.printDottedLines(format, 1)

        if ( data["type"] == "BANK TRANSFER" ) {
            printer.printMultiText(format, "ACCOUNT NUMBER:", "${data["recipient"]}\n")
            printer.printMultiText(format, "ACCOUNT NAME:", "${data["account_name"]}\n")
            printer.printMultiText(format, "BANK NAME:", "${data["bank"]}\n")
        } else {
            printer.printMultiText(format, "RECIPIENT:", "${data["recipient"]}\n")
            printer.printMultiText(format, "PROVIDER:", "${provider}\n")
        }

        if ( data["type"] == "ELECTRICITY" ) {
            printer.printMultiText(format, "POWER TOKEN:", "${data["token"]}\n")
        }

        printer.printDottedLines(format, 1)

        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        format.isBold = true
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE
        printer.printText(format, "${data["amount"]}\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false
        printer.printDottedLines(format, 1)

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_SMALL
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        printer.printText(format, "${data["info"]}\n")

        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        printer.printDottedLines(format, 1)
        printer.printMultiText(format, "REFERENCE:", "${data["reference"]}\n")
        printer.printText(format, BuildConfig.VERSION_NAME + "\n")
        printer.printText(format, "Powered by Cashbridge MFB\n")

        printer.printText(null, "\n\n\n\n\n")

        printer.startPrint(object : OnPrintTaskListener() {
            override fun onPrintResult(i: Int) {
                if (i == PrinterConstants.TASK_STATUS_SUCCESS) {
                    MainActivity.sendAction("PRINTED", "Printed successfully")
                    printer.cancel()
                } else {
                    MainActivity.sendAction("CANCELLED", "Print failed")
                }
            }
        })
    }

    fun printManagerReport(context: Context, data: HashMap<String, Any>) {

        // Darkest density for a bold, legible receipt
        printer.setPrintDensity(PrintDensity.FORMAT_DENSITY_DARKER)

        val format = TextFormat()
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false

        // Print Logo
        val bitmap = BitmapFactory.decodeResource(context.resources, R.drawable.print_logo)
        val logoWidth = 370
        val logoHeight = bitmap.height * logoWidth / bitmap.width
        val logo = Bitmap.createScaledBitmap(bitmap, logoWidth, logoHeight, true)
        val bitmapFormat = BitmapFormat()
        bitmapFormat.align = PrintAlign.FORMAT_ALIGN_CENTER
        bitmapFormat.height = logoHeight
        bitmapFormat.width = logoWidth
        printer.printBitmap(bitmapFormat, logo)

        // Header Section
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_SMALL
        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        printer.printText(format, "${data["address"]}\n")

        printer.printDottedLines(format, 1)

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE
        format.isBold = true
        printer.printText(format, "TRANSACTION REPORT\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false
        printer.printText(format, "${data["filter_type"]}\n")

        printer.printDottedLines(format, 1)

        // Agent and Date Information
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        printer.printMultiText(format, "AGENT:", "${data["agent_name"]}\n")
        printer.printMultiText(format, "PRINT DATE:", "${data["print_date"]}\n")

        printer.printDottedLines(format, 1)

        // Statistics Section
        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_LARGE
        format.isBold = true
        printer.printText(format, "SUMMARY\n")

        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = false
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        printer.printMultiText(format, "TOTAL COUNT:", "${data["total_count"]} transactions\n")
        printer.printMultiText(format, "TOTAL AMOUNT:", "${data["total_amount"]}\n")

        printer.printDottedLines(format, 1)

        // Transaction List Header
        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_MEDIUM
        format.isBold = true
        printer.printText(format, "TRANSACTION DETAILS\n")

        printer.printDottedLines(format, 1)

        // Transaction List
        format.align = PrintAlign.FORMAT_ALIGN_LEFT
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_SMALL
        format.isBold = false

        val transactions = data["transactions"] as? List<HashMap<String, Any>>
        if (transactions != null) {
            for (transaction in transactions) {
                val service = transaction["service"] ?: ""
                val amount = transaction["amount"] ?: ""
                val status = transaction["status"] ?: ""
                val date = transaction["date"] ?: ""

                // Print each transaction on one line
                printer.printText(format, "${service.toString().take(7).padEnd(7)} ${amount.toString().take(12).padEnd(12)} ${status.toString().take(8).padEnd(8)} ${date}\n")
            }
        }

        printer.printDottedLines(format, 1)

        // Footer
        format.align = PrintAlign.FORMAT_ALIGN_CENTER
        format.fontSize = PrintFontSize.FORMAT_FONT_SIZE_SMALL
        printer.printText(format, BuildConfig.VERSION_NAME + "\n")
        printer.printText(format, "Powered by Cashbridge MFB\n")

        printer.printText(null, "\n\n\n\n\n")

        printer.startPrint(object : OnPrintTaskListener() {
            override fun onPrintResult(i: Int) {
                if (i == PrinterConstants.TASK_STATUS_SUCCESS) {
                    MainActivity.sendAction("PRINTED", "Print Manager report printed successfully")
                    printer.cancel()
                } else {
                    MainActivity.sendAction("CANCELLED", "Print Manager report failed")
                }
            }
        })
    }

}