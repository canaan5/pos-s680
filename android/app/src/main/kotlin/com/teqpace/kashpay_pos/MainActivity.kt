package com.teqpace.kashpay_pos

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.media.AudioManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.media.ToneGenerator
import android.speech.tts.TextToSpeech
import java.util.Locale
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.teqpace.kashpay_pos.emv.EmvCallbackListener
import com.teqpace.kashpay_pos.emv.EmvConfig
import com.teqpace.kashpay_pos.emv.EmvProcessHandler
import com.teqpace.kashpay_pos.emv.EmvUtils
import com.teqpace.kashpay_pos.emv.SearchCardConfig
import com.teqpace.kashpay_pos.helper.CardType
import com.teqpace.kashpay_pos.helper.ISOUtil
import com.teqpace.kashpay_pos.helper.StanHelper
import com.teqpace.kashpay_pos.utils.LedControl
import com.teqpace.kashpay_pos.utils.TLVUtils
import com.teqpace.kashpay_pos.utils.TimeUtils
import com.teqpace.kashpay_pos.utils.ToastUtils
import com.teqpace.kashpay_pos.utils.VoiceHelper
import com.trendit.basesdk.POSDeviceManager
import com.trendit.basesdk.card.CardConstants
import com.trendit.basesdk.device.emv.EMVTransData
import com.trendit.basesdk.device.emv.EmvConstants
import com.trendit.basesdk.device.emv.KernelID
import com.trendit.basesdk.device.emv.PINResult
import com.trendit.basesdk.device.emv.TransFlow
import com.trendit.basesdk.device.emv.TransType
import com.trendit.basesdk.device.icc.ICCCardSearchResult
import com.trendit.basesdk.device.icc.OnICCCardHandlerListener
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.JSONMessageCodec
import io.flutter.plugin.common.MessageCodec
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import org.json.JSONObject
import java.nio.ByteBuffer
import java.text.SimpleDateFormat
import java.util.Date
import kotlin.concurrent.thread


class MainActivity: FlutterFragmentActivity(), MessageCodec<JSONObject> {
    private val MESSAGE_CHANNEL = "com.teqpace.kashpay_pos/method-channel"
    private val EVENT_CHANNEL = "com.teqpace.kashpay_pos/event-channel"
    private val comKey = "8CAE5BF757E50240E3E5576449899DBC"

    lateinit var eventChannel: BasicMessageChannel<JSONObject>

    private val pos = POSDeviceManager.getInstance()
    private val smartCardDevice = pos.iccCardDevice
    private val emvDevice = pos.emvDevice

    private var transData = EMVTransData()
    private lateinit var emvCallbackListener: EmvCallbackListener

    var PAN: String = ""
    var EXP: String = ""
    var PINBlock: String = ""
    var Track2: String = ""
    // Transaction amount in minor units (kobo). Never use a Float for money:
    // float32 cannot represent every kobo above ~16.7M and json.simple serializes
    // a Float as "x.0", which int.tryParse on the Dart side parses to null → 0.
    var amountMinor: Long = 0L
    var accountType = "00"
    var stan = 1
    var ICCData: String = ""
    var PanSeqNo: String = ""
    var cardholderName: String = ""
    var AID: String = ""
    var TVR: String = ""
    var TSI: String = ""

    // PIN retry tracking
    private var pinRetryCount = 0
    private var maxPinRetries = 3

    // Transaction synchronization
    private var isEmvProcessing = false
    private val emvLock = Object()

    // EMV timeout watchdog. The thread reference lets us interrupt a stale
    // watchdog, and the generation counter lets a watchdog that is already
    // mid-sleep recognise that it no longer owns the active transaction.
    private var emvTimeoutThread: Thread? = null
    private var emvTimeoutGeneration = 0L

    lateinit var TID: String
    lateinit var MID: String
    lateinit var TMK: String
    lateinit var TMK_KCV: String
    lateinit var TSK: String
    lateinit var TSK_KCV: String
    lateinit var TPK: String
    lateinit var TPK_KCV: String
    lateinit var countryCode: String
    lateinit var merchantAddress: String
    lateinit var mcc: String
    lateinit var currencyCode: String


    lateinit var activity: MainActivity

    private var ret = -1000
    public var offlineCard = false

    // Text-to-speech engine for spoken cash-in alerts ("Payment of 200 naira
    // received from <sender>"). Best-effort: ttsReady stays false on devices
    // with no TTS engine, and the speak handler then reports TTS_UNAVAILABLE so
    // the Dart side falls back to the 2-second beep.
    private var tts: TextToSpeech? = null
    private var ttsReady = false


    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        instance = this
        activity = this@MainActivity

        initTextToSpeech()

        GeneratedPluginRegistrant.registerWith(flutterEngine)

        eventChannel = BasicMessageChannel(flutterEngine.dartExecutor, EVENT_CHANNEL, this)

        // message channel
        MethodChannel(flutterEngine.dartExecutor, activity.MESSAGE_CHANNEL).setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            when (call.method) {
                "prep-device" -> {
                    try {
                        this.initSdk()

                        // Verify SDK initialization
                        if (validateSdkInitialization()) {
                            result.success("SDK initialized successfully")
                        } else {
                            result.error("SDK_INIT_ERROR", "SDK initialization validation failed", null)
                        }
                    } catch (e: Exception) {
                        println("Error initializing SDK: ${e.message}")
                        result.error("SDK_INIT_ERROR", "Failed to initialize SDK: ${e.message}", null)
                    }
                }
                "get-serial" -> {
                    println("POS SERIAL:::::: Method called")
                    val serial = pos.hsmDevice.csn
                    println("POS SERIAL: $serial")

                    result.success(serial)
                }
                "validate-sdk" -> {
                    try {
                        val sdkValid = validateSdkInitialization()
                        val terminalValid = validateTerminalConfiguration()

                        val validationResult = mapOf(
                            "sdkInitialized" to sdkValid,
                            "terminalConfigured" to terminalValid,
                            "overallValid" to (sdkValid && terminalValid)
                        )

                        result.success(validationResult)
                    } catch (e: Exception) {
                        println("Error validating SDK: ${e.message}")
                        result.error("VALIDATION_ERROR", "Failed to validate SDK: ${e.message}", null)
                    }
                }
                "get-device-status" -> {
                    try {
                        val deviceStatus = getDeviceStatus()
                        result.success(deviceStatus)
                    } catch (e: Exception) {
                        println("Error getting device status: ${e.message}")
                        result.error("DEVICE_STATUS_ERROR", "Failed to get device status: ${e.message}", null)
                    }
                }
                "request-card" -> {
                    try {
                        // Validate SDK state before requesting card
                        if (!validateSdkInitialization()) {
                            result.error("SDK_NOT_READY", "SDK not properly initialized", null)
                            return@setMethodCallHandler
                        }

                        // Validate terminal configuration
                        if (!validateTerminalConfiguration()) {
                            result.error("TERMINAL_CONFIG_ERROR", "Terminal configuration invalid", null)
                            return@setMethodCallHandler
                        }

                        LedControl.readCard()
                        requestCard(SearchCardConfig.CARD_IC)
                        result.success("Requesting card...")
                    } catch (e: Exception) {
                        println("Error requesting card: ${e.message}")
                        e.printStackTrace()
                        result.error("CARD_REQUEST_ERROR", "Failed to request card: ${e.message}", null)
                    }
                }
                "cashout" -> {
                    synchronized(emvLock) {
                        if (isEmvProcessing) {
                            // Reply once and bail out of the whole handler — a bare
                            // return@synchronized only exits the lock block and would
                            // fall through to result.success() (double reply) AND start
                            // a second concurrent cashout.
                            result.error("EMV_BUSY", "EMV processing already in progress", null)
                            return@setMethodCallHandler
                        }
                        isEmvProcessing = true
                    }

                    // Start timeout mechanism
                    startEmvTimeout()

                    try {
                        stan = StanHelper.getStan(activity)

                        amountMinor = parseAmountMinor(if (call.hasArgument("amount")) call.argument<String>("amount") else null)
                        accountType = if (call.hasArgument("accountType")) call.argument<String>("accountType").toString() else "00"

                        if (amountMinor <= 0L) {
                            synchronized(emvLock) { isEmvProcessing = false }
                            result.error("404", "Missing required details", null)
                            return@setMethodCallHandler
                        }

                        result.success("Processing...")
                        // EMV processing (key load + emvDevice.process + blocking PIN
                        // entry) must not run on the platform/main thread or it ANRs.
                        thread { cashout() }
                    } catch (e: Exception) {
                        synchronized(emvLock) { isEmvProcessing = false }
                        println("Error in cashout: ${e.message}")
                        result.error("CASHOUT_ERROR", "Failed to process cashout: ${e.message}", null)
                    }
                }
                "print-cashout" -> {
                    val transaction = call.arguments<HashMap<String, Any>>()
//                    println("print-transaction: $transaction")

                    if (!transaction.isNullOrEmpty()) {

                        PrintManager().printCashout(applicationContext, transaction)

                        result.success("Printed successfully.")
                    } else {
                        result.success("Error with transaction printing.")
                    }
                }
                "print-transaction" -> {
                    val transaction = call.arguments<HashMap<String, Any>>()
                    println("print-transaction: $transaction")

                    if (!transaction.isNullOrEmpty()) {

                        PrintManager().printTransaction(applicationContext, transaction)

                        result.success("Printed successfully.")
                    } else {
                        result.success("Error with transaction printing.")
                    }
                }
                "print-manager-report" -> {
                    val reportData = call.arguments<HashMap<String, Any>>()
                    println("print-manager-report: $reportData")

                    if (!reportData.isNullOrEmpty()) {

                        PrintManager().printManagerReport(applicationContext, reportData)

                        result.success("Print Manager report printed successfully.")
                    } else {
                        result.error("PRINT_ERROR", "Error with Print Manager report data.", null)
                    }
                }
                "play-sound" -> {
                    val toneGen = ToneGenerator(AudioManager.STREAM_ALARM, 100)
                    toneGen.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 2000)
                    pos.beeperDevice.beeps(1, 100, 100, 0)

                    println("Beep sound played")
                    result.success("Beep sound played")
                }
                "speak" -> {
                    // Spoken cash-in alert, e.g. "Payment of 200 naira received
                    // from Canaan". Reports TTS_UNAVAILABLE when there's no TTS
                    // engine so the Dart side falls back to the 2-second beep.
                    val text = if (call.hasArgument("text")) call.argument<String>("text") ?: "" else ""
                    if (text.isBlank()) {
                        result.error("NO_TEXT", "No text to speak", null)
                        return@setMethodCallHandler
                    }
                    val engine = tts
                    if (engine == null || !ttsReady) {
                        result.error("TTS_UNAVAILABLE", "Text-to-speech not available", null)
                        return@setMethodCallHandler
                    }
                    // Lead with the same ~2-second alert tone as 'play-sound' so
                    // the beep is unmistakable, then speak once it has finished
                    // so the tone and the voice don't talk over each other. Both
                    // play on the alarm stream to stay audible over a noisy
                    // counter even when media volume is low.
                    val toneGen = ToneGenerator(AudioManager.STREAM_ALARM, 100)
                    toneGen.startTone(ToneGenerator.TONE_CDMA_ALERT_CALL_GUARD, 2000)
                    try { pos.beeperDevice.beeps(1, 200, 100, 0) } catch (e: Exception) {}
                    val params = Bundle().apply {
                        putInt(TextToSpeech.Engine.KEY_PARAM_STREAM, AudioManager.STREAM_ALARM)
                    }
                    Handler(Looper.getMainLooper()).postDelayed({
                        engine.speak(text, TextToSpeech.QUEUE_FLUSH, params, "cb-inflow")
                        toneGen.release()
                    }, 2000)
                    result.success("speaking")
                }
                "get-location" -> {
                    // On-demand "locate this terminal" pull from the business app
                    // (backend → control_{serial} request_location). Reply with a
                    // fresh single fix, or null when none can be obtained.
                    getFreshLocation(result)
                }
                "end-transaction" -> {
                    try {
                        val field39 = if (call.hasArgument("field39")) call.argument<String>("field39").toString() else "92"
                        val field55 = if (call.hasArgument("field55")) call.argument<String>("field55").toString() else ""

                        endTransaction(field39, field55)
                        result.success("Transaction ended")
                    } catch (e: Exception) {
                        println("Error ending transaction: ${e.message}")
                        result.error("END_TRANSACTION_ERROR", "Failed to end transaction: ${e.message}", null)
                    } finally {
                        // Always reset EMV processing flag when transaction ends
                        synchronized(emvLock) { isEmvProcessing = false }
                    }
                }
                "cancel-transaction" -> {
                    try {
                        // Cancel any ongoing EMV operations
                        smartCardDevice?.cancel()
                        synchronized(emvLock) { isEmvProcessing = false }

                        // Reset all transaction data when cancelling
                        resetAllTransactionData()

                        result.success("Transaction cancelled and data reset")
                    } catch (e: Exception) {
                        println("Error cancelling transaction: ${e.message}")
                        result.error("CANCEL_ERROR", "Failed to cancel transaction: ${e.message}", null)
                    }
                }
                "reset-emv" -> {
                    try {
                        resetEmvState()
                        result.success("EMV state reset successfully")
                    } catch (e: Exception) {
                        println("Error resetting EMV state: ${e.message}")
                        e.printStackTrace()
                        result.error("RESET_ERROR", "Failed to reset EMV state: ${e.message}", null)
                    }
                }
                "force-reset-emv" -> {
                    try {
                        forceResetEmv()
                        result.success("EMV force reset completed")
                    } catch (e: Exception) {
                        println("Error force resetting EMV: ${e.message}")
                        e.printStackTrace()
                        result.error("FORCE_RESET_ERROR", "Failed to force reset EMV: ${e.message}", null)
                    }
                }
                "reset-transaction-data" -> {
                    try {
                        resetAllTransactionData()
                        result.success("Transaction data reset successfully")
                    } catch (e: Exception) {
                        println("Error resetting transaction data: ${e.message}")
                        e.printStackTrace()
                        result.error("RESET_DATA_ERROR", "Failed to reset transaction data: ${e.message}", null)
                    }
                }
                else -> {
                    // Always reply, otherwise the Dart invokeMethod future never completes.
                    result.notImplemented()
                }
            }
        }


        val hasPermission = ContextCompat.checkSelfPermission(application, Manifest.permission.WRITE_EXTERNAL_STORAGE)
        if (hasPermission != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE, Manifest.permission.READ_EXTERNAL_STORAGE), 1000)
        } else {
//            Toast.makeText(applicationContext, "Storage permission is granted", Toast.LENGTH_SHORT).show()
//            tempInit()
        }
    }


    // Lazily stands up an Android TextToSpeech engine for spoken cash-in alerts.
    // Best-effort: on a device without a TTS engine, init fails, ttsReady stays
    // false, and the "speak" handler reports TTS_UNAVAILABLE (Dart then beeps).
    private fun initTextToSpeech() {
        if (tts != null) return
        tts = TextToSpeech(applicationContext) { status ->
            ttsReady = status == TextToSpeech.SUCCESS
            if (ttsReady) {
                tts?.language = Locale.US
            } else {
                println("TextToSpeech init failed: $status")
            }
        }
    }

    override fun onDestroy() {
        tts?.let {
            it.stop()
            it.shutdown()
        }
        tts = null
        super.onDestroy()
    }

    companion object {
        lateinit var instance: MainActivity

        var Amount = ""

        @JvmStatic fun sendAction(action: String, content: String) {
            instance.activity.runOnUiThread {
                val json = JSONObject()
                json.put("type", "ACTION")
                json.put("action", action)
                json.put("content", content)
                json.put("success", true)

                instance.eventChannel.send(json)
            }
        }

        @JvmStatic fun sendActionError(action: String, content: String) {
            instance.activity.runOnUiThread {
                val json = JSONObject()
                json.put("type", "ACTION")
                json.put("action", action)
                json.put("content", content)
                json.put("success", false)

                instance.eventChannel.send(json)
            }
        }

        @JvmStatic fun sendMessage(message: String) {
            instance.activity.runOnUiThread {
                val json = JSONObject()
                json.put("type", "MESSAGE")
                json.put("message", message)
                json.put("success", true)

                instance.eventChannel.send(json)
            }
        }

        @JvmStatic fun sendErrorMessage(message: String) {
            instance.activity.runOnUiThread {
                val json = JSONObject()
                json.put("type", "MESSAGE")
                json.put("message", message)
                json.put("success", false)

                instance.eventChannel.send(json)
            }
        }


        @JvmStatic fun sendJson(message: JSONObject) {
            instance.activity.runOnUiThread {
                instance.eventChannel.send(message)
            }
        }

        @JvmStatic inline fun runTask(block: () -> Unit) {
            block()
        }
    }


    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        if (requestCode == 1000) {
            if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
//                Toast.makeText(applicationContext, "Storage permission is granted", Toast.LENGTH_SHORT).show()

            } else {
                println("storage permission not granted")
//                Toast.makeText(applicationContext, "Storage permission is nor granted", Toast.LENGTH_SHORT).show()
            }
        }
    }


    private fun initSdk() {
        try {
            // set terminal parameters
            setTerminalProperties()

            // Load keys
            EmvUtils.loadKey(comKey)

            // Load EMV configuration
            EmvUtils.loadAID()
            EmvUtils.loadCAPK()
            EmvUtils.loadTerminalConfig()

            println("SDK initialization completed successfully")
        } catch (e: Exception) {
            println("Error during SDK initialization: ${e.message}")
            e.printStackTrace()
            throw e
        }
    }


    private fun setTerminalProperties() {
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        TID = prefs.getString("flutter.tid", null).toString()
        MID = prefs.getString("flutter.mid", null).toString()
        TMK = prefs.getString("flutter.tmk", null).toString()
        TMK_KCV = prefs.getString("flutter.tmk_kcv", null).toString()
        TSK = prefs.getString("flutter.tsk", null).toString()
        TSK_KCV = prefs.getString("flutter.tsk_kcv", null).toString()
        TPK = prefs.getString("flutter.tpk", null).toString()
        TPK_KCV = prefs.getString("flutter.tpk_kcv", null).toString()
        countryCode = prefs.getString("flutter.country_code", null).toString().padStart(4, '0')
        merchantAddress = prefs.getString("flutter.merchant_address", null).toString()
        mcc = prefs.getString("flutter.mcc", null).toString()
        currencyCode = prefs.getString("flutter.currency_code", null).toString().padStart(4, '0')
    }


    // Parse a major-unit (naira) decimal string into exact minor units (kobo).
    // BigDecimal avoids the float rounding that previously corrupted large amounts.
    private fun parseAmountMinor(raw: String?): Long {
        if (raw.isNullOrBlank()) return 0L
        return try {
            java.math.BigDecimal(raw.trim())
                .movePointRight(2)
                .setScale(0, java.math.RoundingMode.HALF_UP)
                .toLong()
        } catch (e: Exception) {
            println("Invalid amount '$raw': ${e.message}")
            0L
        }
    }


    private val smartCardHandlerListener: OnICCCardHandlerListener =
        object : OnICCCardHandlerListener() {
            override fun handleCardReaderResult(resultCode: Int, result: ICCCardSearchResult) {
                when (resultCode) {
                    CardConstants.RESULT_SUCCESS -> {
                        // Check if EMV is already processing to prevent duplicate processing
                        synchronized(emvLock) {
                            if (isEmvProcessing) {
                                println("EMV already processing, ignoring card detection")
                                return
                            }
                        }

                        VoiceHelper().play()
                        sendAction("CARD_DETECTED", getString(R.string.please_donot_move_or_pull_out_bank_card))
                    }

                    CardConstants.RESULT_ERROR_MULTI_CARD -> {
                        println("BaseSDKOperationResult.ERROR_MULTI_CARD")
                        synchronized(emvLock) { isEmvProcessing = false }
                        sendActionError("MULTI_CARD", "Multiple cards detected")
                    }
                    CardConstants.RESULT_ERR_READFAIL -> {
                        println("BaseSDKOperationResult.ERR_READFAIL")
                        synchronized(emvLock) { isEmvProcessing = false }
                        sendActionError("READ_fail", "Failed to read card")
                    }
                    CardConstants.RESULT_ERR_GENERAL_ERROR -> {
                        println("BaseSDKOperationResult.ERR_GENERAL_ERROR")
                        synchronized(emvLock) { isEmvProcessing = false }
                        sendActionError("GENERAL_ERROR", "General card error")
                    }
                    CardConstants.RESULT_ERR_TIMEOUT -> {
                        println("BaseSDKOperationResult.ERR_TIMEOUT")
                        synchronized(emvLock) { isEmvProcessing = false }
                        sendActionError("TIMEOUT", "Card read timeout")
                    }

                    CardConstants.RESULT_ERR_CANCEL -> {
                        println("BaseSDKOperationResult.CANCEL")
                        synchronized(emvLock) { isEmvProcessing = false }
                        sendActionError("CANCELLED", "Card operation cancelled")
                    }
                    -200 -> {
                        println("Error code -200: SDK initialization or configuration error")
                        synchronized(emvLock) { isEmvProcessing = false }
                        sendActionError("SDK_ERROR", "SDK initialization error (-200). Please restart the application and try again.")
                    }
                    else -> {
                        synchronized(emvLock) { isEmvProcessing = false }
                        val errorMessage = when {
                            resultCode < 0 -> "SDK Error: $resultCode - Check SDK initialization and configuration"
                            else -> "Unknown card error: $resultCode"
                        }
                        sendActionError("UNKNOWN_ERROR", errorMessage)
                    }
                }
            }
        }


    private fun requestCard(vararg cards: Int) {

        if (cards.isEmpty()) {
            throw RuntimeException(getString(R.string.please_configure_read_card))
        }
        for (card in cards) {
            when (card) {
                SearchCardConfig.CARD_IC -> {
                    smartCardDevice.listenForCard(
                        smartCardHandlerListener,
                        EmvConfig.SEARCH_IC_TIME_OUT
                    )
                }
                else -> {}
            }
        }
    }


    private fun cashout() {

        println("CASHOUT(minor): $amountMinor")

        initSdk()

        val loadingInfo = "Processing..."
        sendAction("INFO", loadingInfo)

        // Reset PIN retry count for new transaction
        pinRetryCount = 0

        try {
            // Validate SDK state before processing
            if (!validateSdkInitialization()) {
                synchronized(emvLock) { isEmvProcessing = false }
                sendActionError("SDK_ERROR", "SDK not properly initialized")
                return
            }

            if (!validateTerminalConfiguration()) {
                synchronized(emvLock) { isEmvProcessing = false }
                sendActionError("CONFIG_ERROR", "Terminal configuration invalid")
                return
            }

            // Load EMV configuration (these should already be loaded in initSdk, but ensure they're loaded)
            EmvUtils.loadAID()
            EmvUtils.loadCAPK()
            EmvUtils.loadTerminalConfig()

            transData.amount = amountMinor
            transData.otherAmount = 0

            transData.kernelID = KernelID.ICC_KERNEL_ID_0_EMV
            transData.transType = TransType.TRANS_TYPE_PURCHASE
            transData.flow = TransFlow.SDK_ICC_ALL_FLOW
            transData.transDate = TimeUtils.getCurDate("yyMMdd")
            transData.transTime = TimeUtils.getCurDate("HHmmss")
            // Terminal-local transaction sequence counter (was hardcoded "000001",
            // so every EMV record collided). Advance it so each transaction is unique.
            transData.traceNo = String.format(java.util.Locale.US, "%06d", stan)
            StanHelper.incrementedStan(activity, stan)
            transData.fixAID = null
            transData.channelType = EMVTransData.Channel_Type_IC

            emvCallbackListener =
                EmvCallbackListener(this, transData
                ) { pinResult, code ->
                    println("onTransResult: $code")
                    println("onTransResult: $pinResult")

                    try {
                        if (code == EmvConstants.EMV_Result_OnlineWait) {

                            // An online cash-out requires an enciphered online PIN. If the
                            // kernel didn't capture one, cancel cleanly — do NOT forward an
                            // empty PIN block. The previous code sent CANCELLED *and* then
                            // fell through to completeCashout()/MESSAGE_READY for the same
                            // transaction, racing the Flutter handler.
                            val pinBlock = pinResult?.pinBlock
                            if (pinBlock == null) {
                                LedControl.close()
                                synchronized(emvLock) { isEmvProcessing = false }
                                resetAllTransactionData()
                                sendAction("CANCELLED", "PIN is required for this transaction.")
                            } else {
                                PINBlock = ISOUtil.byte2hex(pinBlock)
                                LedControl.processing()
                                completeCashout()
                            }

                        } else if (code == EmvConstants.EMV_Result_TransOfflineApprove) {
                            // Offline transaction approved - this should not happen for cashout
                            // Cashout requires online authorization
                            LedControl.close()
                            synchronized(emvLock) { isEmvProcessing = false }
                            resetAllTransactionData()
                            sendAction("CANCELLED", "Offline transactions not supported for cashout")
                        } else if (code == EmvConstants.EMV_Result_TransOfflineDeclineErr) {
                            // Handle offline PIN decline with retry logic
                            println("Offline transaction declined - attempting PIN retry")
                            handlePinRetryLogic()
                        } else if ((code == EmvConstants.EMV_Result_SeePhoneErr || code == EmvConstants.EMV_Result_IccCommandErr)) {
                            val outcomeParam = emvDevice.entryPointGetOutcome()
                            if (outcomeParam != null && outcomeParam.start.toInt() == 0x01) {
                                ToastUtils.showToast(getString(if (code == EmvConstants.EMV_Result_SeePhoneErr) R.string.emv_see_phone_retry else R.string.emv_icc_cmd_err_retry))

                                smartCardDevice?.cancel()
                                synchronized(emvLock) { isEmvProcessing = false }
                                resetAllTransactionData()
                                sendAction("CANCELLED", "Transaction Cancelled: EMV error")
                            } else {
                                LedControl.close()
                                synchronized(emvLock) { isEmvProcessing = false }
                                resetAllTransactionData()
                                sendAction(
                                    "CANCELLED", EmvUtils.getErrorMsgByErrorCode(
                                        applicationContext,
                                        code
                                    )
                                )
                            }
                        } else {
                            synchronized(emvLock) { isEmvProcessing = false }
                            resetAllTransactionData()
                            sendAction("CANCELLED", EmvUtils.getErrorMsgByErrorCode(
                                applicationContext,
                                code
                            ))
                        }
                    } catch (e: Exception) {
                        println("Error in EMV callback: ${e.message}")
                        e.printStackTrace()
                        synchronized(emvLock) { isEmvProcessing = false }
                        resetAllTransactionData()
                        sendActionError("EMV_ERROR", "EMV processing error: ${e.message}")
                    }
                }

            // Release the card channel that smartCardDevice.listenForCard
            // claimed at app startup. Without this the EMV kernel detects the
            // card via process() but the first APDU fails with
            // EMV_Result_IccCommandErr (-205) because the ICC channel is
            // still owned by the listener-side device handle.
            try {
                smartCardDevice?.cancel()
                smartCardDevice?.cpuCardHandler?.disconnect()
            } catch (e: Exception) {
                println("Pre-process smartCard release error (ignored): ${e.message}")
            }

            // Use the variant with searchCardTimeout so the EMV kernel does
            // its own fresh card search/power-up sequence.
            emvDevice.process(transData, EmvConfig.SEARCH_IC_TIME_OUT, emvCallbackListener)

        }
        catch (e: Exception) {
            println("Error in cashout: ${e.message}")
            e.printStackTrace()
            synchronized(emvLock) { isEmvProcessing = false }
            resetAllTransactionData()
            sendActionError("CASHOUT_ERROR", "Cashout processing error: ${e.message}")
        }
    }


    private fun completeCashout()
    {

        ICCData = EmvUtils.getField55().uppercase()

        // Extract PAN from EMV data
        val iccCardInfo = emvDevice.iccCardInfo
        if (iccCardInfo != null) {
            PAN = iccCardInfo.cardNO ?: ""
        } else {
            // Fallback: try to extract PAN from Track2 data
            val rawTrack2 = EmvUtils.getTagString("57")
            Track2 = EmvUtils.extractTrack2Value(rawTrack2)
            if (Track2.isNotEmpty()) {
                val panEndIndex = Track2.indexOf('D')
                if (panEndIndex > 0) {
                    PAN = Track2.substring(0, panEndIndex)
                }
            }
        }

        // Track2 Data - Extract clean Track2 value from TLV if needed
        if (Track2.isEmpty()) {
            val rawTrack2 = EmvUtils.getTagString("57")
            Track2 = EmvUtils.extractTrack2Value(rawTrack2)
        }

        // Expiry: prefer the kernel's parsed value. In the contact fallback
        // (iccCardInfo == null) derive YYMM from the Track 2 field after the 'D'
        // separator — the previous code dereferenced iccCardInfo.expiredDate
        // unconditionally and NPE'd whenever the fallback path was taken.
        EXP = iccCardInfo?.expiredDate ?: run {
            val sep = Track2.indexOf('D')
            if (sep >= 0 && Track2.length >= sep + 5) Track2.substring(sep + 1, sep + 5) else ""
        }
        PanSeqNo = TLVUtils.parseTLV(EmvUtils.getTagString("5F34"))?.getValue() ?: ""
        TSI = TLVUtils.parseTLV(EmvUtils.getTagString("9B"))?.getValue() ?: ""
        TVR = TLVUtils.parseTLV(EmvUtils.getTagString("95"))?.getValue() ?: ""
        AID = TLVUtils.parseTLV(EmvUtils.getTagString("9F06"))?.getValue() ?: ""
        // ATC (EMV tag 9F36) — the Application Transaction Counter. It increments on EVERY
        // transaction and is fixed once the kernel generated the cryptogram, so it is the
        // per-dip-unique, retry-stable value the cashout idempotency key needs (cashout.dart
        // prefers it). Without it that key fell through to cardSequenceNumber (constant per
        // card), collapsing every same-amount dip on a card to ONE key — which the backend
        // deduped as a replay, so the 0200 never reached the switch.
        val atc = TLVUtils.parseTLV(EmvUtils.getTagString("9F36"))?.getValue() ?: ""
        cardholderName = EmvUtils.getCardholderName()

        // NOTE: never log PAN / Track2 / PIN block — cardholder data must not reach
        // logcat. (Removed the debug dump and the in-production Track2DataTest call.)

        val loadingInfo = "CashOut of ₦" + amountMinor / 100.0 + " from debit card " + ISOUtil.maskPan(PAN)

        sendAction("INFO", loadingInfo)


        // Push transaction

        val payload = org.json.simple.JSONObject()
        payload["serial"] = pos.hsmDevice.csn
        payload["device"] = "TRENDIT_S680"
        payload["service"] = "PURCHASE"
        payload["cardType"] = CardType.detect(PAN).toString()
        payload["channel"] = "POS"
        payload["version"] = BuildConfig.VERSION_NAME
        payload["pan"] = PAN
        payload["maskedPan"] = ISOUtil.maskPan(PAN)
        payload["accountType"] = "00$accountType$accountType"
        payload["amount"] = amountMinor
        payload["expireDate"] = EXP
        payload["cardSequenceNumber"] = PanSeqNo
        payload["atc"] = atc
        val serviceCode = EmvUtils.extractServiceCode(Track2, PAN, EXP)
        payload["serviceCode"] = serviceCode

        // Additional validation logging
        println("Service Code extracted: $serviceCode")
        if (serviceCode.isEmpty()) {
            println("WARNING: Service code extraction failed!")
        }
        payload["cardHolderName"] = cardholderName
        payload["pinBlock"] = PINBlock
        payload["track2"] = Track2
        payload["iccData"] = ICCData
        payload["aid"] = AID.uppercase()
        payload["tvr"] = TVR.uppercase()
        payload["tsi"] = TSI.uppercase()
        payload["tid"] = TID.uppercase()
        payload["mid"] = MID.uppercase()

        // Best-effort terminal geolocation for the cashout audit trail.
        attachLocation(payload)

        sendAction("MESSAGE_READY", payload.toJSONString())
    }

    // attachLocation adds latitude/longitude/locationAccuracy to the cashout payload
    // from the device's last-known fix. It is deliberately best-effort: it reads a cached
    // fix (no live request) so it never blocks the transaction thread, and silently does
    // nothing when location permission is denied or no fix is available — a cashout must
    // never fail for want of GPS. The permissions are declared in AndroidManifest.xml.
    private fun attachLocation(payload: org.json.simple.JSONObject) {
        try {
            val fine = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
            val coarse = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
            if (!fine && !coarse) return
            val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return
            var best: Location? = null
            for (provider in listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)) {
                val loc = try { lm.getLastKnownLocation(provider) } catch (se: SecurityException) { null } ?: continue
                if (best == null || loc.accuracy < best.accuracy) best = loc
            }
            best?.let {
                payload["latitude"] = it.latitude
                payload["longitude"] = it.longitude
                if (it.hasAccuracy()) payload["locationAccuracy"] = it.accuracy.toDouble()
            }
        } catch (e: Exception) {
            println("attachLocation failed: ${e.message}")
        }
    }

    // getFreshLocation answers the business app's on-demand "locate this terminal"
    // pull (control_{serial} request_location → Dart get-location). Unlike
    // attachLocation (which reads a cached fix on the transaction thread), this
    // requests ONE active update so the fix reflects where the device is now, with
    // a timeout that falls back to the best last-known fix. Best-effort: replies
    // with null when permission is denied or no fix can be obtained, so the caller
    // stops waiting rather than hanging. Replies to Flutter exactly once.
    private fun getFreshLocation(result: MethodChannel.Result) {
        val fine = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val lm = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if ((!fine && !coarse) || lm == null) {
            result.success(null)
            return
        }

        val replied = java.util.concurrent.atomic.AtomicBoolean(false)

        fun lastKnownFix(): Map<String, Any>? {
            var best: Location? = null
            for (provider in listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)) {
                val loc = try { lm.getLastKnownLocation(provider) } catch (se: SecurityException) { null } ?: continue
                val b = best
                if (b == null || loc.accuracy < b.accuracy) best = loc
            }
            return best?.let { locationToMap(it) }
        }

        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (replied.compareAndSet(false, true)) {
                    try { lm.removeUpdates(this) } catch (_: Exception) {}
                    result.success(locationToMap(location))
                }
            }
            override fun onProviderEnabled(provider: String) {}
            override fun onProviderDisabled(provider: String) {}
            @Deprecated("legacy callback") override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }

        val provider = when {
            lm.isProviderEnabled(LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
            lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER) -> LocationManager.NETWORK_PROVIDER
            else -> null
        }
        if (provider == null) {
            // No live provider enabled — return the best cached fix immediately.
            if (replied.compareAndSet(false, true)) result.success(lastKnownFix())
            return
        }

        try {
            lm.requestSingleUpdate(provider, listener, Looper.getMainLooper())
        } catch (e: Exception) {
            if (replied.compareAndSet(false, true)) result.success(lastKnownFix())
            return
        }

        // After 12s, stop waiting for an active fix and fall back to last-known.
        Handler(Looper.getMainLooper()).postDelayed({
            if (replied.compareAndSet(false, true)) {
                try { lm.removeUpdates(listener) } catch (_: Exception) {}
                result.success(lastKnownFix())
            }
        }, 12000)
    }

    // locationToMap shapes a fix as the {latitude, longitude, locationAccuracy}
    // map the Dart side forwards to POST /v1/business/pos/location.
    private fun locationToMap(loc: Location): Map<String, Any> {
        val m = HashMap<String, Any>()
        m["latitude"] = loc.latitude
        m["longitude"] = loc.longitude
        if (loc.hasAccuracy()) m["locationAccuracy"] = loc.accuracy.toDouble()
        return m
    }

    private fun endTransaction(field39: String, field55: String) {

        val emvHandler: EmvProcessHandler = EmvProcessHandler(
            transData,
            emvCallbackListener,
            ISOUtil.hex2byte(field39),
            field55
        )
        var secondProcessResult = EmvConstants.EMV_Result_TransOnlineApprove
        if (emvHandler.requiresEmvSecondGac()) {
            secondProcessResult = emvHandler.emvSecondGacProcess()
        }
        if (emvHandler.requiresSecondTap()) {
            emvHandler.emvSecondTapProcess(applicationContext)
        }

        val result = emvDevice.tradeResult
        if (result.kernelID == KernelID.ICC_KERNEL_ID_9_PURE && secondProcessResult == EmvConstants.EMV_Result_TransOnlineApprove) {
            val tapFlowResult =
                emvDevice.purePayGetSecondTapFlowTransResult()
            if (tapFlowResult != -1) {
                secondProcessResult = tapFlowResult
            }
        }

        if (secondProcessResult == EmvConstants.EMV_Result_NeedReversal) {
            secondProcessResult = EmvConstants.EMV_Result_TransOnlineApprove
        }
        if (secondProcessResult == EmvConstants.EMV_Result_TransOnlineApprove || secondProcessResult == EmvConstants.EMV_Result_TransOK_ARPCErr) {
            LedControl.close()
        } else {
            LedControl.close()
        }

        // Reset all transaction data after transaction completion
        try {
            resetAllTransactionData()
            println("Transaction data automatically reset after endTransaction")
        } catch (e: Exception) {
            println("Error during automatic transaction data reset: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun handlePinRetryLogic() {
        pinRetryCount++

        if (pinRetryCount < maxPinRetries) {
            // Still have retries left, show retry message and restart EMV process
            val remainingAttempts = maxPinRetries - pinRetryCount
            val message = if (remainingAttempts == 1) {
                "Incorrect PIN. Last attempt remaining - card will be blocked if PIN is wrong again."
            } else {
                "Incorrect PIN. $remainingAttempts attempts remaining. Please try again."
            }

            sendMessage(message)

            // Restart the EMV process for PIN retry
            thread {
                try {
                    // Small delay to allow user to see the message
                    Thread.sleep(2000)

                    // Re-initiate EMV process with same transaction data
                    emvDevice.process(transData, emvCallbackListener)
                } catch (e: Exception) {
                    println("Error during PIN retry: ${e.message}")
                    e.printStackTrace()
                    synchronized(emvLock) { isEmvProcessing = false }
                    resetAllTransactionData()
                    sendActionError("CANCELLED", "Error during PIN retry: ${e.message}")
                }
            }
        } else {
            // Maximum retries exceeded, card is blocked
            LedControl.close()
            synchronized(emvLock) { isEmvProcessing = false }
            resetAllTransactionData()
            sendActionError("CARD_BLOCKED", "Maximum PIN attempts exceeded. Card is blocked for offline transactions.")
        }
    }

    /**
     * Reset EMV processing state and cancel any ongoing operations
     */
    private fun resetEmvState() {
        println("Resetting EMV state...")

        try {
            // Cancel any ongoing card operations
            smartCardDevice?.cancel()

            // Use EmvUtils to reset EMV device
            EmvUtils.resetEmvDevice()

            // Reset processing flag
            synchronized(emvLock) {
                isEmvProcessing = false
                println("EMV processing flag reset to false")
            }

            // Reset all transaction data
            resetAllTransactionData()

            println("EMV state and transaction data reset completed successfully")

        } catch (e: Exception) {
            println("Error during EMV state reset: ${e.message}")
            e.printStackTrace()
            // Ensure flag is reset even if other operations fail
            synchronized(emvLock) { isEmvProcessing = false }
            throw e
        }
    }

    /**
     * Force reset EMV by reinitializing the entire EMV subsystem
     */
    private fun forceResetEmv() {
        println("Force resetting EMV...")

        try {
            // First do a normal reset
            resetEmvState()

            // Use EmvUtils to reinitialize EMV configuration
            EmvUtils.reinitializeEmv()

            println("EMV force reset completed successfully")

        } catch (e: Exception) {
            println("Error during EMV force reset: ${e.message}")
            e.printStackTrace()
            // Ensure flag is reset even if other operations fail
            synchronized(emvLock) { isEmvProcessing = false }
            throw e
        }
    }

    /**
     * Reset all transaction-related data after transaction completion
     * This clears sensitive data and prepares for the next transaction
     */
    private fun resetAllTransactionData() {
        println("Resetting all transaction data...")

        try {
            // Stop the timeout watchdog for the transaction that is finishing so
            // it cannot wake up later and reset the NEXT transaction.
            cancelEmvTimeout()

            // Required by the Trendit basesdk EMV contract: must be called after
            // each process() invocation completes (success OR failure) to close
            // the card device and release per-transaction kernel state. Skipping
            // this caused PayPass torn-log entries to accumulate across runs,
            // producing onTornTransRecoverData callbacks on every subsequent
            // transaction and eventually wedging the kernel into -210/-205.
            try {
                emvDevice.processEnd()
                println("emvDevice.processEnd() called")
            } catch (e: Exception) {
                println("processEnd error (ignored): ${e.message}")
            }

            // Reset transaction amounts and identifiers
            amountMinor = 0L
            accountType = "00"
            stan = 1

            // Clear all card-related data
            PAN = ""
            EXP = ""
            Track2 = ""
            cardholderName = ""
            PanSeqNo = ""

            // Clear EMV-specific data
            ICCData = ""
            AID = ""
            TVR = ""
            TSI = ""

            // Clear sensitive security data
            PINBlock = ""

            // Reset PIN retry tracking
            pinRetryCount = 0

            // Reset processing state
            synchronized(emvLock) {
                isEmvProcessing = false
                println("EMV processing flag reset to false")
            }

            // Clear transaction data object
            transData = EMVTransData()

            // Clear companion object amount
            Amount = ""

            // Reset offline card flag
            offlineCard = false

            println("All transaction data reset completed successfully")

        } catch (e: Exception) {
            println("Error during transaction data reset: ${e.message}")
            e.printStackTrace()
            // Ensure critical flags are reset even if other operations fail
            synchronized(emvLock) { isEmvProcessing = false }
            throw e
        }
    }

    /**
     * Start a timeout mechanism to automatically reset EMV if it gets stuck
     */
    private fun startEmvTimeout() {
        val generation: Long
        synchronized(emvLock) {
            // Interrupt any watchdog left over from a previous transaction and
            // bump the generation so that, even if that old watchdog is mid-sleep
            // and misses the interrupt, it will see a stale generation and bail
            // instead of resetting THIS transaction.
            emvTimeoutThread?.interrupt()
            emvTimeoutGeneration++
            generation = emvTimeoutGeneration
        }

        emvTimeoutThread = thread {
            try {
                // Wait for 60 seconds
                Thread.sleep(60000)

                // Check if EMV is still processing after timeout
                synchronized(emvLock) {
                    // Only fire if this watchdog still owns the active transaction.
                    // A newer cashout bumps the generation, so a watchdog left over
                    // from a finished transaction is a no-op here and can never
                    // reset a later, in-flight transaction.
                    if (isEmvProcessing && generation == emvTimeoutGeneration) {
                        println("EMV timeout detected - force resetting EMV state")

                        try {
                            // Force reset the EMV state
                            resetEmvState()
                            sendActionError("TIMEOUT", "EMV operation timed out and was reset")
                        } catch (e: Exception) {
                            println("Error during timeout reset: ${e.message}")
                            e.printStackTrace()
                            sendActionError("TIMEOUT_ERROR", "EMV timeout reset failed: ${e.message}")
                        }
                    }
                }
            } catch (e: InterruptedException) {
                // Thread was interrupted, which is normal when transaction completes
                println("EMV timeout thread interrupted (normal)")
            } catch (e: Exception) {
                println("Error in EMV timeout thread: ${e.message}")
                e.printStackTrace()
            }
        }
    }

    /**
     * Cancel the EMV timeout watchdog once a transaction has finished (success,
     * failure, or cancellation). Interrupts the sleeping thread and bumps the
     * generation so any watchdog that already passed its interrupt check becomes
     * a no-op. Safe to call when no watchdog is running.
     */
    private fun cancelEmvTimeout() {
        synchronized(emvLock) {
            emvTimeoutThread?.interrupt()
            emvTimeoutThread = null
            emvTimeoutGeneration++
        }
    }

    private fun validateSdkInitialization(): Boolean {
        return try {
            // Check if POS device manager is initialized
            val posManager = POSDeviceManager.getInstance()
            if (posManager == null) {
                println("POSDeviceManager is null")
                return false
            }

            // Check if EMV device is available
            val emvDev = posManager.emvDevice
            if (emvDev == null) {
                println("EMV device is null")
                return false
            }

            // Check if ICC card device is available
            val iccDev = posManager.iccCardDevice
            if (iccDev == null) {
                println("ICC card device is null")
                return false
            }

            println("SDK validation passed")
            true
        } catch (e: Exception) {
            println("SDK validation failed: ${e.message}")
            false
        }
    }

    private fun validateTerminalConfiguration(): Boolean {
        return try {
            // Check if terminal parameters are set
            if (!::TID.isInitialized || TID.isNullOrEmpty() || TID == "null") {
                println("TID not configured")
                return false
            }

            if (!::MID.isInitialized || MID.isNullOrEmpty() || MID == "null") {
                println("MID not configured")
                return false
            }

            if (!::TMK.isInitialized || TMK.isNullOrEmpty() || TMK == "null") {
                println("TMK not configured")
                return false
            }

            println("Terminal configuration validation passed")
            true
        } catch (e: Exception) {
            println("Terminal configuration validation failed: ${e.message}")
            false
        }
    }

    private fun getDeviceStatus(): Map<String, Any> {
        return try {
            val posManager = POSDeviceManager.getInstance()
            val terminalSpec = posManager?.terminalDevice?.terminalSpec

            mapOf(
                "serialNumber" to (terminalSpec?.serialNumber ?: "Unknown"),
                "model" to (terminalSpec?.model ?: "Unknown"),
                "sdkVersion" to (terminalSpec?.sdkVersion ?: "Unknown"),
                "emvDeviceAvailable" to (posManager?.emvDevice != null),
                "iccDeviceAvailable" to (posManager?.iccCardDevice != null),
                "pinPadDeviceAvailable" to (posManager?.pinPadDevice != null),
                "terminalConfigured" to validateTerminalConfiguration(),
                "sdkInitialized" to validateSdkInitialization()
            )
        } catch (e: Exception) {
            println("Error getting device status: ${e.message}")
            mapOf(
                "error" to "Failed to get device status: ${e.message}",
                "sdkInitialized" to false,
                "terminalConfigured" to false
            )
        }
    }

    override fun encodeMessage(message: JSONObject?): ByteBuffer? {
        return JSONMessageCodec.INSTANCE.encodeMessage(message)
    }

    override fun decodeMessage(message: ByteBuffer?): JSONObject? {
        return JSONMessageCodec.INSTANCE.decodeMessage(message) as JSONObject?
    }
}
