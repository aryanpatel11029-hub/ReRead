import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment_method_model.dart';
import 'auth_service.dart';

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final List<PaymentMethodModel> _defaultMethods = [
    const PaymentMethodModel(
      id: 'pm_qr_code',
      type: PaymentMethodType.qrCode,
      title: 'Scan & Pay via UPI QR',
      subtitle: 'Pay using any UPI App (GPay, PhonePe, Paytm)',
      upiId: 'reread.books@upi',
      isDefault: true,
    ),
    const PaymentMethodModel(
      id: 'pm_upi_gpay',
      type: PaymentMethodType.upi,
      title: 'Google Pay',
      subtitle: 'aryan.patel@okaxis',
      upiId: 'aryan.patel@okaxis',
    ),
    const PaymentMethodModel(
      id: 'pm_upi_phonepe',
      type: PaymentMethodType.upi,
      title: 'PhonePe UPI',
      subtitle: '9876543210@ybl',
      upiId: '9876543210@ybl',
    ),
    const PaymentMethodModel(
      id: 'pm_card_hdfc',
      type: PaymentMethodType.card,
      title: 'HDFC Bank Millennia',
      subtitle: '•••• •••• •••• 4242',
      cardNumber: '4242 •••• •••• 4242',
      cardHolder: 'Aryan Patel',
      expiry: '08/29',
      cardBrand: 'Visa',
    ),
    const PaymentMethodModel(
      id: 'pm_card_sbi',
      type: PaymentMethodType.card,
      title: 'SBI SimplyCLICK Card',
      subtitle: '•••• •••• •••• 8819',
      cardNumber: '5421 •••• •••• 8819',
      cardHolder: 'Aryan Patel',
      expiry: '11/27',
      cardBrand: 'Mastercard',
    ),
    const PaymentMethodModel(
      id: 'pm_wallet_reread',
      type: PaymentMethodType.wallet,
      title: 'ReRead Wallet',
      subtitle: 'Available Balance: ₹550.00',
      walletBalance: 550.0,
    ),
    const PaymentMethodModel(
      id: 'pm_wallet_paytm',
      type: PaymentMethodType.wallet,
      title: 'Paytm Wallet',
      subtitle: 'Linked with +91 9876543210',
    ),
    const PaymentMethodModel(
      id: 'pm_netbanking',
      type: PaymentMethodType.netBanking,
      title: 'Net Banking',
      subtitle: 'HDFC, SBI, ICICI, Axis, Kotak',
      bankName: 'HDFC Bank',
    ),
    const PaymentMethodModel(
      id: 'pm_cod',
      type: PaymentMethodType.cod,
      title: 'Cash on Delivery (COD)',
      subtitle: 'Pay digitally or with cash upon doorstep delivery',
    ),
  ];

  List<PaymentMethodModel> _userMethods = [];
  bool _initialized = false;

  String get _currentUserId => AuthService().currentUser?.uid ?? 'user_1';

  CollectionReference<Map<String, dynamic>> _userPaymentsCol(String userId) =>
      _db.collection('users').doc(userId).collection('payment_methods');

  Future<List<PaymentMethodModel>> getPaymentMethods({String? userId}) async {
    final uid = userId ?? _currentUserId;
    if (!_initialized) {
      _userMethods = List.from(_defaultMethods);
      _initialized = true;
    }

    try {
      final snapshot = await _userPaymentsCol(uid).get();
      if (snapshot.docs.isNotEmpty) {
        final remote = snapshot.docs
            .map((doc) => PaymentMethodModel.fromMap(doc.data(), docId: doc.id))
            .toList();

        for (final item in remote) {
          final idx = _userMethods.indexWhere((m) => m.id == item.id);
          if (idx >= 0) {
            _userMethods[idx] = item;
          } else {
            _userMethods.insert(0, item);
          }
        }
      }
    } catch (_) {}

    return List.unmodifiable(_userMethods);
  }

  Future<void> addPaymentMethod(PaymentMethodModel method, {String? userId}) async {
    final uid = userId ?? _currentUserId;
    _userMethods.removeWhere((m) => m.id == method.id);
    if (method.isDefault) {
      _userMethods = _userMethods.map((m) => m.copyWith(isDefault: false)).toList();
    }
    _userMethods.insert(0, method);

    try {
      await _userPaymentsCol(uid).doc(method.id).set(method.toMap());
    } catch (_) {}
  }

  Future<void> removePaymentMethod(String id, {String? userId}) async {
    final uid = userId ?? _currentUserId;
    _userMethods.removeWhere((m) => m.id == id);
    try {
      await _userPaymentsCol(uid).doc(id).delete();
    } catch (_) {}
  }

  Future<void> setDefault(String id, {String? userId}) async {
    final uid = userId ?? _currentUserId;
    _userMethods = _userMethods.map((m) => m.copyWith(isDefault: m.id == id)).toList();
    try {
      final batch = _db.batch();
      for (final m in _userMethods) {
        batch.set(_userPaymentsCol(uid).doc(m.id), m.toMap());
      }
      await batch.commit();
    } catch (_) {}
  }
}
