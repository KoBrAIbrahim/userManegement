# Troubleshooting: "Error Loading Data"

## Quick Fixes Applied:

### 1. ✅ Fixed API URL
Changed from:
```dart
static const String baseUrl = 'https://69391cabc8d59937aa068757.mockapi.io/api/v1';
```
To:
```dart
static const String baseUrl = 'https://69391cabc8d59937aa068757.mockapi.io';
```

### 2. ✅ Added Internet Permissions (Android)
Added to AndroidManifest.xml:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### 3. ✅ Added Debug Logging
Now the app will print detailed logs in the console:
- API URL being called
- HTTP response status
- Number of users loaded
- Any errors that occur

## How to Test:

### Step 1: Restart the App
```bash
flutter run
```

### Step 2: Check Console Output
Look for these debug messages:
```
UserProvider: Starting to fetch users...
Fetching users from: https://69391cabc8d59937aa068757.mockapi.io/users
Response status: 200
Loaded X users
UserProvider: Fetched X users
```

### Step 3: If Still Getting Errors

#### Check the exact error message in console
The debug logs will show:
- The exact URL being called
- The HTTP status code
- The error message

#### Common Issues:

1. **Network Connection**
   - Make sure your device/simulator has internet access
   - Try opening Safari/Chrome on the device and visiting: https://69391cabc8d59937aa068757.mockapi.io/users
   - You should see JSON data

2. **MockAPI URL Verification**
   - Verify the MockAPI project exists
   - Check if the endpoint returns data in browser
   - Ensure the data format matches:
   ```json
   {
     "id": "1",
     "name": "Ibrahim Ghanem",
     "age": 27,
     "photo": "IMG_2701.jpg",
     "blockedAt": null
   }
   ```

3. **CORS Issues** (not applicable for mobile apps)
   - Mobile apps don't have CORS restrictions
   - Only web apps would have this issue

4. **API Rate Limiting**
   - MockAPI might have rate limits
   - Wait a few minutes and try again

## Testing the API Manually:

### Option 1: Use curl
```bash
curl https://69391cabc8d59937aa068757.mockapi.io/users
```

### Option 2: Use browser
Open this URL in your browser:
```
https://69391cabc8d59937aa068757.mockapi.io/users
```

You should see JSON data with users.

## Next Steps:

1. **Run the app**: `flutter run`
2. **Watch the console** for debug logs
3. **Share the console output** if errors persist

The console will show exactly what's happening with the API call!
