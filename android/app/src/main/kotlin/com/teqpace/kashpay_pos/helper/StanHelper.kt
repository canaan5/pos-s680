package com.teqpace.kashpay_pos.helper

import android.content.Context
import android.content.SharedPreferences

class StanHelper {


    companion object {
        @JvmStatic
        fun resetStan(context: Context) {
            val prefs: SharedPreferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val editor: SharedPreferences.Editor = prefs.edit()
            editor.putInt("flutter.stan", 0)
            editor.apply()
        }

        @JvmStatic
        fun setStan(context: Context, stan: String) {
            val prefs: SharedPreferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val editor: SharedPreferences.Editor = prefs.edit()
            editor.putInt("flutter.stan", stan.toInt())
            editor.apply()
        }

        @JvmStatic
        fun getStan(context: Context) : Int {
            val prefs: SharedPreferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            println(prefs.all)
            return prefs.getInt("flutter.stan", 1)
        }

        @JvmStatic
        fun incrementedStan(context: Context, stan : Int) : Int {
            var newStan = stan + 1

            if ( newStan >= 999999 ) {
                resetStan(context)
            }

//            newStan += 1
            println("New STAN: $newStan")
            this.setStan(context, newStan.toString())

            return newStan
        }

    }
}