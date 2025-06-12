package com.teqpace.kashpay_pos.utils;

import com.trendit.basesdk.POSDeviceManager;
import com.trendit.basesdk.device.led.LedConstants;
import com.trendit.basesdk.device.led.LedDevice;

public class LedControl {

    public static void readCard() {
        LedDevice ledDevice = POSDeviceManager.getInstance().getLedDevice();
        ledDevice.turnOff(new int[]{LedConstants.COLOR_ALL});
        ledDevice.turnOn(new int[]{LedConstants.COLOR_BLUE});
    }

    public static void removeCard() {
        LedDevice ledDevice = POSDeviceManager.getInstance().getLedDevice();
        ledDevice.turnOn(new int[]{LedConstants.COLOR_ALL});
        ledDevice.turnOff(new int[]{LedConstants.COLOR_RED});
    }

    public static void processing() {
        LedDevice ledDevice = POSDeviceManager.getInstance().getLedDevice();
        ledDevice.turnOn(new int[]{LedConstants.COLOR_ALL});
        ledDevice.turnOff(new int[]{LedConstants.COLOR_RED});
    }

    public static void rfEmvProcessing() {
        LedDevice ledDevice = POSDeviceManager.getInstance().getLedDevice();
        ledDevice.turnOff(new int[]{LedConstants.COLOR_ALL});
        ledDevice.turnOn(new int[]{LedConstants.COLOR_BLUE, LedConstants.COLOR_YELLOW});
    }

    public static void transError() {
        LedDevice ledDevice = POSDeviceManager.getInstance().getLedDevice();
        ledDevice.turnOff(new int[]{LedConstants.COLOR_ALL});
        ledDevice.turnOn(new int[]{LedConstants.COLOR_RED});
    }

    public static void close() {
        LedDevice ledDevice = POSDeviceManager.getInstance().getLedDevice();
        ledDevice.turnOff(new int[]{LedConstants.COLOR_ALL});
    }

}
