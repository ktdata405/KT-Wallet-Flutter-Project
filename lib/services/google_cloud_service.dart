import 'dart:convert';
import 'dart:io';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/wallet_card.dart';
import 'google_auth_service.dart';

class _AuthClient extends http.BaseClient {
  final String token;
  final http.Client _inner = http.Client();
  _AuthClient(this.token);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $token';
    return _inner.send(request);
  }
  @override
  void close() => _inner.close();
}

class GoogleCloudService {
  GoogleCloudService._();
  static final instance = GoogleCloudService._();
  String? _folderId;

  Future<_AuthClient> _client() async => _AuthClient(await GoogleAuthService.instance.accessToken());

  Future<String> _getFolder(drive.DriveApi api) async {
    if (_folderId != null) return _folderId!;
    final q = "name='${AppConfig.driveFolderName}' and mimeType='application/vnd.google-apps.folder' and trashed=false";
    final found = await api.files.list(q: q, $fields: 'files(id,name)');
    if (found.files?.isNotEmpty == true) return _folderId = found.files!.first.id!;
    final folder = await api.files.create(drive.File()
      ..name = AppConfig.driveFolderName
      ..mimeType = 'application/vnd.google-apps.folder');
    return _folderId = folder.id!;
  }

  Future<String?> uploadPhoto(String? path, String label) async {
    if (path == null || path.isEmpty) return null;
    final client = await _client();
    try {
      final api = drive.DriveApi(client);
      final folderId = await _getFolder(api);
      final file = File(path);
      if (!await file.exists()) return null;
      final metadata = drive.File()
        ..name = '${DateTime.now().millisecondsSinceEpoch}_$label${_extension(path)}'
        ..parents = [folderId];
      final uploaded = await api.files.create(
        metadata,
        uploadMedia: drive.Media(file.openRead(), await file.length()),
      );
      return uploaded.id;
    } finally { client.close(); }
  }

  String _extension(String path) {
    final i = path.lastIndexOf('.');
    return i < 0 ? '.jpg' : path.substring(i);
  }

  Future<void> ensureHeader() async {
    if (AppConfig.spreadsheetId.isEmpty) throw Exception('Set spreadsheetId in app_config.dart first.');
    final client = await _client();
    try {
      final api = sheets.SheetsApi(client);
      final range = '${AppConfig.sheetName}!A1:M1';
      final existing = await api.spreadsheets.values.get(AppConfig.spreadsheetId, range);
      if (existing.values == null || existing.values!.isEmpty) {
        await api.spreadsheets.values.update(
          sheets.ValueRange(values: [[
            'id','title','category','holderName','idNumber','issueDate','expiryDate',
            'notes','frontDriveFileId','backDriveFileId','favorite','createdAt','updatedAt'
          ]]),
          AppConfig.spreadsheetId, range,
          valueInputOption: 'RAW',
        );
      }
    } finally { client.close(); }
  }

  Future<void> upsertCard(WalletCard card) async {
    if (AppConfig.spreadsheetId.isEmpty) throw Exception('Set spreadsheetId in app_config.dart first.');
    final client = await _client();
    try {
      final api = sheets.SheetsApi(client);
      final range = '${AppConfig.sheetName}!A:M';
      final data = await api.spreadsheets.values.get(AppConfig.spreadsheetId, range);
      final rows = data.values ?? [];
      int? rowNumber;
      for (var i = 1; i < rows.length; i++) {
        if (rows[i].isNotEmpty && rows[i][0].toString() == card.id) { rowNumber = i + 1; break; }
      }
      final target = rowNumber == null ? '${AppConfig.sheetName}!A:M' : '${AppConfig.sheetName}!A$rowNumber:M$rowNumber';
      final body = sheets.ValueRange(values: [card.toSheetRow()]);
      if (rowNumber == null) {
        await api.spreadsheets.values.append(body, AppConfig.spreadsheetId, target, valueInputOption: 'RAW');
      } else {
        await api.spreadsheets.values.update(body, AppConfig.spreadsheetId, target, valueInputOption: 'RAW');
      }
    } finally { client.close(); }
  }

  Future<void> deleteCard(String id) async {
    if (AppConfig.spreadsheetId.isEmpty) return;
    final client = await _client();
    try {
      final api = sheets.SheetsApi(client);
      final data = await api.spreadsheets.values.get(AppConfig.spreadsheetId, '${AppConfig.sheetName}!A:A');
      final rows = data.values ?? [];
      for (var i = 1; i < rows.length; i++) {
        if (rows[i].isNotEmpty && rows[i][0].toString() == id) {
          // Sheets values API cannot delete a row. Blank the row's cells instead.
          await api.spreadsheets.values.clear(
            sheets.ClearValuesRequest(), AppConfig.spreadsheetId,
            '${AppConfig.sheetName}!A${i + 1}:M${i + 1}');
          break;
        }
      }
    } finally { client.close(); }
  }
}
