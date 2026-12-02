class AppConfig {
  // Paste the ID between /d/ and /edit in your Google Sheets URL.
  // Leave empty until your own spreadsheet has been created.
  static const String spreadsheetId = '1p0oeLPTb6rCoKP3jhQuwLESZU1txCqzGxr6m-e_dYzA';
  static const String sheetName = 'Cards';
  static const String driveFolderName = 'KT-Wallet';
  static const String oauthServerClientId = '40371829275-5j7el7j5avkbaoflkhh5atbr853chko6.apps.googleusercontent.com';
  static const String packageName = 'com.ktwallet.app';

  static const List<String> scopes = [
    'https://www.googleapis.com/auth/drive.file',
    'https://www.googleapis.com/auth/spreadsheets',
  ];
}
