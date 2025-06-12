# PIN Block Decryption Solution

## Problem
You're getting an encrypted PIN block `d8b1e16ffcdf5697` but need to reverse the process to get the plain PIN block. The issue is that the PIN block is incorrectly encrypted because the system isn't following the proper key injection sequence.

## Root Cause
The current `loadKey()` method in `EmvUtils.java` was using hardcoded keys instead of the proper TMK (Terminal Master Key) and TPK (Terminal PIN Key) from the stored preferences.

## Solution Implemented

### 1. Fixed Key Loading Process
Updated `EmvUtils.loadKey()` method to:
- Properly decrypt TMK using the communication key
- Use the actual TPK from MainActivity preferences instead of hardcoded values
- Follow the correct sequence: inject main key (TMK), then inject PIN key (TPK)

### 2. Added PIN Block Decryption Methods
Added two new methods to `EmvUtils.java`:

#### `decryptPinBlock(String encryptedPinBlock)`
- Decrypts the encrypted PIN block using the TPK
- Returns the plain PIN block in hex format

#### `extractPinFromPinBlock(String plainPinBlock, String pan)`
- Extracts the actual PIN digits from the plain PIN block
- Supports ISO 9564-1 format
- Returns the PIN as a string

### 3. Created Example Usage Class
Created `PinBlockDecryptionExample.java` with:
- Complete demonstration of the decryption process
- Key validation checks
- PIN block structure analysis for debugging
- Manual decryption method as fallback

## How to Use

### Quick Test
```java
// Test with your problematic PIN block
EmvUtils.testPinBlockDecryption();
```

### Full Demonstration
```java
// Complete demo with error handling
PinBlockDecryptionExample.demonstratePinBlockDecryption();
```

### Manual Usage
```java
// Step 1: Decrypt PIN block
String plainPinBlock = EmvUtils.decryptPinBlock("d8b1e16ffcdf5697");

// Step 2: Extract PIN
String pin = EmvUtils.extractPinFromPinBlock(plainPinBlock, "");
```

## Key Changes Made

### In `EmvUtils.java`:
1. **Fixed `loadKey()` method** - Now uses proper TMK/TPK from preferences
2. **Added `decryptPinBlock()`** - Decrypts encrypted PIN blocks
3. **Added `extractPinFromPinBlock()`** - Extracts PIN from plain PIN block
4. **Added `testPinBlockDecryption()`** - Test method for your specific case

### New File: `PinBlockDecryptionExample.java`
- Complete example implementation
- Error handling and validation
- Debugging tools for PIN block analysis

## Correct Process Flow

### Before (Incorrect):
1. Hardcoded keys were loaded
2. PIN pad encrypted with wrong key
3. Result: Incorrectly encrypted PIN block

### After (Correct):
1. **Inject main key (TMK)** - Decrypt and load TMK using communication key
2. **Inject PIN key (TPK)** - Load TPK from preferences  
3. **PIN pad encryption** - Uses correct TPK to encrypt PIN
4. **Decryption** - Use same TPK to decrypt PIN block and extract PIN

## Testing Steps

1. **Ensure keys are configured**:
   ```java
   // Check that TMK and TPK are set in MainActivity preferences
   ```

2. **Test decryption**:
   ```java
   PinBlockDecryptionExample.demonstratePinBlockDecryption();
   ```

3. **Check logs** for detailed output showing each step

## Expected Output
When you run the test with your PIN block `d8b1e16ffcdf5697`, you should see:
- Decrypted plain PIN block
- Extracted PIN digits
- PIN length validation
- Detailed logging of each step

## Notes
- The TPK must be properly configured in MainActivity preferences
- The PIN block format follows ISO 9564-1 standard
- All operations include proper error handling and logging
- The solution maintains security by not logging sensitive key data

## Next Steps
1. Run the test methods to verify the decryption works
2. Integrate the corrected key loading process
3. Use the decryption methods in your PIN handling workflow
4. Monitor logs to ensure proper operation
