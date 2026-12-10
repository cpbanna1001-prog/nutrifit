import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/nutrition_record.dart';
import '../models/order.dart' as order_model;
import '../models/review.dart';
import '../models/user.dart';
import '../shared/widgets/order_status_popup.dart';
import 'mock_data.dart';

/// Firebase-backed app state shared by the whole app (user site + admin).
///
/// Firestore is the single source of truth.
class AppState extends ChangeNotifier {
  AppState._() {
    _listenFoods();
    _listenSettings();

    fb.FirebaseAuth.instance.authStateChanges().listen(_onAuthChanged);
  }

  static final AppState instance = AppState._();

  // ============================================================
  // ADMIN
  // ============================================================

  static const String adminEmail = 'admin@nutrifit.com';

  // ============================================================
  // FIREBASE
  // ============================================================

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  // ============================================================
  // FIRESTORE REFERENCES
  // ============================================================

  CollectionReference<Map<String, dynamic>> get _foodsRef =>
      _db.collection('food_items');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> get _phoneLookupRef =>
      _db.collection('phone_lookup');

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      _db.collection('orders');

  CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      _db.collection('reviews');

  CollectionReference<Map<String, dynamic>> get _recordsRef =>
      _db.collection('nutritionRecords');

  DocumentReference<Map<String, dynamic>> get _cartsDoc =>
      _db.collection('carts').doc(_currentUser!.id);

  DocumentReference<Map<String, dynamic>> get _settingsDoc =>
      _db.collection('settings').doc('store');

  DocumentReference<Map<String, dynamic>> get _countersDoc =>
      _db.collection('settings').doc('counters');

  // ============================================================
  // LOCAL STATE
  // ============================================================

  List<FoodItem> _foods = [];

  List<order_model.Order> _orders = [];

  List<Review> _reviews = [];

  List<NutritionRecord> _records = [];

  List<CartItem> _cart = [];

  AppUser? _currentUser;

  double _deliveryCharge = AppConstants.deliveryCharge;

  bool _acceptingOrders = true;

  bool _foodsLoaded = false;

  List<AppUser> _users = [];

  final Map<String, order_model.OrderStatus> _previousOrderStatuses = {};
  bool _hasInitialOrdersLoaded = false;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _foodsSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _settingsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reviewsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _cartSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _recordsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _usersSub;

  Future<void>? _loadUserFuture;
  String? _loadingUserUid;

  // ============================================================
  // SESSION / AUTH
  // ============================================================

  AppUser? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.isAdmin ?? false;

  Future<void> _onAuthChanged(fb.User? user) async {
    if (user == null) {
      if (_currentUser != null && _currentUser!.id.isNotEmpty) {
        return;
      }

      _currentUser = null;
      _cart = [];
      _orders = [];
      _reviews = [];
      _records = [];
      _users = [];
      _previousOrderStatuses.clear();
      _hasInitialOrdersLoaded = false;

      await _cartSub?.cancel();
      await _ordersSub?.cancel();
      await _reviewsSub?.cancel();
      await _recordsSub?.cancel();
      await _usersSub?.cancel();

      _cartSub = null;
      _ordersSub = null;
      _reviewsSub = null;
      _recordsSub = null;
      _usersSub = null;

      notifyListeners();
      return;
    }

    await _loadCurrentUser(
      user.uid,
      user.email ?? '',
    );
  }

  // ============================================================
  // LOAD CURRENT USER
  // ============================================================

  Future<void> _syncPhoneLookup(String phone, String email) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final normalizedDigits =
        digits.length > 10 ? digits.substring(digits.length - 10) : digits;
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedDigits.length != 10 || normalizedEmail.isEmpty) return;

    try {
      await _phoneLookupRef.doc(normalizedDigits).set({
        'email': normalizedEmail,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Phone lookup sync skipped: $e');
    }
  }

  Future<String?> _resolveEmailFromPhone(String digitsOnly) async {
    try {
      final lookupSnap = await _phoneLookupRef.doc(digitsOnly).get();
      if (lookupSnap.exists) {
        final email =
            (lookupSnap.data()?['email'] as String? ?? '').trim().toLowerCase();
        if (email.isNotEmpty) return email;
      }
    } catch (e) {
      debugPrint('Phone lookup read failed: $e');
    }

    try {
      var query =
          await _usersRef.where('phone', isEqualTo: digitsOnly).limit(1).get();
      if (query.docs.isEmpty) {
        query = await _usersRef
            .where('phone', isEqualTo: '+91$digitsOnly')
            .limit(1)
            .get();
      }
      if (query.docs.isNotEmpty) {
        final email =
            (query.docs.first.data()['email'] as String? ?? '')
                .trim()
                .toLowerCase();
        if (email.isNotEmpty) return email;
      }

      final allUsers = await _usersRef.get();
      final match = allUsers.docs.where((doc) {
        final p = (doc.data()['phone'] ?? '')
            .toString()
            .replaceAll(RegExp(r'\D'), '');
        return p == digitsOnly || p.endsWith(digitsOnly);
      }).firstOrNull;

      if (match != null) {
        final email =
            (match.data()['email'] as String? ?? '').trim().toLowerCase();
        if (email.isNotEmpty) return email;
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw FirebaseException(
          plugin: e.plugin,
          code: 'phone-lookup-denied',
          message:
              'Mobile number login is blocked by Firestore permissions. Please log in with your Gmail address.',
        );
      }
      rethrow;
    }

    return null;
  }

  Future<void> _loadCurrentUser(
    String uid,
    String email,
  ) {
    if (_loadingUserUid == uid && _loadUserFuture != null) {
      return _loadUserFuture!;
    }

    _loadingUserUid = uid;
    final future = _loadCurrentUserInternal(uid, email).whenComplete(() {
      if (_loadingUserUid == uid) {
        _loadingUserUid = null;
        _loadUserFuture = null;
      }
    });
    _loadUserFuture = future;
    return future;
  }

  Future<void> _loadCurrentUserInternal(
    String uid,
    String email,
  ) async {
    final snap = await _usersRef.doc(uid).get();

    final normalizedEmail = email.trim().toLowerCase();

    // Admin can be identified by the Firebase Auth email.
    final isDefaultAdmin =
        normalizedEmail == adminEmail.toLowerCase();

    if (snap.exists) {
      final data = Map<String, dynamic>.from(
        snap.data() ?? <String, dynamic>{},
      );

      if ((data['email']?.toString().trim() ?? '').isEmpty &&
          email.isNotEmpty) {
        data['email'] = email;
      }
      if ((data['name']?.toString().trim() ?? '').isEmpty) {
        data['name'] = email.isEmpty ? 'User' : email.split('@').first;
      }

      // Read both possible admin indicators.
      final firestoreIsAdmin = data['isAdmin'] == true;

      final firestoreRole =
          (data['role'] ?? '').toString().trim().toLowerCase();

      final userIsAdmin =
          isDefaultAdmin || firestoreIsAdmin || firestoreRole == 'admin';

      // Keep Firestore admin information synchronized.
      if (userIsAdmin &&
          (data['isAdmin'] != true || firestoreRole != 'admin')) {
        try {
          await _usersRef.doc(uid).set(
            {
              'email': data['email'],
              'name': data['name'],
              'isAdmin': true,
              'role': 'admin',
            },
            SetOptions(merge: true),
          );
        } catch (e) {
          debugPrint('Admin sync error: $e');
        }

        data['isAdmin'] = true;
        data['role'] = 'admin';
      }

      if (!userIsAdmin) {
        data['isAdmin'] = false;

        if (!data.containsKey('role')) {
          data['role'] = 'user';
        }
      }

      _currentUser = AppUser.fromFirestore(
        uid,
        data,
      );
    } else {
      // Firebase Auth account exists but Firestore profile
      // does not exist yet.
      final userIsAdmin = isDefaultAdmin;

      final user = AppUser(
        id: uid,
        name: email.isEmpty ? 'User' : email.split('@').first,
        email: email,
        isAdmin: userIsAdmin,
      );

      final firestoreData = user.toFirestore();

      firestoreData['isAdmin'] = userIsAdmin;
      firestoreData['role'] = userIsAdmin ? 'admin' : 'user';

      await _usersRef.doc(uid).set(
        firestoreData,
      );

      _currentUser = user;
    }

    if ((_currentUser?.phone ?? '').isNotEmpty) {
      unawaited(
        _syncPhoneLookup(_currentUser!.phone, _currentUser!.email),
      );
    }

    _listenCart();
    _listenMyRecords();
    _listenUsersIfAdmin();
    _listenAllOrders();
    _listenReviews();

    notifyListeners();
  }

  // ============================================================
  // AUTH ERROR
  // ============================================================

  String _friendlyAuthError(Object e) {
    debugPrint('Auth error: $e');

    if (e is fb.FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email.';

        case 'wrong-password':
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          return 'Incorrect email or password.';

        case 'email-already-in-use':
          return 'An account already exists with this email.';

        case 'weak-password':
          return 'Password is too weak. Please use a stronger password.';

        case 'invalid-email':
          return 'Please enter a valid email address.';

        case 'user-disabled':
          return 'This account has been disabled.';

        case 'too-many-requests':
          return 'Too many attempts. Please wait a while and try again.';

        case 'operation-not-allowed':
          return 'Email/password sign-in is currently disabled.';

        case 'network-request-failed':
          return 'Network error. Please check your connection.';

        default:
          return e.message ??
              'Authentication failed (${e.code}). Please try again.';
      }
    }

    if (e is FirebaseException) {
      switch (e.code) {
        case 'phone-lookup-denied':
          return e.message ??
              'Please log in with your Gmail address instead of mobile number.';
        case 'permission-denied':
          return 'Permission denied accessing account data. Please check Firestore rules.';
        case 'unavailable':
        case 'network-request-failed':
          return 'Network error. Please check your connection and try again.';
        default:
          return e.message ?? 'Database error (${e.code}). Please try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<String?> login(
    String emailOrPhone,
    String password,
  ) async {
    try {
      final input = emailOrPhone.trim();
      String email = input.toLowerCase();

      final digitsOnly = input.replaceAll(RegExp(r'\D'), '');
      final isPhone = digitsOnly.length == 10 && !input.contains('@');

      if (!isPhone) {
        if (!email.endsWith('@gmail.com') &&
            email != adminEmail.toLowerCase()) {
          return 'Only @gmail.com email addresses are allowed for login.';
        }
      } else {
        final resolved = await _resolveEmailFromPhone(digitsOnly);
        if (resolved == null || resolved.isEmpty) {
          return 'No account found with mobile number $digitsOnly. Try logging in with your Gmail address.';
        }
        email = resolved;
      }

      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user == null) {
        return 'Unable to login. Please try again.';
      }

      await _loadCurrentUser(
        user.uid,
        user.email ?? email,
      );

      // Keep password synchronized in Firestore database without risking
      // creation of a partial profile doc before _loadCurrentUser runs.
      try {
        await _usersRef.doc(user.uid).set({
          'password': password,
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Password sync skipped: $e');
      }

      return null;
    } catch (e) {
      return _friendlyAuthError(e);
    }
  }

  // ============================================================
  // SIGN UP
  // ============================================================

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final e = email.trim().toLowerCase();
    final p = phone.replaceAll(RegExp(r'\D'), '');

    if (!e.endsWith('@gmail.com') && e != adminEmail.toLowerCase()) {
      return 'Only @gmail.com email addresses are allowed for registration.';
    }

    try {
      final cred =
      await _auth.createUserWithEmailAndPassword(
        email: e,
        password: password,
      );

      await cred.user!.updateDisplayName(
        name.trim(),
      );

      final user = AppUser(
        id: cred.user!.uid,
        name: name.trim(),
        email: e,
        phone: p,
        password: password,
        isAdmin: false,
      );

      final userData = user.toFirestore();

      // Every newly registered account is a normal user.
      userData['isAdmin'] = false;
      userData['role'] = 'user';
      userData['password'] = password;

      await _usersRef.doc(cred.user!.uid).set(
        userData,
      );

      await _syncPhoneLookup(p, e);

      _currentUser = user;

      _listenCart();
      _listenMyRecords();
      _listenUsersIfAdmin();
      _listenAllOrders();
      _listenReviews();

      notifyListeners();

      return null;
    } catch (err) {
      return _friendlyAuthError(err);
    }
  }

  // ============================================================
  // PASSWORD RESET
  // ============================================================

  Future<String?> sendPasswordReset(
    String emailOrPhone,
  ) async {
    try {
      final input = emailOrPhone.trim();
      String email = input.toLowerCase();

      final digitsOnly = input.replaceAll(RegExp(r'\D'), '');
      if (digitsOnly.length == 10 && !input.contains('@')) {
        final resolved = await _resolveEmailFromPhone(digitsOnly);
        if (resolved == null || resolved.isEmpty) {
          return 'No account found with mobile number $digitsOnly.';
        }
        email = resolved;
      }

      await _auth.sendPasswordResetEmail(
        email: email,
      );
      return null;
    } catch (e) {
      if (e is FirebaseException && e.code == 'phone-lookup-denied') {
        return e.message;
      }
      return 'Unable to send password reset email.';
    }
  }

  Future<String?> resetPasswordWithVerification({
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    try {
      final e = email.trim().toLowerCase();
      final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');

      if (cleanPhone.length != 10) {
        return 'Please enter a valid 10-digit mobile number.';
      }

      if (newPassword.length < 6) {
        return 'Password must be at least 6 characters.';
      }

      // 1. Search users collection for matching phone number or email
      var query = await _usersRef.where('phone', isEqualTo: cleanPhone).limit(1).get();
      if (query.docs.isEmpty) {
        query = await _usersRef.where('phone', isEqualTo: '+91$cleanPhone').limit(1).get();
      }

      DocumentSnapshot<Map<String, dynamic>>? userDoc;
      if (query.docs.isNotEmpty) {
        userDoc = query.docs.first;
      } else {
        // Also check by email
        final emailQuery = await _usersRef.where('email', isEqualTo: e).limit(1).get();
        if (emailQuery.docs.isNotEmpty) {
          final doc = emailQuery.docs.first;
          final p = (doc.data()['phone'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
          if (p == cleanPhone || p.endsWith(cleanPhone)) {
            userDoc = doc;
          }
        }

        if (userDoc == null) {
          final allUsers = await _usersRef.get();
          final match = allUsers.docs.where((doc) {
            final p = (doc.data()['phone'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
            return p == cleanPhone || p.endsWith(cleanPhone);
          }).firstOrNull;

          if (match != null) {
            userDoc = match;
          }
        }
      }

      if (userDoc == null) {
        return 'No account found with mobile number $cleanPhone.';
      }

      final userData = userDoc.data() ?? <String, dynamic>{};
      final registeredEmail =
          (userData['email'] as String? ?? '').trim().toLowerCase();
      if (registeredEmail != e) {
        return 'Email address does not match the registered mobile number.';
      }

      final docId = userDoc.id;
      final oldPassword = (userData['password'] ?? '').toString();

      // 2. CRITICAL: Update password in Firebase Database (Firestore)
      await _usersRef.doc(docId).set({
        'password': newPassword,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 3. Update Firebase Auth password if previous password was stored
      if (oldPassword.isNotEmpty) {
        try {
          final cred = await _auth.signInWithEmailAndPassword(
            email: registeredEmail,
            password: oldPassword,
          );
          await cred.user?.updatePassword(newPassword);
          await _auth.signOut();
        } catch (_) {}
      }

      // Also send password reset email as backup confirmation
      try {
        await _auth.sendPasswordResetEmail(email: registeredEmail);
      } catch (_) {}

      return null;
    } catch (err) {
      return _friendlyAuthError(err);
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    _currentUser = null;
    _cart = [];
    _orders = [];
    _reviews = [];
    _records = [];
    _users = [];
    _previousOrderStatuses.clear();
    _hasInitialOrdersLoaded = false;

    await _cartSub?.cancel();
    await _ordersSub?.cancel();
    await _reviewsSub?.cancel();
    await _recordsSub?.cancel();
    await _usersSub?.cancel();

    _cartSub = null;
    _ordersSub = null;
    _reviewsSub = null;
    _recordsSub = null;
    _usersSub = null;

    try {
      await _auth.signOut();
    } catch (_) {}

    notifyListeners();
  }

  // ============================================================
  // PROFILE
  // ============================================================

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
    required FitnessGoal goal,
    required int dailyCalorieGoal,
    required Set<String> preferences,
    required bool orderUpdates,
    required bool newsletter,
  }) async {
    final u = _currentUser;

    if (u == null) {
      return;
    }

    u.name = name.trim();
    u.phone = phone.trim();
    u.address = address.trim();
    u.goal = goal;
    u.dailyCalorieGoal = dailyCalorieGoal;
    u.preferences = Set<String>.of(preferences);
    u.orderUpdates = orderUpdates;
    u.newsletter = newsletter;

    notifyListeners();

    await _usersRef.doc(u.id).set(
      u.toFirestore(),
      SetOptions(merge: true),
    );

    await _syncPhoneLookup(u.phone, u.email);

    await _auth.currentUser?.updateDisplayName(
      u.name,
    );
  }

  // ============================================================
  // USERS / ADMIN
  // ============================================================

  List<AppUser> get users => List.unmodifiable(_users);

  List<AppUser> get customers =>
      _users.where((u) => !u.isAdmin).toList();

  void _listenUsersIfAdmin() {
    if (!isAdmin) {
      _usersSub?.cancel();
      _usersSub = null;
      return;
    }

    _usersSub?.cancel();
    _usersSub = _usersRef.snapshots().listen(
          (snap) {
        _users = snap.docs
            .map(
              (d) => AppUser.fromFirestore(
            d.id,
            d.data(),
          ),
        )
            .toList();

        notifyListeners();
      },
      onError: (e) {
        debugPrint('Users listen error: $e');
      },
    );
  }

  // ============================================================
  // CATALOG / FOOD
  // ============================================================

  List<FoodItem> get foods => List.unmodifiable(_foods);

  FoodItem? foodById(String id) {
    for (final f in _foods) {
      if (f.id == id) {
        return f;
      }
    }

    return null;
  }

  String nextFoodId() => _foodsRef.doc().id;

  void _listenFoods() {
    _foodsSub?.cancel();
    _foodsSub = _foodsRef.snapshots().listen(
          (snap) async {
        if (snap.docs.isEmpty && !_foodsLoaded) {
          _foodsLoaded = true;
          await _seedFoods();
          return;
        }

        _foodsLoaded = true;

        _foods = snap.docs
            .map(
              (d) => FoodItem.fromFirestore(
            d.id,
            d.data(),
          ),
        )
            .toList();

        notifyListeners();
      },
      onError: (e) {
        debugPrint('Foods listen error: $e');
      },
    );
  }

  Future<void> _seedFoods() async {
    final batch = _db.batch();

    for (final f in MockData.foods) {
      batch.set(
        _foodsRef.doc(f.id),
        f.toFirestore(),
      );
    }

    await batch.commit();
  }

  Future<void> addFood(FoodItem food) async {
    await _foodsRef.doc(food.id).set(
      food.toFirestore(),
    );
  }

  Future<void> updateFood(FoodItem food) async {
    await _foodsRef.doc(food.id).set(
      food.toFirestore(),
    );
  }

  Future<void> deleteFood(String id) async {
    await _foodsRef.doc(id).delete();

    if (_currentUser != null &&
        _cart.any((c) => c.food.id == id)) {
      await _cartsDoc.set({
        'items': _cart
            .where((c) => c.food.id != id)
            .map((c) => c.toCartFirestore())
            .toList(),
      });
    }
  }

  // ============================================================
  // CART
  // ============================================================

  List<CartItem> get cart => List.unmodifiable(_cart);

  int get cartCount =>
      _cart.fold<int>(
        0,
            (total, c) => total + c.quantity,
      );

  double get cartSubtotal =>
      _cart.fold<double>(
        0,
            (total, c) => total + c.lineTotal,
      );

  double get deliveryCharge => _deliveryCharge;

  double get cartDelivery =>
      _cart.isEmpty ? 0 : _deliveryCharge;

  double get cartTotal =>
      cartSubtotal + cartDelivery;

  int get cartCalories =>
      _cart.fold<int>(
        0,
            (total, c) => total + c.calories,
      );

  int get cartProtein =>
      _cart.fold<int>(
        0,
            (total, c) => total + c.protein,
      );

  int cartQuantityFor(String foodId) {
    for (final c in _cart) {
      if (c.food.id == foodId) {
        return c.quantity;
      }
    }
    return 0;
  }

  void _listenCart() {
    _cartSub?.cancel();

    if (_currentUser == null) return;

    _cartSub = _db
        .collection('carts')
        .where(
      FieldPath.documentId,
      isEqualTo: _currentUser!.id,
    )
        .snapshots()
        .listen(
          (snap) {
        if (snap.docs.isEmpty) {
          _cart = [];
        } else {
          final raw =
              (snap.docs.first.data()['items']
              as List<dynamic>?) ??
                  [];

          _cart = raw
              .map(
                (e) => Map<String, dynamic>.from(
              e as Map,
            ),
          )
              .map((m) {
            final food = foodById(
              m['foodId'] as String? ?? '',
            );

            if (food == null) {
              return null;
            }

            return CartItem(
              food: food,
              quantity:
              (m['quantity'] as num?)
                  ?.toInt() ??
                  1,
            );
          })
              .whereType<CartItem>()
              .toList();
        }

        notifyListeners();
      },
      onError: (e) {
        debugPrint('Cart listen error: $e');
      },
    );
  }

  Future<void> _writeCart() {
    if (_currentUser == null) return Future.value();
    return _cartsDoc.set({
      'items': _cart
          .map(
            (c) => c.toCartFirestore(),
      )
          .toList(),
    });
  }

  Future<void> addToCart(
      FoodItem food, {
        int quantity = 1,
      }) async {
    final i = _cart.indexWhere(
          (c) => c.food.id == food.id,
    );

    if (i >= 0) {
      _cart[i].quantity =
          (_cart[i].quantity + quantity)
              .clamp(
            1,
            AppConstants.maxQuantity,
          )
              .toInt();
    } else {
      _cart.add(
        CartItem(
          food: food,
          quantity: quantity
              .clamp(
            1,
            AppConstants.maxQuantity,
          )
              .toInt(),
        ),
      );
    }

    notifyListeners();

    await _writeCart();
  }

  Future<void> setCartQuantity(
      String foodId,
      int quantity,
      ) async {
    if (quantity <= 0) {
      await removeFromCart(foodId);
      return;
    }

    final i = _cart.indexWhere(
          (c) => c.food.id == foodId,
    );

    if (i < 0) {
      return;
    }

    _cart[i].quantity =
        quantity
            .clamp(
          1,
          AppConstants.maxQuantity,
        )
            .toInt();

    notifyListeners();

    await _writeCart();
  }

  Future<void> removeFromCart(
      String foodId,
      ) async {
    _cart.removeWhere(
          (c) => c.food.id == foodId,
    );

    notifyListeners();

    await _writeCart();
  }

  Future<void> clearCart() async {
    _cart = [];

    notifyListeners();

    await _writeCart();
  }

  // ============================================================
  // ORDERS
  // ============================================================

  List<order_model.Order> get orders =>
      List.unmodifiable(_orders);

  List<order_model.Order> get currentUserOrders {
    final u = _currentUser;

    if (u == null) {
      return [];
    }

    return _orders
        .where(
          (o) => o.userId == u.id,
    )
        .toList();
  }

  order_model.Order? orderById(
      String orderId,
      ) {
    for (final o in _orders) {
      if (o.orderId == orderId) {
        return o;
      }
    }

    return null;
  }

  void _listenAllOrders() {
    _ordersSub?.cancel();
    _ordersSub = null;

    final user = _currentUser;
    if (user == null) {
      _orders = [];
      return;
    }

    // Customers are only allowed by Firestore rules to read their own orders
    // (resource.data.userId == request.auth.uid), so filter by userId when
    // not admin and sort newest-first in Dart to avoid needing a composite index.
    final Query<Map<String, dynamic>> query = isAdmin
        ? _ordersRef.orderBy('createdAt', descending: true)
        : _ordersRef.where('userId', isEqualTo: user.id);

    _ordersSub = query.snapshots().listen(
      (snap) {
        final loadedOrders = snap.docs
            .map(
              (d) => order_model.Order.fromFirestore(
                d.id,
                d.data(),
              ),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (!_hasInitialOrdersLoaded) {
          for (final o in loadedOrders) {
            _previousOrderStatuses[o.orderId] = o.status;
          }
          _hasInitialOrdersLoaded = true;
        } else {
          for (final o in loadedOrders) {
            final prev = _previousOrderStatuses[o.orderId];
            if (prev != null && prev != o.status) {
              if (_currentUser != null &&
                  !_currentUser!.isAdmin &&
                  o.userId == _currentUser!.id) {
                OrderNotificationService.instance.notifyStatusChange(
                  order: o,
                  newStatus: o.status,
                  previousStatus: prev,
                );
              }
            }
            _previousOrderStatuses[o.orderId] = o.status;
          }
        }

        _orders = loadedOrders;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Orders listen error: $e');
      },
    );
  }

  Future<String> _nextOrderId() {
    return _db.runTransaction<String>(
          (tx) async {
        final snap = await tx.get(
          _countersDoc,
        );

        final current =
            (snap.data()?['orderSeq'] as num?)
                ?.toInt() ??
                1023;

        final next = current + 1;

        tx.set(
          _countersDoc,
          {
            'orderSeq': next,
          },
          SetOptions(merge: true),
        );

        return 'NF$next';
      },
    );
  }

  Future<order_model.Order> placeOrder({
    required String customerName,
    required String phone,
    required String address,
    String instructions = '',
    required String paymentMethod,
  }) async {
    final user = _currentUser!;

    // Auto-save delivery details to user profile so future orders pre-fill automatically.
    user.name = customerName.trim().isNotEmpty ? customerName.trim() : user.name;
    user.phone = phone.trim().isNotEmpty ? phone.trim() : user.phone;
    user.address = address.trim().isNotEmpty ? address.trim() : user.address;

    await _usersRef.doc(user.id).set(
      {
        'name': user.name,
        'phone': user.phone,
        'address': user.address,
      },
      SetOptions(merge: true),
    );

    final items = _cart
        .map(
          (c) => CartItem(
        food: c.food,
        quantity: c.quantity,
      ),
    )
        .toList();

    final subtotal = cartSubtotal;
    final delivery = cartDelivery;

    final orderId = await _nextOrderId();

    final createdAt = DateTime.now();

    final order = order_model.Order(
      docId: '',
      orderId: orderId,
      userId: user.id,
      customerName: customerName.trim(),
      phone: phone.trim(),
      address: address.trim(),
      instructions: instructions.trim(),
      paymentMethod: paymentMethod,
      items: items,
      subtotal: subtotal,
      deliveryCharge: delivery,
      total: subtotal + delivery,
      status: order_model.OrderStatus.placed,
      createdAt: createdAt,
    );

    final docRef = await _ordersRef.add(
      order.toFirestore(),
    );

    for (final item in items) {
      final record = NutritionRecord(
        id: '',
        userId: user.id,
        date: createdAt,
        foodName: item.quantity > 1
            ? '${item.food.name} ×${item.quantity}'
            : item.food.name,
        mealTime: item.food.mealTime,
        calories: item.calories,
        protein: item.protein,
        carbohydrates: item.carbohydrates,
        source: 'Order $orderId',
      );

      await _recordsRef.add(
        record.toFirestore(),
      );
    }

    await clearCart();

    final createdOrder = order_model.Order.fromFirestore(
      docRef.id,
      order.toFirestore(),
    );

    if (!_orders.any((o) => o.orderId == createdOrder.orderId)) {
      _orders = [createdOrder, ..._orders];
    }
    _previousOrderStatuses[createdOrder.orderId] = createdOrder.status;
    notifyListeners();

    return createdOrder;
  }

  Future<void> setOrderStatus(
      String orderId,
      order_model.OrderStatus status,
      ) async {
    final o = orderById(orderId);

    if (o == null) {
      return;
    }

    await _ordersRef.doc(o.docId).update({
      'status': status.name,
    });
  }

  Future<void> advanceOrder(
      String orderId,
      ) async {
    final o = orderById(orderId);

    final next = o?.status.next;

    if (o == null || next == null) {
      return;
    }

    await _ordersRef.doc(o.docId).update({
      'status': next.name,
    });
  }

  // ============================================================
  // REVIEWS
  // ============================================================

  List<Review> get reviews =>
      List.unmodifiable(_reviews);

  void _listenReviews() {
    _reviewsSub?.cancel();
    _reviewsSub = _reviewsRef
        .orderBy(
      'createdAt',
      descending: true,
    )
        .snapshots()
        .listen(
          (snap) {
        _reviews = snap.docs
            .map(
              (d) => Review.fromFirestore(
            d.id,
            d.data(),
          ),
        )
            .toList();

        notifyListeners();
      },
      onError: (e) {
        debugPrint('Reviews listen error: $e');
      },
    );
  }

  Review? reviewForOrder(
      String orderId,
      ) {
    for (final r in _reviews) {
      if (r.orderId == orderId) {
        return r;
      }
    }

    return null;
  }

  List<order_model.Order> get reviewableOrders =>
      currentUserOrders
          .where(
            (o) =>
        o.status.isFinished &&
            reviewForOrder(o.orderId) == null,
      )
          .toList();

  List<Review> get currentUserReviews {
    final ids = currentUserOrders
        .map(
          (o) => o.orderId,
    )
        .toSet();

    return _reviews
        .where(
          (r) => ids.contains(r.orderId),
    )
        .toList();
  }

  Future<void> addReview({
    required String orderId,
    required int overall,
    required int foodQuality,
    required int service,
    required String comment,
  }) async {
    final user = _currentUser;

    if (user == null) {
      return;
    }

    final review = Review(
      id: '',
      orderId: orderId,
      userName: user.name,
      overall: overall,
      foodQuality: foodQuality,
      service: service,
      comment: comment.trim(),
      createdAt: DateTime.now(),
    );

    await _reviewsRef.add(
      review.toFirestore(),
    );
  }

  Future<void> deleteReview(
      String id,
      ) async {
    await _reviewsRef.doc(id).delete();
  }

  List<Review> reviewsForFood(
      String foodId,
      ) {
    final ids = _orders
        .where(
          (o) => o.items.any(
            (i) => i.food.id == foodId,
      ),
    )
        .map(
          (o) => o.orderId,
    )
        .toSet();

    return _reviews
        .where(
          (r) => ids.contains(r.orderId),
    )
        .toList();
  }

  double _avg(
      Iterable<int> values,
      ) {
    return values.isEmpty
        ? 0
        : values.reduce(
          (a, b) => a + b,
    ) /
        values.length;
  }

  double averageOf(
      List<Review> list,
      ) {
    return _avg(
      list.map(
            (r) => r.overall,
      ),
    );
  }

  double get averageOverall =>
      _avg(
        _reviews.map(
              (r) => r.overall,
        ),
      );

  double get averageFoodQuality =>
      _avg(
        _reviews.map(
              (r) => r.foodQuality,
        ),
      );

  double get averageService =>
      _avg(
        _reviews.map(
              (r) => r.service,
        ),
      );

  // ============================================================
  // NUTRITION
  // ============================================================

  List<NutritionRecord> get currentUserRecords {
    final list =
    List<NutritionRecord>.of(_records)
      ..sort(
            (a, b) => b.date.compareTo(a.date),
      );

    return list;
  }

  List<NutritionRecord> get todayRecords {
    final now = DateTime.now();

    return currentUserRecords
        .where(
          (r) => Formatters.isSameDay(
        r.date,
        now,
      ),
    )
        .toList();
  }

  NutritionTotals get todayTotals {
    final list = todayRecords;

    return NutritionTotals(
      calories: list.fold<int>(
        0,
            (s, r) => s + r.calories,
      ),
      protein: list.fold<int>(
        0,
            (s, r) => s + r.protein,
      ),
      carbohydrates: list.fold<int>(
        0,
            (s, r) => s + r.carbohydrates,
      ),
    );
  }

  List<MapEntry<DateTime, int>> weeklyCalories() {
    final records = currentUserRecords;

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    return List.generate(
      7,
          (i) {
        final day = today.subtract(
          Duration(days: 6 - i),
        );

        final total = records
            .where(
              (r) => Formatters.isSameDay(
            r.date,
            day,
          ),
        )
            .fold<int>(
          0,
              (s, r) => s + r.calories,
        );

        return MapEntry(
          day,
          total,
        );
      },
    );
  }

  void _listenMyRecords() {
    _recordsSub?.cancel();

    if (_currentUser == null) return;

    _recordsSub = _recordsRef
        .where(
      'userId',
      isEqualTo: _currentUser!.id,
    )
        .snapshots()
        .listen(
          (snap) {
        _records = snap.docs
            .map(
              (d) => NutritionRecord.fromFirestore(
            d.id,
            d.data(),
          ),
        )
            .toList();

        notifyListeners();
      },
      onError: (e) {
        debugPrint('Records listen error: $e');
      },
    );
  }

  Future<void> logMeal(
      FoodItem food, {
        int quantity = 1,
      }) async {
    final u = _currentUser;

    if (u == null) {
      return;
    }

    final record = NutritionRecord(
      id: '',
      userId: u.id,
      date: DateTime.now(),
      foodName: quantity > 1
          ? '${food.name} ×$quantity'
          : food.name,
      mealTime: food.mealTime,
      calories: food.calories * quantity,
      protein: food.protein * quantity,
      carbohydrates: food.carbohydrates * quantity,
      source: 'Logged',
    );

    await _recordsRef.add(
      record.toFirestore(),
    );
  }

  Future<void> removeRecord(
      String id,
      ) async {
    await _recordsRef.doc(id).delete();
  }

  // ============================================================
  // ADMIN SETTINGS
  // ============================================================

  bool get acceptingOrders => _acceptingOrders;

  void _listenSettings() {
    _settingsSub?.cancel();
    _settingsSub = _settingsDoc.snapshots().listen(
          (snap) {
        final data = snap.data();

        _deliveryCharge =
            (data?['deliveryCharge'] as num?)
                ?.toDouble() ??
                AppConstants.deliveryCharge;

        _acceptingOrders =
            data?['acceptingOrders'] as bool? ??
                true;

        notifyListeners();
      },
      onError: (e) {
        debugPrint('Settings listen error: $e');
      },
    );
  }

  Future<void> setAcceptingOrders(
      bool value,
      ) async {
    await _settingsDoc.set(
      {
        'acceptingOrders': value,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> setDeliveryCharge(
      double value,
      ) async {
    await _settingsDoc.set(
      {
        'deliveryCharge': value,
      },
      SetOptions(merge: true),
    );
  }

  // ============================================================
  // ADMIN DASHBOARD / STATISTICS
  // ============================================================

  int get todaysOrderCount {
    final now = DateTime.now();

    return _orders
        .where(
          (o) => Formatters.isSameDay(
        o.createdAt,
        now,
      ),
    )
        .length;
  }

  int get activeOrderCount =>
      _orders
          .where(
            (o) => !o.status.isFinished,
      )
          .length;

  double get revenue =>
      _orders
          .where(
            (o) => o.status.isFinished,
      )
          .fold<double>(
        0,
            (s, o) => s + o.total,
      );

  int orderCountFor(
      order_model.OrderStatus status,
      ) {
    return _orders
        .where(
          (o) => o.status == status,
    )
        .length;
  }

  List<MapEntry<String, int>> topSellingFoods({
    int limit = 5,
  }) {
    final Map<String, int> map = {};

    for (final o in _orders) {
      for (final i in o.items) {
        final current = map[i.food.name] ?? 0;

        map[i.food.name] =
            current + i.quantity.toInt();
      }
    }

    final entries = map.entries.toList()
      ..sort(
            (a, b) => b.value.compareTo(a.value),
      );

    return entries.take(limit).toList();
  }

  int ordersOfUser(
      String userId,
      ) {
    return _orders
        .where(
          (o) => o.userId == userId,
    )
        .length;
  }

  double spentByUser(
      String userId,
      ) {
    return _orders
        .where(
          (o) => o.userId == userId,
    )
        .fold<double>(
      0,
          (s, o) => s + o.total,
    );
  }

  // ============================================================
  // RESET / DEMO DATA
  // ============================================================

  Future<void> resetDemoData() async {
    _foodsLoaded = false;

    await _seedFoods();
  }
}