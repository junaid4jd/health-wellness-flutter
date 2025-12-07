# Profile Loading Flow Diagram

## Before Fix (Original Flow)

```
User Opens App
    ↓
AuthProvider._init()
    ↓
getCurrentUserData()
    ↓
Firebase Auth User? ──NO──> currentUser = null
    ↓ YES                           ↓
Query Firestore               Profile Screen Shows Error
    ↓                              ↓
Document Exists? ──NO──> currentUser = null
    ↓ YES                          ↓
Load User Data              "Failed to load profile"
    ↓                              ↓
currentUser = UserModel      Retry Button (often fails)
    ↓                              ↓
Profile Loads             ❌ User stuck in error state
```

## After Fix (New Flow with Auto-Recovery)

```
User Opens App
    ↓
AuthProvider._init()
    ↓
getCurrentUserData()
    ↓
Firebase Auth User? ──NO──> currentUser = null
    |                              ↓
    | YES                   Not Authenticated
    ↓                              ↓
Query Firestore              Redirect to Login
    ↓
    ├─── Document Exists? ──YES──> Load User Data ──> currentUser = UserModel
    |                                                          ↓
    |                                                   ✅ Profile Loads
    |
    └─── Document Exists? ──NO──> Auto-Recovery Triggered
                                         ↓
                                   ensureUserDocumentExists()
                                         ↓
                                   Create Document with Defaults:
                                   - uid: from Firebase Auth
                                   - email: from Firebase Auth
                                   - name: from displayName or "User"
                                   - role: "patient"
                                   - isApproved: true
                                   - settings: UserSettings()
                                   - createdAt: now
                                         ↓
                                   Save to Firestore
                                         ↓
                                   Query Firestore Again
                                         ↓
                                   Load User Data
                                         ↓
                                   currentUser = UserModel
                                         ↓
                                   ✅ Profile Loads Successfully
```

## Profile Screen User Experience Flow

### Normal Flow (Happy Path):

```
User Navigates to Profile
    ↓
Check currentUser
    ↓
currentUser EXISTS
    ↓
Show Loading Indicator
    ↓
Fetch User Data
    ↓
✅ Display Profile Information:
   - Profile Picture
   - Name & Email
   - Role Badge
   - Personal Information
   - Medical Conditions
   - Emergency Contacts
   - Settings
   - Logout Button
```

### Error Flow with Recovery Options:

```
User Navigates to Profile
    ↓
Check currentUser
    ↓
currentUser is NULL
    ↓
Show Error UI:
┌─────────────────────────────────────┐
│   [Person Off Icon]                 │
│   Failed to load profile            │
│   [Detailed Error Message]          │
│                                     │
│   [Retry Button] ───────────┐      │
│   [Sign Out Button] ────┐   │      │
└─────────────────────────│───│──────┘
                          │   │
                          │   └─> Calls reloadUser()
                          │           ↓
                          │      Auto-Recovery Attempt
                          │           ↓
                          │      ├─ SUCCESS ──> Profile Loads
                          │      │
                          │      └─ FAIL ──> Error Message Updated
                          │
                          └────> Shows Confirmation Dialog
                                      ↓
                                 User Confirms
                                      ↓
                                 Sign Out
                                      ↓
                                 Redirect to Login
                                      ↓
                                 Fresh Login
                                      ↓
                                 ✅ Profile Loads
```

## Retry Mechanism Flow

```
User Taps "Retry" Button
    ↓
Call authProvider.reloadUser()
    ↓
Set isLoading = true
    ↓
Show Loading Indicator
    ↓
Call getCurrentUserData()
    ↓
    ├─── User Found? ──YES──> currentUser = UserModel
    |                              ↓
    |                         ✅ Profile Loads
    |
    └─── User Found? ──NO──> Check Firebase Auth User
                                   ↓
                              Auth User Exists?
                                   ↓
                              ├─ YES ──> ensureUserDocumentExists()
                              |              ↓
                              |         Create Document
                              |              ↓
                              |         Retry getCurrentUserData()
                              |              ↓
                              |         ✅ Profile Loads
                              |
                              └─ NO ──> Set Error Message
                                          ↓
                                    "Please try logging in again"
                                          ↓
                                    ❌ Show Error State
```

## Data Flow: Firebase Auth ↔ Firestore ↔ App

```
┌──────────────────┐
│  Firebase Auth   │  (User Authentication)
│  ┌────────────┐  │
│  │ User: abc  │  │
│  │ Email: ... │  │
│  │ UID: 123   │  │
│  └────────────┘  │
└────────┬─────────┘
         │
         │ (Authentication State)
         │
         ↓
┌──────────────────┐
│   Auth Service   │  (Our Code)
│                  │
│  getCurrentUser  │ ←── Reads Auth State
│        ↓         │
│  getCurrentUser  │
│   Data()         │
│        ↓         │
└────────┬─────────┘
         │
         │ (Query with UID)
         │
         ↓
┌──────────────────┐
│    Firestore     │  (User Profile Data)
│  ┌────────────┐  │
│  │ users/123  │  │ ←── Document ID = UID
│  │ {          │  │
│  │   uid: 123 │  │
│  │   name: .. │  │
│  │   role: .. │  │
│  │   ...      │  │
│  │ }          │  │
│  └────────────┘  │
└────────┬─────────┘
         │
         │ (User Document)
         │
         ↓
┌──────────────────┐
│  AuthProvider    │  (State Management)
│                  │
│  currentUser     │ ←── Stores UserModel
│        ↓         │
│   notifyListeners│
│        ↓         │
└────────┬─────────┘
         │
         │ (State Update)
         │
         ↓
┌──────────────────┐
│  Profile Screen  │  (UI)
│                  │
│  context.watch   │ ←── Listens to State
│        ↓         │
│  Build UI with   │
│  User Data       │
└──────────────────┘
```

## Auto-Recovery Decision Tree

```
Firebase Auth User Exists?
    │
    ├─ NO ──> Not Authenticated
    │           ↓
    │      Redirect to Login
    │
    └─ YES ──> Firestore Document Exists?
                 │
                 ├─ YES ──> Document Valid?
                 │            │
                 │            ├─ YES ──> ✅ Load Profile
                 │            │
                 │            └─ NO ──> Document Corrupted
                 │                        ↓
                 │                   Log Error + Manual Fix
                 │
                 └─ NO ──> 🔧 AUTO-RECOVERY
                              │
                              ↓
                         Create Document
                              │
                              ├─ SUCCESS ──> ✅ Load Profile
                              │
                              └─ FAIL ──> Network Error?
                                            │
                                            ├─ YES ──> Show Retry Option
                                            │
                                            └─ NO ──> Permission Error
                                                        ↓
                                                   Check Firebase Rules
```

## Error Handling Decision Flow

```
Error Occurs During Profile Load
    │
    ├─── Network Error? ──YES──> Show: "Network error. Please check connection."
    │                                  ↓
    │                             Offer: [Retry Button]
    │
    ├─── Auth Error? ──YES──> Show: "Authentication issue."
    │                               ↓
    │                          Offer: [Sign Out & Re-login]
    │
    ├─── Missing Document? ──YES──> 🔧 Auto-Recovery
    │                                    ↓
    │                               Create Document
    │                                    ↓
    │                               Retry Load
    │
    └─── Unknown Error? ──YES──> Show: Detailed Error Message
                                       ↓
                                  Offer: [Retry] and [Sign Out]
                                       ↓
                                  Log to Console for Debugging
```

## State Transitions

```
┌─────────────────┐
│   Initial       │
│   State         │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│   Loading       │◄─────────┐
│   (isLoading=   │          │
│    true)        │          │
└────────┬────────┘          │
         │                   │
         ├── SUCCESS         │ RETRY
         │                   │
         ↓                   │
┌─────────────────┐          │
│   Loaded        │          │
│   (currentUser  │          │
│    != null)     │          │
│                 │          │
│   ✅ Profile    │          │
│   Displayed     │          │
└─────────────────┘          │
                             │
         ├── FAILURE         │
         │                   │
         ↓                   │
┌─────────────────┐          │
│   Error State   │──────────┘
│   (currentUser  │
│    == null)     │
│                 │
│   ❌ Error UI   │
│   with Options  │
└────────┬────────┘
         │
         ├── SIGN OUT
         │
         ↓
┌─────────────────┐
│  Not Auth       │
│  (Redirect to   │
│   Login)        │
└─────────────────┘
```

## Timeline of Events (Typical Successful Auto-Recovery)

```
Time    Event                                   Component
────────────────────────────────────────────────────────────────
0ms     App launched                           main.dart
        │
50ms    ├─> Firebase initialized               main.dart
        │
100ms   ├─> AuthProvider created               main.dart
        │   └─> _init() called                 AuthProvider
        │
150ms   ├─> getCurrentUserData() called       AuthService
        │   └─> Query Firebase Auth            Firebase
        │
200ms   ├─> Firebase Auth User found          Firebase
        │   └─> Query Firestore                Firestore
        │
250ms   ├─> Document NOT found                Firestore
        │   └─> Auto-recovery triggered        AuthProvider
        │
300ms   ├─> ensureUserDocumentExists()        AuthService
        │   └─> Create document                Firestore
        │
400ms   ├─> Document created                  Firestore
        │   └─> Query Firestore again          Firestore
        │
450ms   ├─> Document found                    Firestore
        │   └─> Parse UserModel                AuthService
        │
500ms   ├─> currentUser set                   AuthProvider
        │   └─> notifyListeners()              AuthProvider
        │
550ms   ├─> UI updates                        ProfileScreen
        │   └─> ✅ Profile displayed           UI
        │
────────────────────────────────────────────────────────────────
Total: ~550ms (typical with good network)
```

## Key Benefits Visualization

```
┌─────────────────────────────────────────────────────────┐
│                                                         │
│  BEFORE FIX                    AFTER FIX               │
│                                                         │
│  ┌──────────────┐             ┌──────────────┐        │
│  │ Error Occurs │             │ Error Occurs │        │
│  └──────┬───────┘             └──────┬───────┘        │
│         │                            │                 │
│         ↓                            ↓                 │
│  ❌ User Stuck              🔧 Auto-Recovery          │
│         │                            │                 │
│         ↓                            ↓                 │
│  Manual Restart           ✅ Automatic Fix            │
│    Required                   Seamless                │
│         │                            │                 │
│         ↓                            ↓                 │
│  Poor UX                      Great UX                │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## Legend

```
✅  Success State
❌  Error State
🔧  Auto-Recovery Mechanism
──> Flow Direction
├── Conditional Branch
│   Continuation
↓   Next Step
```

---

This flow diagram provides a visual understanding of how the profile loading mechanism works, how
errors are handled, and how the auto-recovery process seamlessly fixes issues without user
intervention.
