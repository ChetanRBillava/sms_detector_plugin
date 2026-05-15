package com.crb.plugin.sms_detector

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import org.json.JSONArray
import org.json.JSONObject

class IncomingSmsReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
            return
        }

        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        if (messages.isEmpty()) return

        val address = messages.firstOrNull()?.displayOriginatingAddress ?: ""
        val timestamp = messages.firstOrNull()?.timestampMillis ?: System.currentTimeMillis()
        val body = messages.joinToString(separator = "") { it.messageBody ?: "" }
        val partsCount = messages.size

        saveSmsToPreferences(
            context = context,
            address = address,
            body = body,
            timestamp = timestamp,
            partsCount = partsCount
        )

        val data = mapOf(
            "address" to address,
            "body" to body,
            "timestamp" to timestamp,
            "partsCount" to partsCount
        )

        SmsDetectorPlugin.eventSink?.success(data)
    }

    private fun saveSmsToPreferences(
        context: Context,
        address: String,
        body: String,
        timestamp: Long,
        partsCount: Int
    ) {
        val prefs = context.getSharedPreferences("sms_detector_store", Context.MODE_PRIVATE)

        val smsJson = JSONObject().apply {
            put("address", address)
            put("body", body)
            put("timestamp", timestamp)
            put("partsCount", partsCount)
        }

        val maxStoredMessages = 100
        val existing = prefs.getString("sms_history", "[]") ?: "[]"
        val historyArray = JSONArray(existing)
        historyArray.put(smsJson)

        val trimmedArray = JSONArray()
        val start = maxOf(0, historyArray.length() - maxStoredMessages)
        for (i in start until historyArray.length()) {
            trimmedArray.put(historyArray.get(i))
        }

        prefs.edit()
            .putString("sms_history", trimmedArray.toString())
            .putString("last_sms", smsJson.toString())
            .putString("last_sms_sender", address)
            .putString("last_sms_body", body)
            .putLong("last_sms_timestamp", timestamp)
            .putInt("last_sms_parts_count", partsCount)
            .putBoolean("has_new_sms", true)
            .apply()
    }
}