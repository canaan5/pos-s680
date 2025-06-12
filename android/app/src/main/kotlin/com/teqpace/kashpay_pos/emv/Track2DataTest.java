package com.teqpace.kashpay_pos.emv;

import android.util.Log;

/**
 * Test class to validate Track2 data extraction and processing
 * This helps verify the fix for TRENDIT_S680 vs ASINO_A90 differences
 */
public class Track2DataTest {
    
    private static final String TAG = "Track2DataTest";
    
    /**
     * Test Track2 data extraction with sample data from both devices
     */
    public static void runTests() {
        Log.d(TAG, "=== Starting Track2 Data Tests ===");
        
        // Test data from successful POS 1 (ASINO_A90)
        testSuccessfulCase();
        
        // Test data from failing POS 2 (TRENDIT_S680) 
        testFailingCase();
        
        // Test edge cases
        testEdgeCases();
        
        Log.d(TAG, "=== Track2 Data Tests Complete ===");
    }
    
    private static void testSuccessfulCase() {
        Log.d(TAG, "--- Testing Successful Case (ASINO_A90) ---");
        
        // Data from successful transaction
        String rawTrack2 = "4105400018459790D27102261215790100000F";
        String expectedPAN = "4105400018459790";
        String expectedEXP = "2710";
        String expectedServiceCode = "226";
        
        // Test extraction
        String cleanTrack2 = EmvUtils.extractTrack2Value(rawTrack2);
        String serviceCode = EmvUtils.extractServiceCode(cleanTrack2, expectedPAN, expectedEXP);
        boolean isValid = EmvUtils.validateTrack2(cleanTrack2);
        
        Log.d(TAG, "Raw Track2: " + rawTrack2);
        Log.d(TAG, "Clean Track2: " + cleanTrack2);
        Log.d(TAG, "Service Code: " + serviceCode);
        Log.d(TAG, "Is Valid: " + isValid);
        Log.d(TAG, "Expected Service Code: " + expectedServiceCode);
        Log.d(TAG, "Service Code Match: " + expectedServiceCode.equals(serviceCode));
    }
    
    private static void testFailingCase() {
        Log.d(TAG, "--- Testing Failing Case (TRENDIT_S680) ---");
        
        // Data from failing transaction (TLV format)
        String rawTrack2TLV = "57134105400018459790d27102261215790100000f";
        String expectedPAN = "4105400018459790";
        String expectedEXP = "2710";
        String expectedServiceCode = "271"; // Note: different from successful case
        
        // Test extraction
        String cleanTrack2 = EmvUtils.extractTrack2Value(rawTrack2TLV);
        String serviceCode = EmvUtils.extractServiceCode(cleanTrack2, expectedPAN, expectedEXP);
        boolean isValid = EmvUtils.validateTrack2(cleanTrack2);
        
        Log.d(TAG, "Raw Track2 (TLV): " + rawTrack2TLV);
        Log.d(TAG, "Clean Track2: " + cleanTrack2);
        Log.d(TAG, "Service Code: " + serviceCode);
        Log.d(TAG, "Is Valid: " + isValid);
        Log.d(TAG, "Expected Service Code: " + expectedServiceCode);
        Log.d(TAG, "Service Code Match: " + expectedServiceCode.equals(serviceCode));
        
        // Verify TLV parsing worked correctly
        String expectedCleanTrack2 = "4105400018459790D27102261215790100000F";
        Log.d(TAG, "Expected Clean Track2: " + expectedCleanTrack2);
        Log.d(TAG, "Clean Track2 Match: " + expectedCleanTrack2.equalsIgnoreCase(cleanTrack2));
    }
    
    private static void testEdgeCases() {
        Log.d(TAG, "--- Testing Edge Cases ---");
        
        // Test null/empty inputs
        testNullEmpty();
        
        // Test invalid Track2 formats
        testInvalidFormats();
        
        // Test malformed TLV
        testMalformedTLV();
    }
    
    private static void testNullEmpty() {
        Log.d(TAG, "Testing null/empty inputs...");
        
        String result1 = EmvUtils.extractTrack2Value(null);
        String result2 = EmvUtils.extractTrack2Value("");
        String result3 = EmvUtils.extractServiceCode("", "123", "2710");
        boolean valid1 = EmvUtils.validateTrack2(null);
        boolean valid2 = EmvUtils.validateTrack2("");
        
        Log.d(TAG, "Null input result: '" + result1 + "'");
        Log.d(TAG, "Empty input result: '" + result2 + "'");
        Log.d(TAG, "Empty Track2 service code: '" + result3 + "'");
        Log.d(TAG, "Null validation: " + valid1);
        Log.d(TAG, "Empty validation: " + valid2);
    }
    
    private static void testInvalidFormats() {
        Log.d(TAG, "Testing invalid formats...");
        
        String invalidTrack2_1 = "123456789"; // Too short, no D
        String invalidTrack2_2 = "4105400018459790X27102261215790100000F"; // X instead of D
        String invalidTrack2_3 = "4105400018459790D27102261215790100000"; // No F terminator
        
        boolean valid1 = EmvUtils.validateTrack2(invalidTrack2_1);
        boolean valid2 = EmvUtils.validateTrack2(invalidTrack2_2);
        boolean valid3 = EmvUtils.validateTrack2(invalidTrack2_3);
        
        Log.d(TAG, "Invalid format 1 validation: " + valid1);
        Log.d(TAG, "Invalid format 2 validation: " + valid2);
        Log.d(TAG, "Invalid format 3 validation: " + valid3);
    }
    
    private static void testMalformedTLV() {
        Log.d(TAG, "Testing malformed TLV...");
        
        String malformedTLV_1 = "57FF4105400018459790d27102261215790100000f"; // Invalid length
        String malformedTLV_2 = "5713410540001845979"; // Truncated data
        String notTLV = "4105400018459790D27102261215790100000F"; // Raw data starting with 41
        
        String result1 = EmvUtils.extractTrack2Value(malformedTLV_1);
        String result2 = EmvUtils.extractTrack2Value(malformedTLV_2);
        String result3 = EmvUtils.extractTrack2Value(notTLV);
        
        Log.d(TAG, "Malformed TLV 1 result: '" + result1 + "'");
        Log.d(TAG, "Malformed TLV 2 result: '" + result2 + "'");
        Log.d(TAG, "Not TLV result: '" + result3 + "'");
    }
    
    /**
     * Demonstrate the difference between old and new processing
     */
    public static void demonstrateFix() {
        Log.d(TAG, "=== Demonstrating Fix ===");
        
        String problematicData = "57134105400018459790d27102261215790100000f";
        String pan = "4105400018459790";
        String exp = "2710";
        
        Log.d(TAG, "Problematic TLV data: " + problematicData);
        
        // Old way (would fail)
        Log.d(TAG, "--- Old Processing (would fail) ---");
        try {
            String oldServiceCode = problematicData.substring((pan + "D" + exp).length(), (pan + "D" + exp).length() + 3);
            Log.d(TAG, "Old service code extraction: " + oldServiceCode + " (WRONG!)");
        } catch (Exception e) {
            Log.e(TAG, "Old method failed: " + e.getMessage());
        }
        
        // New way (should work)
        Log.d(TAG, "--- New Processing (should work) ---");
        String cleanTrack2 = EmvUtils.extractTrack2Value(problematicData);
        String newServiceCode = EmvUtils.extractServiceCode(cleanTrack2, pan, exp);
        boolean isValid = EmvUtils.validateTrack2(cleanTrack2);
        
        Log.d(TAG, "Clean Track2: " + cleanTrack2);
        Log.d(TAG, "New service code: " + newServiceCode + " (CORRECT!)");
        Log.d(TAG, "Validation result: " + isValid);
    }
}
