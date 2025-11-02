class AppConstants {
  // App Info
  static const String appName = 'Health & Wellness';
  static const String appVersion = '1.0.0';

  // User Roles
  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';
  static const String roleAdmin = 'admin';

  // Health Thresholds - Blood Pressure
  static const int bpSystolicNormalMax = 139;
  static const int bpSystolicHighMin = 140;
  static const int bpSystolicVeryHighMin = 180;
  static const int bpSystolicLowMax = 89;

  static const int bpDiastolicNormalMax = 89;
  static const int bpDiastolicHighMin = 90;
  static const int bpDiastolicVeryHighMin = 120;
  static const int bpDiastolicLowMax = 59;

  // Health Thresholds - Blood Sugar
  static const int sugarHypoglycemiaMax = 69;
  static const int sugarNormalMax = 140;
  static const int sugarHighMin = 250;
  static const int sugarCriticalMin = 400;

  // Medicine
  static const int medicineLowStockDays = 3;
  static const int medicineReminderBeforeMinutes = 0;
  static const int medicineMissedReminderMinutes = 30;

  // Sleep
  static const int sleepRecommendedHours = 7;
  static const int sleepMinimumHours = 6;
  static const int sleepMaximumHours = 9;

  // Location
  static const int locationUpdateIntervalSeconds = 300; // 5 minutes
  static const int sosLocationExpiryHours = 24;

  // Notifications
  static const String notificationChannelId = 'health_wellness_channel';
  static const String notificationChannelName = 'Health Wellness Notifications';
  static const String notificationChannelDescription = 'Notifications for medicine reminders and health alerts';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String medicinesCollection = 'medicines';
  static const String medicineLogsCollection = 'logs';
  static const String healthReadingsCollection = 'healthReadings';
  static const String sleepRecordsCollection = 'sleepRecords';
  static const String sosHistoryCollection = 'sosHistory';
  static const String connectionsCollection = 'connections';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String doctorsCollection = 'doctors';
  static const String locationHistoryCollection = 'locationHistory';
  static const String doctorRequestsCollection = 'doctorRequests';

  // Medical Conditions
  static const List<String> medicalConditions = [
    'High Blood Pressure',
    'Diabetes Type 1',
    'Diabetes Type 2',
    'Heart Disease',
    'Asthma',
    'Arthritis',
    'Thyroid',
    'Kidney Disease',
    'Other',
  ];

  // Blood Groups
  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  // Medicine Frequencies
  static const List<String> medicineFrequencies = [
    'Once Daily',
    'Twice Daily',
    'Three Times Daily',
    'Four Times Daily',
    'Custom',
  ];

  // Blood Sugar Types
  static const List<String> bloodSugarTypes = [
    'Fasting',
    'Post-Prandial (PP)',
    'Random',
  ];

  // Measurement Contexts
  static const List<String> measurementContexts = [
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
    'Before Meal',
    'After Meal',
    'Exercise',
    'Stressed',
    'Relaxed',
  ];

  // Sleep Quality
  static const List<String> sleepQualityLabels = [
    'Very Poor',
    'Poor',
    'Fair',
    'Good',
    'Excellent',
  ];

  // Time Periods
  static const String periodDaily = 'Daily';
  static const String periodWeekly = 'Weekly';
  static const String periodMonthly = 'Monthly';
  static const String periodCustom = 'Custom';

  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
}
