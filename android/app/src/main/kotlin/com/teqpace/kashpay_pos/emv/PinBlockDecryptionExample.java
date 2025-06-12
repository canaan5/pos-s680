package com.teqpace.kashpay_pos.emv;

import android.util.Log;
import com.teqpace.kashpay_pos.MainActivity;

/**
 * Example class demonstrating how to decrypt PIN blocks and extract PINs
 * 
 * This addresses the issue where you're getting an encrypted PIN block
 * "d8b1e16ffcdf5697" and need to reverse the process to get the plain PIN.
 * 
 * The correct process should be:
 * 1. Inject main key (TMK)
 * 2. Inject PIN key (TPK) 
 * 3. PIN pad uses TPK to encrypt PIN block result
 * 
 * To reverse this:
 * 1. Use the same TPK to decrypt the PIN block
 * 2. Extract the PIN from the decrypted PIN block
 */
public class PinBlockDecryptionExample {
    
    private static final String TAG = "PinBlockDecryption";
    
    /**
     * Main method to demonstrate PIN block decryption
     * Call this method with your encrypted PIN block
     */
    public static void demonstratePinBlockDecryption() {
        try {
            // Your problematic PIN block
            String encryptedPinBlock = "d8b1e16ffcdf5697";
            
            Log.d(TAG, "=== PIN Block Decryption Demo ===");
            Log.d(TAG, "Problem: Encrypted PIN block: " + encryptedPinBlock);
            Log.d(TAG, "Goal: Extract the plain PIN");
            
            // Check if keys are properly loaded
            if (!areKeysLoaded()) {
                Log.e(TAG, "Keys are not properly loaded. Please ensure TMK and TPK are configured.");
                return;
            }
            
            // Step 1: Decrypt the PIN block using the TPK
            Log.d(TAG, "Step 1: Decrypting PIN block using TPK...");
            String plainPinBlock = EmvUtils.decryptPinBlock(encryptedPinBlock);
            
            if (plainPinBlock == null) {
                Log.e(TAG, "Failed to decrypt PIN block. Check TPK configuration.");
                return;
            }
            
            Log.d(TAG, "Decrypted PIN block: " + plainPinBlock);
            
            // Step 2: Extract PIN from the plain PIN block
            Log.d(TAG, "Step 2: Extracting PIN from plain PIN block...");
            
            // Note: For proper PIN extraction, you need the PAN (Primary Account Number)
            // For demonstration, we'll extract without PAN validation
            String extractedPin = EmvUtils.extractPinFromPinBlock(plainPinBlock, "");
            
            if (extractedPin != null) {
                Log.d(TAG, "SUCCESS: Extracted PIN: " + extractedPin);
                Log.d(TAG, "PIN length: " + extractedPin.length());
            } else {
                Log.e(TAG, "Failed to extract PIN from plain PIN block");
                // Let's analyze the PIN block structure
                analyzePinBlockStructure(plainPinBlock);
            }
            
            Log.d(TAG, "=== End Demo ===");
            
        } catch (Exception e) {
            Log.e(TAG, "Error in PIN block decryption demo: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * Check if the required keys are loaded
     */
    private static boolean areKeysLoaded() {
        try {
            if (MainActivity.instance == null) {
                Log.e(TAG, "MainActivity instance is null");
                return false;
            }
            
            if (MainActivity.instance.TPK == null || MainActivity.instance.TPK.isEmpty() || 
                MainActivity.instance.TPK.equals("null")) {
                Log.e(TAG, "TPK is not configured");
                return false;
            }
            
            if (MainActivity.instance.TMK == null || MainActivity.instance.TMK.isEmpty() || 
                MainActivity.instance.TMK.equals("null")) {
                Log.e(TAG, "TMK is not configured");
                return false;
            }
            
            Log.d(TAG, "Keys are properly loaded");
            Log.d(TAG, "TPK: " + MainActivity.instance.TPK);
            // Don't log TMK for security reasons
            
            return true;
        } catch (Exception e) {
            Log.e(TAG, "Error checking keys: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Analyze PIN block structure for debugging
     */
    private static void analyzePinBlockStructure(String pinBlock) {
        try {
            if (pinBlock == null || pinBlock.length() != 16) {
                Log.e(TAG, "Invalid PIN block for analysis: " + pinBlock);
                return;
            }
            
            Log.d(TAG, "=== PIN Block Analysis ===");
            Log.d(TAG, "PIN Block: " + pinBlock);
            
            // Convert to bytes for analysis
            byte[] bytes = new byte[8];
            for (int i = 0; i < 8; i++) {
                String hex = pinBlock.substring(i * 2, i * 2 + 2);
                bytes[i] = (byte) Integer.parseInt(hex, 16);
            }
            
            // Analyze first byte
            int firstByte = bytes[0] & 0xFF;
            int pinLength = firstByte & 0x0F;
            int formatCode = (firstByte >> 4) & 0x0F;
            
            Log.d(TAG, "First byte: 0x" + String.format("%02X", firstByte));
            Log.d(TAG, "Format code: " + formatCode);
            Log.d(TAG, "PIN length: " + pinLength);
            
            // Show all bytes
            StringBuilder byteStr = new StringBuilder();
            for (byte b : bytes) {
                byteStr.append(String.format("%02X ", b & 0xFF));
            }
            Log.d(TAG, "All bytes: " + byteStr.toString());
            
            Log.d(TAG, "=== End Analysis ===");
            
        } catch (Exception e) {
            Log.e(TAG, "Error analyzing PIN block: " + e.getMessage());
        }
    }
    
    /**
     * Alternative method to manually decrypt PIN block if automatic method fails
     */
    public static String manualPinBlockDecryption(String encryptedPinBlock, String tpkKey) {
        try {
            Log.d(TAG, "=== Manual PIN Block Decryption ===");
            Log.d(TAG, "Encrypted PIN block: " + encryptedPinBlock);
            Log.d(TAG, "Using TPK: " + tpkKey);
            
            // Use CryptoHelper directly
            com.teqpace.kashpay_pos.helper.CryptoHelper cryptoHelper = 
                new com.teqpace.kashpay_pos.helper.CryptoHelper();
            
            String decrypted = cryptoHelper.getDecryptedValue(tpkKey, encryptedPinBlock);
            
            Log.d(TAG, "Manually decrypted PIN block: " + decrypted);
            Log.d(TAG, "=== End Manual Decryption ===");
            
            return decrypted;
            
        } catch (Exception e) {
            Log.e(TAG, "Error in manual decryption: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }
}
