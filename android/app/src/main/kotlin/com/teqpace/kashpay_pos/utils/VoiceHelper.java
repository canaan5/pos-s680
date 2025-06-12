package com.teqpace.kashpay_pos.utils;

import android.media.AudioManager;
import android.media.SoundPool;
import com.teqpace.kashpay_pos.MainActivity;
import com.teqpace.kashpay_pos.R;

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
        loadId = soundPool.load(MainActivity.instance.getApplicationContext(), R.raw.click_sound, 1);
    }

    public void play(){
        soundPool.play(loadId, 1.0f, 1.0f, 1, 0, 1.0f);
    }

    private SoundPool initSoundPool(){
        return new SoundPool(10, AudioManager.STREAM_NOTIFICATION, 5);
    }
}
