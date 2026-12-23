// خدمة النسخ الاحتياطي على Google Drive
import 'dart:convert';
import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/index.dart';
import '../utils/constants.dart';

class GoogleDriveBackupService {
  static final GoogleDriveBackupService _instance = 
      GoogleDriveBackupService._internal();
  factory GoogleDriveBackupService() => _instance;
  GoogleDriveBackupService._internal();

  final _secureStorage = const FlutterSecureStorage();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: AppConstants.googleDriveScopes,
  );
  
  auth.AuthClient? _authClient;
  drive.DriveApi? _driveApi;
  String? _folderId;

  // تهيئة الخدمة
  Future<bool> initialize() async {
    try {
      final token = await _secureStorage.read(key: AppConstants.keyGoogleDriveToken);
      if (token != null) {
        await _restoreAuthClient(token);
        return true;
      }
      return false;
    } catch (e) {
      print('Error initializing Google Drive: $e');
      return false;
    }
  }

  // استعادة عميل المصادقة
  Future<void> _restoreAuthClient(String token) async {
    final credentials = auth.AccessCredentials(
      auth.AccessToken('Bearer', token, DateTime.now().add(const Duration(hours: 1))),
      null,
      AppConstants.googleDriveScopes,
    );
    
    _authClient = auth.authClientViaCredentials(credentials);
    _driveApi = drive.DriveApi(_authClient!);
    await _ensureFolderExists();
  }

  // تسجيل الدخول
  Future<bool> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return false;
      
      final authHeaders = await account.authHeaders;
      final accessToken = authHeaders?['authorization']?.replaceFirst('Bearer ', '');
      
      if (accessToken != null) {
        await _secureStorage.write(
          key: AppConstants.keyGoogleDriveToken,
          value: accessToken,
        );
        await _restoreAuthClient(accessToken);
        return true;
      }
      return false;
    } catch (e) {
      print('Error signing in to Google Drive: $e');
      return false;
    }
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _secureStorage.delete(key: AppConstants.keyGoogleDriveToken);
    _authClient = null;
    _driveApi = null;
    _folderId = null;
  }

  // التحقق من حالة تسجيل الدخول
  Future<bool> isSignedIn() async {
    final token = await _secureStorage.read(key: AppConstants.keyGoogleDriveToken);
    return token != null && _driveApi != null;
  }

  // التأكد من وجود مجلد النسخ الاحتياطي
  Future<void> _ensureFolderExists() async {
    if (_driveApi == null) return;
    
    try {
      final fileList = await _driveApi!.files.list(
        q: "name='${AppConstants.googleDriveFolderName}' and mimeType='application/vnd.google-apps.folder' and trashed=false",
        spaces: 'drive',
        fields: 'files(id, name)',
      );
      
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        _folderId = fileList.files!.first.id;
      } else {
        // إنشاء المجلد
        final folder = drive.File()
          ..name = AppConstants.googleDriveFolderName
          ..mimeType = 'application/vnd.google-apps.folder';
        
        final created = await _driveApi!.files.create(folder);
        _folderId = created.id;
      }
    } catch (e) {
      print('Error ensuring folder exists: $e');
    }
  }

  // رفع ملف نسخة احتياطية
  Future<bool> uploadBackup(BackupData backupData, {String? customFileName}) async {
    if (_driveApi == null || _folderId == null) {
      await _ensureFolderExists();
      if (_driveApi == null || _folderId == null) return false;
    }
    
    try {
      final jsonString = const JsonEncoder.withIndent('  ').convert(backupData.toJson());
      final bytes = utf8.encode(jsonString);
      
      final fileName = customFileName ?? 
          'backup_${DateTime.now().toIso8601String().replaceAll(':', '-')}.json';
      
      final file = drive.File()
        ..name = fileName
        ..parents = [_folderId!]
        ..mimeType = 'application/json';
      
      final media = drive.Media(
        Stream.value(bytes),
        bytes.length,
      );
      
      await _driveApi!.files.create(file, uploadMedia: media);
      return true;
    } catch (e) {
      print('Error uploading backup: $e');
      return false;
    }
  }

  // تحميل أحدث نسخة احتياطية
  Future<BackupData?> downloadLatestBackup() async {
    if (_driveApi == null || _folderId == null) {
      await _ensureFolderExists();
      if (_driveApi == null || _folderId == null) return null;
    }
    
    try {
      final fileList = await _driveApi!.files.list(
        q: "'$_folderId' in parents and name contains 'backup_' and trashed=false",
        spaces: 'drive',
        orderBy: 'createdTime desc',
        fields: 'files(id, name, createdTime)',
        pageSize: 1,
      );
      
      if (fileList.files == null || fileList.files!.isEmpty) {
        return null;
      }
      
      final latestFile = fileList.files!.first;
      final fileId = latestFile.id!;
      
      // تحميل محتوى الملف
      final media = await _driveApi!.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as http.Response;
      
      if (media.statusCode == 200) {
        final jsonString = utf8.decode(media.bodyBytes);
        final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
        return BackupData.fromJson(jsonMap);
      }
      
      return null;
    } catch (e) {
      print('Error downloading backup: $e');
      return null;
    }
  }

  // الحصول على قائمة النسخ الاحتياطية
  Future<List<DriveBackupInfo>> listBackups() async {
    if (_driveApi == null || _folderId == null) {
      await _ensureFolderExists();
      if (_driveApi == null || _folderId == null) return [];
    }
    
    try {
      final fileList = await _driveApi!.files.list(
        q: "'$_folderId' in parents and name contains 'backup_' and trashed=false",
        spaces: 'drive',
        orderBy: 'createdTime desc',
        fields: 'files(id, name, createdTime, size)',
        pageSize: 50,
      );
      
      if (fileList.files == null) return [];
      
      return fileList.files!.map((file) => DriveBackupInfo(
        id: file.id!,
        name: file.name!,
        createdTime: DateTime.parse(file.createdTime!),
        size: int.tryParse(file.size ?? '0') ?? 0,
      )).toList();
    } catch (e) {
      print('Error listing backups: $e');
      return [];
    }
  }

  // تحميل نسخة احتياطية محددة
  Future<BackupData?> downloadBackup(String fileId) async {
    if (_driveApi == null) return null;
    
    try {
      final media = await _driveApi!.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as http.Response;
      
      if (media.statusCode == 200) {
        final jsonString = utf8.decode(media.bodyBytes);
        final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
        return BackupData.fromJson(jsonMap);
      }
      
      return null;
    } catch (e) {
      print('Error downloading backup: $e');
      return null;
    }
  }

  // حذف نسخة احتياطية
  Future<bool> deleteBackup(String fileId) async {
    if (_driveApi == null) return false;
    
    try {
      await _driveApi!.files.delete(fileId);
      return true;
    } catch (e) {
      print('Error deleting backup: $e');
      return false;
    }
  }

  // حفظ نسخة احتياطية محلياً
  Future<File?> saveBackupLocally(BackupData backupData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      final fileName = 'backup_${DateTime.now().toIso8601String().replaceAll(':', '-')}.json';
      final file = File('${backupDir.path}/$fileName');
      
      final jsonString = const JsonEncoder.withIndent('  ').convert(backupData.toJson());
      await file.writeAsString(jsonString);
      
      return file;
    } catch (e) {
      print('Error saving backup locally: $e');
      return null;
    }
  }

  // تحميل نسخة احتياطية من ملف محلي
  Future<BackupData?> loadBackupFromFile(File file) async {
    try {
      final jsonString = await file.readAsString();
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return BackupData.fromJson(jsonMap);
    } catch (e) {
      print('Error loading backup from file: $e');
      return null;
    }
  }

  // الحصول على ملفات النسخ الاحتياطية المحلية
  Future<List<File>> getLocalBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      if (!await backupDir.exists()) return [];
      
      final files = backupDir.listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList();
      
      // ترتيب حسب التاريخ (الأحدث أولاً)
      files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      return files;
    } catch (e) {
      print('Error getting local backups: $e');
      return [];
    }
  }
}

// نموذج معلومات النسخة الاحتياطية على الدرايف
class DriveBackupInfo {
  final String id;
  final String name;
  final DateTime createdTime;
  final int size;

  DriveBackupInfo({
    required this.id,
    required this.name,
    required this.createdTime,
    required this.size,
  });

  String getFormattedSize() {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String getFormattedDate({String locale = 'ar'}) {
    // يمكن استخدام intl للتنسيق
    return '${createdTime.year}/${createdTime.month.toString().padLeft(2, '0')}/${createdTime.day.toString().padLeft(2, '0')} ${createdTime.hour.toString().padLeft(2, '0')}:${createdTime.minute.toString().padLeft(2, '0')}';
  }
}