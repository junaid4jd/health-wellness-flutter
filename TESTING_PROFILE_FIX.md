# Testing Guide: Profile Loading Fix

## Overview

This guide provides step-by-step instructions for testing the profile loading fix that addresses
the "Failed to load profile" issue.

## Prerequisites

- Flutter development environment set up
- Firebase project configured
- Access to Firebase Console
- Android emulator or iOS simulator running

## Test Scenarios

### Scenario 1: Normal User Flow (Happy Path)

**Objective**: Verify that a new user can register and access their profile without issues.

**Steps**:

1. Launch the app
2. Navigate through onboarding screens
3. Select "Patient" role
4. Complete registration with:
    - Email: `testuser1@example.com`
    - Password: `test123456`
    - Name: `Test User 1`
5. After successful registration, you should be automatically logged in
6. Navigate to the Profile tab
7. **Expected Result**: Profile loads successfully with user information displayed

**Pass Criteria**:

- ✅ No loading errors
- ✅ User name, email, and role displayed correctly
- ✅ Default settings are visible
- ✅ No "Failed to load profile" message

---

### Scenario 2: Missing Firestore Document (Auto-Recovery)

**Objective**: Verify that the app automatically creates a missing Firestore document.

**Steps**:

1. Create a user account and login (or use existing account)
2. Note the user's UID from Firebase Console
3. Open Firebase Console → Firestore Database
4. Navigate to the `users` collection
5. Find and delete the document for the logged-in user
6. In the app, force close and restart
7. **Alternative**: Navigate away from profile and back to profile
8. Tap the "Retry" button if the profile shows an error

**Expected Result**:

- The app should automatically recreate the user document
- Profile should load successfully
- Console logs should show: "Creating user document for uid: [USER_UID]"

**Pass Criteria**:

- ✅ Document is recreated in Firestore
- ✅ Profile loads without manual intervention (or after clicking Retry)
- ✅ All basic fields are populated (uid, email, name, role, settings)
- ✅ User can continue using the app normally

**How to Verify Document Creation**:

1. Check Firebase Console → Firestore Database
2. Navigate to `users` collection
3. Find the user's document by UID
4. Verify fields: `uid`, `email`, `name`, `role`, `isApproved`, `settings`, `createdAt`

---

### Scenario 3: Network Error Handling

**Objective**: Verify graceful handling of network errors.

**Steps**:

1. Login to the app
2. Navigate to Profile tab (profile should load successfully)
3. Enable Airplane Mode on your device/emulator
4. Force close and restart the app
5. Try to access Profile tab

**Expected Result**:

- Error message should appear: "Failed to load profile"
- "Retry" button should be visible
- Error message should be descriptive

**Continue Testing**:

1. Disable Airplane Mode (restore network connection)
2. Tap "Retry" button
3. **Expected Result**: Profile should load successfully

**Pass Criteria**:

- ✅ Clear error message displayed
- ✅ No app crash during network error
- ✅ Retry button functional
- ✅ Profile loads after network restored

---

### Scenario 4: Sign Out and Re-login

**Objective**: Verify profile loading works across login sessions.

**Steps**:

1. Login to the app
2. Navigate to Profile tab (verify profile loads)
3. Scroll down and tap "Logout" button
4. Confirm logout
5. Login again with the same credentials
6. Navigate to Profile tab

**Expected Result**: Profile loads successfully after re-login

**Pass Criteria**:

- ✅ Profile loads immediately after login
- ✅ All previous user data is retained
- ✅ No errors or loading issues

---

### Scenario 5: Error State - Sign Out Recovery

**Objective**: Verify the "Sign Out" option in error state works correctly.

**Steps**:

1. Login to the app
2. Trigger an error state by:
    - Deleting Firestore document AND
    - Disabling network OR
    - Revoking Firebase Auth permissions (advanced)
3. Navigate to Profile tab
4. "Failed to load profile" should appear
5. Tap "Sign Out" button
6. Confirm sign out in the dialog
7. Login again

**Expected Result**:

- Sign out should work even in error state
- After re-login, profile should load successfully

**Pass Criteria**:

- ✅ Sign Out button visible in error state
- ✅ Confirmation dialog appears
- ✅ User is logged out successfully
- ✅ Redirected to login screen
- ✅ Fresh login resolves the issue

---

### Scenario 6: Concurrent User Sessions

**Objective**: Verify profile loading works when switching between users.

**Steps**:

1. Create and login with User A (`usera@example.com`)
2. Verify Profile loads for User A
3. Logout
4. Create and login with User B (`userb@example.com`)
5. Verify Profile loads for User B
6. Logout
7. Login with User A again
8. Verify Profile loads for User A

**Expected Result**: Each user's profile loads correctly without cross-contamination

**Pass Criteria**:

- ✅ Each user sees their own data
- ✅ No caching issues between users
- ✅ Profile switches correctly on each login

---

### Scenario 7: Doctor Account with Approval Status

**Objective**: Verify profile loading works for doctor accounts (which have approval workflows).

**Steps**:

1. Navigate through onboarding
2. Select "Doctor" role
3. Complete registration with:
    - Email: `doctor1@example.com`
    - Password: `test123456`
    - Name: `Dr. Test User`
    - Specialization: `Cardiology`
4. After registration, login
5. Navigate to Profile tab

**Expected Result**:

- Profile loads successfully
- Role shows "DOCTOR"
- Doctor-specific information is displayed
- Approval status may show "Pending" (this is normal)

**Pass Criteria**:

- ✅ Profile loads without errors
- ✅ Doctor role is displayed correctly
- ✅ Specialization and other doctor info visible
- ✅ No "Failed to load profile" errors

---

### Scenario 8: Profile Edit and Reload

**Objective**: Verify profile updates and reloading work correctly.

**Steps**:

1. Login to the app
2. Navigate to Profile tab
3. Tap the "Edit" button (pencil icon in app bar)
4. Update some profile information:
    - Age: `30`
    - Gender: `Male`
    - Blood Group: `O+`
5. Save changes
6. Navigate away from Profile and back
7. Force close and restart app
8. Navigate to Profile tab

**Expected Result**:

- Updated information persists across sessions
- Profile loads successfully after edits

**Pass Criteria**:

- ✅ Edits are saved successfully
- ✅ Updated data displays immediately
- ✅ Data persists after app restart
- ✅ No loading errors after editing

---

## Monitoring Console Logs

During testing, monitor the console for these key log messages:

### Successful Initialization:

```
AuthProvider: Initializing...
AuthProvider: User data loaded: user@example.com
AuthProvider: Initialization complete. Loading: false, User: user@example.com
```

### Auto-Recovery Scenario:

```
AuthProvider: User authenticated but no Firestore document found. Creating...
Creating user document for uid: [USER_UID]
User document created successfully
AuthProvider: User data loaded: user@example.com
```

### Error Scenario:

```
AuthProvider: Error loading user data: [error details]
Failed to load user data: [error details]
```

### Reload Scenario:

```
AuthProvider: Attempting to create missing user document...
Creating user document for uid: [USER_UID]
User document created successfully
```

---

## Firebase Console Verification

After each test, verify in Firebase Console:

### 1. Check Firestore Database:

- Navigate to: Firebase Console → Firestore Database → `users` collection
- Verify user document exists
- Check required fields:
    - `uid` (string)
    - `email` (string)
    - `name` (string)
    - `role` (string: 'patient', 'doctor', or 'admin')
    - `isApproved` (boolean)
    - `settings` (map with defaults)
    - `createdAt` (timestamp)

### 2. Check Authentication:

- Navigate to: Firebase Console → Authentication → Users
- Verify user appears in the list
- Check that UID matches the Firestore document

---

## Automated Testing (Optional)

Run the test suite:

```bash
flutter test
```

For integration tests (if available):

```bash
flutter test integration_test
```

---

## Common Issues and Solutions

### Issue 1: "Failed to load profile" persists after retry

**Solution**:

1. Check network connection
2. Verify Firebase project is active
3. Check Firebase Console for any service disruptions
4. Try signing out and logging in again

### Issue 2: User document not created automatically

**Troubleshooting**:

1. Check console logs for errors
2. Verify Firestore permissions in Firebase Console
3. Check if Firebase initialization succeeded
4. Verify `ensureUserDocumentExists()` is being called

### Issue 3: Profile loads but data is incomplete

**Solution**:

1. This is expected for new users
2. Use the Edit Profile screen to complete information
3. Verify that optional fields display "Not set" rather than errors

---

## Performance Testing

### Profile Loading Time:

- **Target**: Profile should load within 2-3 seconds on good network
- **Measure**: Time from navigation to full profile display
- **Tool**: Use Flutter DevTools timeline

### Network Efficiency:

- Profile should load with minimal Firestore reads
- First load: 1 document read
- Subsequent loads: Should use cache when possible

---

## Security Testing

### Test Invalid Permissions:

1. Logout of the app
2. Try to access profile (should redirect to login)
3. Verify no data is displayed when not authenticated

### Test User Data Isolation:

1. Login as User A
2. Note the profile data
3. Logout and login as User B
4. Verify User B cannot see User A's data

---

## Regression Testing

After deploying the fix, verify these existing features still work:

- ✅ User registration
- ✅ User login/logout
- ✅ Profile editing
- ✅ Settings changes
- ✅ Password reset
- ✅ Role-based navigation
- ✅ Emergency contacts management
- ✅ Medical conditions tracking

---

## Reporting Issues

If you encounter issues during testing, collect:

1. **Device Information**: OS version, device model
2. **App Version**: Check pubspec.yaml
3. **Steps to Reproduce**: Detailed steps
4. **Expected Result**: What should happen
5. **Actual Result**: What actually happened
6. **Console Logs**: Relevant error messages
7. **Screenshots**: Visual evidence of the issue
8. **Firebase Data**: User UID, document status

Submit issues with tag: `profile-loading-issue`

---

## Test Results Template

```
## Test Execution Summary

**Date**: [Date]
**Tester**: [Name]
**Device**: [Device/Emulator Info]
**App Version**: [Version]

### Scenario Results:
- [ ] Scenario 1: Normal User Flow - PASS/FAIL
- [ ] Scenario 2: Missing Firestore Document - PASS/FAIL
- [ ] Scenario 3: Network Error Handling - PASS/FAIL
- [ ] Scenario 4: Sign Out and Re-login - PASS/FAIL
- [ ] Scenario 5: Error State Recovery - PASS/FAIL
- [ ] Scenario 6: Concurrent User Sessions - PASS/FAIL
- [ ] Scenario 7: Doctor Account - PASS/FAIL
- [ ] Scenario 8: Profile Edit and Reload - PASS/FAIL

### Notes:
[Any additional observations or issues]

### Overall Assessment:
[PASS/FAIL with justification]
```

---

## Success Criteria

The fix is considered successful if:

1. ✅ All 8 test scenarios pass
2. ✅ No app crashes during profile operations
3. ✅ Auto-recovery mechanism works in 100% of tested cases
4. ✅ Error messages are clear and actionable
5. ✅ Performance meets targets (< 3s load time)
6. ✅ No regression in existing features
7. ✅ Console logs confirm proper execution flow

---

## Next Steps After Testing

1. Document any edge cases discovered
2. Update user documentation if needed
3. Create ticket for any follow-up improvements
4. Monitor production metrics after deployment
5. Collect user feedback

---

## Questions or Issues?

For questions about this testing guide, contact the development team or refer to
`PROFILE_FIX_SUMMARY.md` for technical details about the implementation.
