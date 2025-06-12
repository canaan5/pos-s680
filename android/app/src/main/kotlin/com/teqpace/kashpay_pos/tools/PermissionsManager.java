package com.teqpace.kashpay_pos.tools;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;

import java.util.ArrayList;

/**
 * Created by Canaan Etai.
 * 2021/03/05
 */

public abstract class PermissionsManager {

    private static final String PACKAGE_URL_SCHEME = "package:";
    private Activity mTargetActivity;

    /**
     * Permission passed
     *
     * @param requestCode requestCode
     */
    public abstract void authorized(int requestCode);

    /**
     * permission exist but not authorized
     *
     * @param requestCode      requestCode
     * @param lacksPermissions lacksPermissions
     */
    public abstract void noAuthorization(int requestCode, String[] lacksPermissions);

    /**
     * <p>
     * For systems below Android 6.0, as long as permission is added to the manifest file,
     * checkSelfPermission will return authorized even if it is denied in the settings!
     * The verification is meaningless.。
     */
    public abstract void ignore();

    /**
     * Constructor
     *
     * @param targetActivity target Activity
     */
    public PermissionsManager(Activity targetActivity) {
        mTargetActivity = targetActivity;
    }

    /**
     * Check permission
     *
     * @param requestCode requestCode
     * @param permissions permissions
     */
    public void checkPermissions(int requestCode, String[] permissions) {

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            // Android 6.0 dynamic permission
            ArrayList<String> lacks = new ArrayList<>();
            for (String permission : permissions) {
                if (mTargetActivity.checkSelfPermission(permission) == PackageManager.PERMISSION_DENIED) {
                    lacks.add(permission);
                }
            }

            if (!lacks.isEmpty()) {
                // Exist but not authorized
                String[] lacksPermissions = new String[lacks.size()];
                lacksPermissions = lacks.toArray(lacksPermissions);

                //Apply this for CAMERA permission
                mTargetActivity.requestPermissions(lacksPermissions, requestCode);
            } else {
                // 授权
                authorized(requestCode);
            }
        } else {
            // 6.0 ignore for the version and below
            ignore();
        }
    }

    /**
     * Re-check Permission
     *
     * @param requestCode  requestCode
     * @param permissions  permissions
     * @param grantResults grantResults
     */
    public void recheckPermissions(int requestCode, String[] permissions, int[] grantResults) {
        for (int grantResult : grantResults) {
            if (grantResult == PackageManager.PERMISSION_DENIED) {

                noAuthorization(requestCode, permissions);
                return;
            }
        }


        authorized(requestCode);
    }

    /**
     * Open system settings
     *
     * @param context context
     */
    public static void startAppSettings(Context context) {
        Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
        intent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        intent.setData(Uri.parse(PACKAGE_URL_SCHEME + context.getPackageName()));
        context.startActivity(intent);
    }
}