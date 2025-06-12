package com.teqpace.kashpay_pos.utils;

import android.text.format.Time;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Locale;

/**
 * time 2018/7/16.
 *
 * @author panxing
 */
public class TimeUtils {
    private static ThreadLocal<SimpleDateFormat> dateFormatThreadLocal = new ThreadLocal<>();
    private static ThreadLocal<SimpleDateFormat> timeFormatThreadLocal = new ThreadLocal<>();

    public static String formatDate(long date,String pattern){
        SimpleDateFormat dateFormatter = dateFormatThreadLocal.get();
        if (dateFormatter == null){
            dateFormatter = new SimpleDateFormat(pattern,Locale.getDefault());
            dateFormatThreadLocal.set(dateFormatter);
        }else {
            dateFormatter.applyPattern(pattern);
        }
        return dateFormatter.format(date);
    }

    public static String transformDate(String oldDate,String oldPattern,String newPattern){
        try {
            long date = parseDate(oldDate, oldPattern);
            return formatDate(date,newPattern);
        } catch (ParseException e) {
            e.printStackTrace();
            return null;
        }
    }

    public static String getCurDate(String pattern){
        SimpleDateFormat dateFormatter = dateFormatThreadLocal.get();
        if (dateFormatter == null){
            dateFormatter = new SimpleDateFormat(pattern,Locale.getDefault());
            dateFormatThreadLocal.set(dateFormatter);
        }else {
            dateFormatter.applyPattern(pattern);
        }
        return dateFormatter.format(System.currentTimeMillis());
    }

    public static long parseDate(String date,String pattern) throws ParseException {
        SimpleDateFormat dateFormatter = dateFormatThreadLocal.get();
        if (dateFormatter == null){
            dateFormatter = new SimpleDateFormat(pattern,Locale.getDefault());
            dateFormatThreadLocal.set(dateFormatter);
        }else {
            dateFormatter.applyPattern(pattern);
        }
        return dateFormatter.parse(date).getTime();
    }

    public static String getCurTime(String pattern){
        SimpleDateFormat timeFormatter = timeFormatThreadLocal.get();
        if (timeFormatter == null){
            timeFormatter = new SimpleDateFormat(pattern,Locale.getDefault());
            timeFormatThreadLocal.set(timeFormatter);
        }else {
            timeFormatter.applyPattern(pattern);
        }
        return timeFormatter.format(System.currentTimeMillis());
    }

    public static String getSysDate() {
        Time t = new Time();
        t.setToNow();
        int year = t.year;
        int month = t.month + 1;
        int day = t.monthDay;

        int hour = t.hour; // 0-23
        int minute = t.minute;
        int second = t.second;
        return String.format("%04d%02d%02d%02d%02d%02d", year, month, day, hour, minute, second, Locale.getDefault());
    }
}
