package com.crb.plugin.sms_detector

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

class SmsDetectorPlugin : FlutterPlugin, EventChannel.StreamHandler, MethodChannel.MethodCallHandler {

  private lateinit var eventChannel: EventChannel
  private lateinit var methodChannel: MethodChannel
  private lateinit var applicationContext: Context

  companion object {
    var eventSink: EventChannel.EventSink? = null
  }

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    applicationContext = binding.applicationContext

    eventChannel = EventChannel(binding.binaryMessenger, "sms_detector/incoming")
    eventChannel.setStreamHandler(this)

    methodChannel = MethodChannel(binding.binaryMessenger, "sms_detector/methods")
    methodChannel.setMethodCallHandler(this)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    eventChannel.setStreamHandler(null)
    methodChannel.setMethodCallHandler(null)
    eventSink = null
  }

  override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
    eventSink = events
  }

  override fun onCancel(arguments: Any?) {
    eventSink = null
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "getLastSms" -> {
        result.success(getLastSms())
      }
      "getSmsHistory" -> {
        val limit = call.argument<Int>("limit")
        result.success(getSmsHistory(limit))
      }
      "clearSmsHistory" -> {
        clearSmsHistory()
        result.success(true)
      }
      "hasNewSms" -> {
        result.success(hasNewSms())
      }
      "markSmsAsRead" -> {
        markSmsAsRead()
        result.success(true)
      }
      else -> result.notImplemented()
    }
  }

  private fun getPrefs() =
    applicationContext.getSharedPreferences("sms_detector_store", Context.MODE_PRIVATE)

  private fun getLastSms(): Map<String, Any?>? {
    val prefs = getPrefs()
    val jsonString = prefs.getString("last_sms", null) ?: return null
    val json = JSONObject(jsonString)

    return mapOf(
      "address" to json.optString("address"),
      "body" to json.optString("body"),
      "timestamp" to json.optLong("timestamp"),
      "partsCount" to json.optInt("partsCount")
    )
  }

  private fun getSmsHistory( limit:Int?): List<Map<String, Any?>> {

    val prefs = getPrefs()
    val jsonString = prefs.getString("sms_history", "[]") ?: "[]"
    val jsonArray = JSONArray(jsonString)

    val list = mutableListOf<Map<String, Any?>>()
    val safeLimit = limit?.coerceIn(1, 200) ?: jsonArray.length()
    val startIndex = maxOf(0, jsonArray.length() - safeLimit)

    for (i in jsonArray.length() - 1 downTo startIndex) {
      val item = jsonArray.getJSONObject(i)
      list.add(
        mapOf(
          "address" to item.optString("address"),
          "body" to item.optString("body"),
          "timestamp" to item.optLong("timestamp"),
          "partsCount" to item.optInt("partsCount")
        )
      )
    }

    return list
  }

  private fun clearSmsHistory() {
    getPrefs().edit()
      .remove("sms_history")
      .remove("last_sms")
      .remove("last_sms_sender")
      .remove("last_sms_body")
      .remove("last_sms_timestamp")
      .remove("last_sms_parts_count")
      .putBoolean("has_new_sms", false)
      .apply()
  }

  private fun hasNewSms(): Boolean {
    return getPrefs().getBoolean("has_new_sms", false)
  }

  private fun markSmsAsRead() {
    getPrefs().edit()
      .putBoolean("has_new_sms", false)
      .apply()
  }
}