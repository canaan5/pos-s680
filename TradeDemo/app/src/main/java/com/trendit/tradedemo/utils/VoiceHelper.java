package com.trendit.tradedemo.utils;

import android.media.AudioManager;
import android.media.SoundPool;

import com.trendit.tradedemo.BaseApplication;
import com.trendit.tradedemo.R;

/**
 * time 2018/6/6.
 *
 * @author panxing
 */
public class VoiceHelper {
    private SoundPool soundPool;
    private int loadId;
    public VoiceHelper() {
        this.soundPool = initSoundPool();
//        loadId = soundPool.load(BaseApplication.getInstance(), R.raw.beep, 1);
        loadId = soundPool.load(BaseApplication.getInstance(), R.raw.click_sound, 1);
    }

    public void play(){
        soundPool.play(loadId, 1.0f, 1.0f, 1, 0, 1.0f);
    }

    private SoundPool initSoundPool(){
        return new SoundPool(10, AudioManager.STREAM_NOTIFICATION, 5);
    }
}
