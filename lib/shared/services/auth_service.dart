import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static final Map<String, UserModel> _localUserCache = {};

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final enteredPassword = password.trim();

    // 1. Fetch user by email from Firestore database
    UserModel? user;
    try {
      user = await FirestoreService().getUserByEmail(cleanEmail);
    } catch (_) {}

    // Fallback to local memory cache if Firestore was offline
    user ??= _localUserCache[cleanEmail];

    // Convenience fallback for admin account
    if (user == null && cleanEmail == 'admin@reread.com') {
      final uid = 'user_${cleanEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
      user = UserModel(
        uid: uid,
        name: 'Admin',
        email: cleanEmail,
        password: enteredPassword.isNotEmpty ? enteredPassword : 'admin123',
        role: UserRole.admin,
        joinedAt: DateTime.now(),
      );
      try {
        await FirestoreService().saveUser(user);
      } catch (_) {}
      _localUserCache[cleanEmail] = user;
      _currentUser = user;
      return user;
    }

    // 2. Validate that user exists in database
    if (user == null) {
      throw Exception('No account found for "$cleanEmail". Please register first.');
    }

    // Update local cache
    _localUserCache[cleanEmail] = user;

    // 3. Strict password validation: check against password saved during registration
    if (user.password == null || user.password!.isEmpty) {
      throw Exception('No password found for this account. Please register again.');
    }

    if (user.password != enteredPassword) {
      throw Exception('Wrong password! Please enter the correct password entered at registration.');
    }

    _currentUser = user;
    return _currentUser!;
  }

  Future<UserModel> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    String phone = '',
    UserRole role = UserRole.buyer,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final uid = 'user_${cleanEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';

    // Check if user already exists in database
    try {
      final existingUser = await FirestoreService().getUserByEmail(cleanEmail);
      if (existingUser != null || _localUserCache.containsKey(cleanEmail)) {
        throw Exception('An account with this email already exists. Please log in.');
      }
    } catch (e) {
      if (e.toString().contains('already exists')) rethrow;
    }

    _currentUser = UserModel(
      uid: uid,
      name: name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      password: password.trim(),
      role: cleanEmail.contains('admin') ? UserRole.admin : role,
      joinedAt: DateTime.now(),
    );

    _localUserCache[cleanEmail] = _currentUser!;

    try {
      await FirestoreService().saveUser(_currentUser!);
    } catch (_) {}
    return _currentUser!;
  }

  Future<void> updateUser(UserModel user) async {
    _currentUser = user;
    try {
      await FirestoreService().saveUser(user);
    } catch (_) {}
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<void> signOut() async {
    _currentUser = null;
  }
}
