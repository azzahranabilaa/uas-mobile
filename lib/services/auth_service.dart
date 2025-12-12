import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// ✅ ULTRA FIXED: Force commit to browser localStorage!
class AuthService {
  static const String _keyUsers = 'flutter.mysoul_users';
  static const String _keyCurrentUser = 'flutter.mysoul_current_user';
  static const String _keyIsLoggedIn = 'flutter.mysoul_is_logged_in';
  static const String _keyIsGuest = 'flutter.mysoul_is_guest';
  static const String _keyFirstTime = 'flutter.mysoul_is_first_time';

  /// ✅ FORCE COMMIT - Save dengan delay untuk ensure persistence
  static Future<void> _forceSave() async {
    await Future.delayed(const Duration(milliseconds: 100));
    final prefs = await SharedPreferences.getInstance();
    // Force reload to ensure data is committed
    await prefs.reload();
  }

  // ==================== REGISTER ====================
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      print('\n🔵 ===== REGISTER START =====');
      
      // Validasi input
      if (name.trim().isEmpty) {
        return {'success': false, 'message': 'Nama tidak boleh kosong!'};
      }
      if (email.trim().isEmpty) {
        return {'success': false, 'message': 'Email tidak boleh kosong!'};
      }
      if (!_isValidEmail(email)) {
        return {'success': false, 'message': 'Format email tidak valid!'};
      }
      if (password.length < 6) {
        return {'success': false, 'message': 'Password minimal 6 karakter!'};
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.reload(); // ✅ Force reload first
      
      // Load existing users
      List<UserModel> users = await _getAllUsers();
      print('📋 Current users count: ${users.length}');
      
      // Cek apakah email sudah terdaftar
      bool emailExists = users.any(
        (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      );
      
      if (emailExists) {
        print('❌ Email already exists: $email');
        return {
          'success': false,
          'message': 'Email sudah terdaftar! Silakan login atau gunakan email lain.',
        };
      }
      
      // Buat user baru
      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: password,
        createdAt: DateTime.now(),
      );
      
      print('✅ New user created: ${newUser.email}');
      
      // Simpan ke daftar users
      users.add(newUser);
      final userJsonList = users.map((u) => json.encode(u.toJson())).toList();
      
      // ✅ SAVE MULTIPLE TIMES untuk ensure persistence
      await prefs.setStringList(_keyUsers, userJsonList);
      await _forceSave();
      await prefs.setStringList(_keyUsers, userJsonList); // Save again
      print('✅ Users list saved (${users.length} users)');
      
      // Set sebagai user aktif
      final userJson = json.encode(newUser.toJson());
      await prefs.setString(_keyCurrentUser, userJson);
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setBool(_keyIsGuest, false);
      await prefs.setBool(_keyFirstTime, false);
      
      // ✅ FORCE COMMIT
      await _forceSave();
      
      // Double save untuk ensure
      await prefs.setString(_keyCurrentUser, userJson);
      await prefs.setBool(_keyIsLoggedIn, true);
      
      print('✅ Current user saved');
      print('✅ is_logged_in = true');
      
      // ✅ VERIFY DATA TERSIMPAN dengan reload
      await prefs.reload();
      final savedUsers = prefs.getStringList(_keyUsers);
      final savedLogin = prefs.getBool(_keyIsLoggedIn);
      final savedUser = prefs.getString(_keyCurrentUser);
      
      print('🔍 VERIFY AFTER RELOAD:');
      print('   Users count: ${savedUsers?.length ?? 0}');
      print('   is_logged_in: $savedLogin');
      print('   current_user exists: ${savedUser != null}');
      
      if (savedUsers == null || savedUsers.isEmpty) {
        print('⚠️ WARNING: Users not saved properly!');
        return {
          'success': false,
          'message': 'Gagal menyimpan data. Browser mungkin block localStorage.',
        };
      }
      
      print('🔵 ===== REGISTER SUCCESS =====\n');
      
      return {
        'success': true,
        'message': '✅ Registrasi berhasil! Selamat datang, ${newUser.name}!',
        'user': newUser,
      };
    } catch (e, stackTrace) {
      print('❌ REGISTER ERROR: $e');
      print('❌ Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Terjadi kesalahan sistem: ${e.toString()}',
        'error': e.toString(),
      };
    }
  }

  // ==================== LOGIN ====================
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('\n🔵 ===== LOGIN START =====');
      
      // Validasi input
      if (email.trim().isEmpty) {
        return {'success': false, 'message': 'Email tidak boleh kosong!'};
      }
      if (password.isEmpty) {
        return {'success': false, 'message': 'Password tidak boleh kosong!'};
      }

      // ✅ FORCE RELOAD sebelum cek users
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      print('✅ SharedPreferences reloaded');

      List<UserModel> users = await _getAllUsers();
      print('📋 Checking ${users.length} registered users');
      
      // Debug: Print semua email yang terdaftar
      if (users.isEmpty) {
        print('⚠️ NO USERS FOUND IN STORAGE!');
        print('⚠️ Browser mungkin block localStorage atau data hilang');
      } else {
        print('📋 Registered emails:');
        for (var user in users) {
          print('   - ${user.email}');
        }
      }
      
      // Cari user berdasarkan email
      UserModel? foundUser;
      for (var user in users) {
        if (user.email.toLowerCase() == email.trim().toLowerCase()) {
          foundUser = user;
          break;
        }
      }
      
      // Email tidak ditemukan
      if (foundUser == null) {
        print('❌ Email not found: $email');
        print('❌ Total users in storage: ${users.length}');
        return {
          'success': false,
          'message': '❌ Email belum terdaftar!\n\nTotal user di database: ${users.length}\nSilakan daftar terlebih dahulu.',
        };
      }
      
      print('✅ User found: ${foundUser.email}');
      
      // Password salah
      if (foundUser.password != password) {
        print('❌ Wrong password for: ${foundUser.email}');
        return {
          'success': false,
          'message': '❌ Password salah!\nPeriksa kembali password Anda.',
        };
      }
      
      print('✅ Password correct');
      
      // Login berhasil - simpan session
      final userJson = json.encode(foundUser.toJson());
      await prefs.setString(_keyCurrentUser, userJson);
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setBool(_keyIsGuest, false);
      await prefs.setBool(_keyFirstTime, false);
      
      // ✅ FORCE COMMIT
      await _forceSave();
      
      // Double save
      await prefs.setString(_keyCurrentUser, userJson);
      await prefs.setBool(_keyIsLoggedIn, true);
      
      // VERIFY
      await prefs.reload();
      final savedLogin = prefs.getBool(_keyIsLoggedIn);
      print('✅ Session saved');
      print('🔍 VERIFY: is_logged_in: $savedLogin');
      
      print('🔵 ===== LOGIN SUCCESS =====\n');
      
      return {
        'success': true,
        'message': '✅ Login berhasil!\nSelamat datang kembali, ${foundUser.name}!',
        'user': foundUser,
      };
    } catch (e, stackTrace) {
      print('❌ LOGIN ERROR: $e');
      print('❌ Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
        'error': e.toString(),
      };
    }
  }

  // ==================== LOGOUT ====================
  static Future<void> logout() async {
    try {
      print('\n🔵 ===== LOGOUT START =====');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyCurrentUser);
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.setBool(_keyIsGuest, false);
      await _forceSave();
      print('✅ LOGOUT SUCCESS');
      print('🔵 ===== LOGOUT END =====\n');
    } catch (e) {
      print('❌ LOGOUT ERROR: $e');
    }
  }

  // ==================== GUEST MODE ====================
  static Future<void> continueAsGuest() async {
    try {
      print('\n🔵 ===== GUEST MODE START =====');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsGuest, true);
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.setBool(_keyFirstTime, false);
      await _forceSave();
      print('✅ GUEST MODE ACTIVATED');
      print('🔵 ===== GUEST MODE END =====\n');
    } catch (e) {
      print('❌ GUEST MODE ERROR: $e');
    }
  }

  // ==================== STATUS CHECKS ====================
  
  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload(); // ✅ Always reload before check
      final value = prefs.getBool(_keyIsLoggedIn) ?? false;
      print('🔍 isLoggedIn: $value');
      return value;
    } catch (e) {
      print('❌ isLoggedIn ERROR: $e');
      return false;
    }
  }

  static Future<bool> isGuest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final value = prefs.getBool(_keyIsGuest) ?? false;
      print('🔍 isGuest: $value');
      return value;
    } catch (e) {
      print('❌ isGuest ERROR: $e');
      return false;
    }
  }

  static Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final userJson = prefs.getString(_keyCurrentUser);
      if (userJson != null && userJson.isNotEmpty) {
        final user = UserModel.fromJson(json.decode(userJson));
        print('🔍 getCurrentUser: ${user.email}');
        return user;
      }
      print('🔍 getCurrentUser: null');
      return null;
    } catch (e) {
      print('❌ getCurrentUser ERROR: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> getUserData() async {
    try {
      final user = await getCurrentUser();
      if (user != null) {
        return {'username': user.name, 'email': user.email};
      }
      return {'username': 'User', 'email': 'user@mysoul.com'};
    } catch (e) {
      return {'username': 'User', 'email': 'user@mysoul.com'};
    }
  }

  static Future<bool> isFirstTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return prefs.getBool(_keyFirstTime) ?? true;
    } catch (e) {
      return true;
    }
  }

  static Future<void> setNotFirstTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyFirstTime, false);
      await _forceSave();
    } catch (e) {
      print('❌ setNotFirstTime ERROR: $e');
    }
  }

  static Future<bool> hasAccessedApp() async {
    try {
      final loggedIn = await isLoggedIn();
      final guest = await isGuest();
      return loggedIn || guest;
    } catch (e) {
      return false;
    }
  }

  static Future<String> getInitialRoute() async {
    try {
      print('\n🔵 ===== GET INITIAL ROUTE =====');
      
      final isLoggedIn = await AuthService.isLoggedIn();
      print('🔍 isLoggedIn: $isLoggedIn');
      
      if (isLoggedIn) {
        print('➡️ Route: main');
        print('🔵 ===== ROUTE END =====\n');
        return 'main';
      }

      final isGuest = await AuthService.isGuest();
      print('🔍 isGuest: $isGuest');
      
      if (isGuest) {
        print('➡️ Route: main (guest)');
        print('🔵 ===== ROUTE END =====\n');
        return 'main';
      }

      print('➡️ Route: login');
      print('🔵 ===== ROUTE END =====\n');
      return 'login';
    } catch (e) {
      print('❌ getInitialRoute ERROR: $e');
      return 'login';
    }
  }

  // ==================== PRIVATE HELPER ====================
  
  static Future<List<UserModel>> _getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload(); // ✅ Always reload
      
      final usersJson = prefs.getStringList(_keyUsers);
      
      if (usersJson == null || usersJson.isEmpty) {
        print('📋 No users found in storage');
        return [];
      }
      
      final users = usersJson
          .map((s) => UserModel.fromJson(json.decode(s)))
          .toList();
      
      print('📋 Retrieved ${users.length} users from storage');
      return users;
    } catch (e, stackTrace) {
      print('❌ _getAllUsers ERROR: $e');
      print('❌ Stack trace: $stackTrace');
      return [];
    }
  }

  static bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email.trim());
  }

  // ==================== DEBUG HELPER ====================
  
  static Future<void> debugPrintAllUsers() async {
    try {
      print('\n🔍 ===== DEBUG: ALL USERS =====');
      final users = await _getAllUsers();
      print('Total registered users: ${users.length}');
      
      if (users.isEmpty) {
        print('⚠️ NO USERS REGISTERED YET');
      } else {
        for (var i = 0; i < users.length; i++) {
          print('${i + 1}. ${users[i].name} <${users[i].email}>');
        }
      }
      
      print('🔍 ===== END DEBUG =====\n');
    } catch (e) {
      print('❌ debugPrintAllUsers ERROR: $e');
    }
  }

  static Future<void> debugPrintAllKeys() async {
    try {
      print('\n🔍 ===== DEBUG: ALL STORAGE KEYS =====');
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final keys = prefs.getKeys();
      
      print('Total keys: ${keys.length}');
      for (var key in keys) {
        if (key.contains('mysoul')) {
          final value = prefs.get(key);
          print('$key:');
          print('  Type: ${value.runtimeType}');
          
          if (value is String && value.length > 100) {
            print('  Value: ${value.substring(0, 100)}...');
          } else {
            print('  Value: $value');
          }
        }
      }
      
      print('🔍 ===== END DEBUG =====\n');
    } catch (e) {
      print('❌ debugPrintAllKeys ERROR: $e');
    }
  }

  static Future<void> clearAllData() async {
    try {
      print('\n⚠️ ===== CLEARING ALL DATA =====');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyUsers);
      await prefs.remove(_keyCurrentUser);
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyIsGuest);
      await prefs.remove(_keyFirstTime);
      await _forceSave();
      print('✅ All auth data cleared!');
      print('⚠️ ===== CLEAR COMPLETE =====\n');
    } catch (e) {
      print('❌ clearAllData ERROR: $e');
    }
  }
}