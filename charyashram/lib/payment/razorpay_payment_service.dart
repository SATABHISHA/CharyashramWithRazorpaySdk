import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Razorpay Payment Service for Temple Management
/// Supports Cards, UPI, Net Banking, Wallets, and UPI Intent (PhonePe, GPay, CRED, etc.)
class RazorpayPaymentService {
  static const String _keyId = 'rzp_live_RaLYdhoChCz6XH';
  // Note: Key secret should only be used on server-side for verification
  // static const String _keySecret = 'DsVdu8c3AmlW6Ysnom1vHbXw';

  late Razorpay _razorpay;
  
  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentError;
  Function(ExternalWalletResponse)? onExternalWallet;

  RazorpayPaymentService() {
    _razorpay = Razorpay();
  }

  void init({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
    Function(ExternalWalletResponse)? onWallet,
  }) {
    onPaymentSuccess = onSuccess;
    onPaymentError = onError;
    onExternalWallet = onWallet;

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint('Payment Success: ${response.paymentId}');
    debugPrint('Order ID: ${response.orderId}');
    debugPrint('Signature: ${response.signature}');
    onPaymentSuccess?.call(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('Payment Error: ${response.code} - ${response.message}');
    onPaymentError?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
    onExternalWallet?.call(response);
  }

  /// Opens Razorpay checkout with all payment options enabled
  /// [amount] - Amount in INR (will be converted to paise internally)
  /// [description] - Payment description
  /// [name] - Customer name
  /// [email] - Customer email
  /// [contact] - Customer phone number
  /// [prefillVpa] - Optional UPI VPA for prefill
  void openCheckout({
    required double amount,
    required String description,
    String? name,
    String? email,
    String? contact,
    String? prefillVpa,
    String? orderId,
  }) {
    // Convert amount to paise (Razorpay uses smallest currency unit)
    int amountInPaise = (amount * 100).toInt();

    var options = {
      'key': _keyId,
      'amount': amountInPaise,
      'name': 'Temple Management Payment',
      'description': description,
      'currency': 'INR',
      'timeout': 300, // 5 minutes timeout
      'prefill': {
        'name': name ?? '',
        'email': email ?? '',
        'contact': contact ?? '',
        if (prefillVpa != null && prefillVpa.isNotEmpty) 'vpa': prefillVpa,
      },
      'notes': {
        'merchant': 'Charyashram Temple',
        'payment_type': description,
      },
      'theme': {
        'color': '#5A98EA',
        'backdrop_color': '#ffffff',
      },
      // Enable all payment methods
      'method': {
        'card': true,
        'netbanking': true,
        'wallet': true,
        'upi': true,
        'paylater': true,
        'emi': true,
      },
      // External wallets configuration
      'external': {
        'wallets': ['paytm', 'phonepe', 'amazonpay', 'mobikwik', 'freecharge', 'airtel_money', 'ola_money', 'jio_money'],
      },
      // UPI options with intent flow enabled
      'upi': {
        'flow': 'intent', // Enable UPI intent flow for opening apps
      },
      // Retry configuration
      'retry': {
        'enabled': true,
        'max_count': 3,
      },
      // Remember customer for faster checkouts
      'remember_customer': true,
    };

    // Add order_id if provided (for server-side order creation)
    if (orderId != null && orderId.isNotEmpty) {
      options['order_id'] = orderId;
    }

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Razorpay: $e');
    }
  }

  /// Opens Razorpay checkout for UPI only
  void openUPICheckout({
    required double amount,
    required String description,
    String? name,
    String? email,
    String? contact,
    String? upiId,
  }) {
    int amountInPaise = (amount * 100).toInt();

    var options = {
      'key': _keyId,
      'amount': amountInPaise,
      'name': 'Temple Management Payment',
      'description': description,
      'currency': 'INR',
      'timeout': 300,
      'prefill': {
        'name': name ?? '',
        'email': email ?? '',
        'contact': contact ?? '',
        if (upiId != null && upiId.isNotEmpty) 'vpa': upiId,
      },
      'theme': {
        'color': '#5A98EA',
      },
      'method': {
        'card': false,
        'netbanking': false,
        'wallet': false,
        'upi': true,
        'paylater': false,
        'emi': false,
      },
      'upi': {
        'flow': 'intent',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening UPI Razorpay: $e');
    }
  }

  /// Opens Razorpay checkout for Cards only
  void openCardCheckout({
    required double amount,
    required String description,
    String? name,
    String? email,
    String? contact,
  }) {
    int amountInPaise = (amount * 100).toInt();

    var options = {
      'key': _keyId,
      'amount': amountInPaise,
      'name': 'Temple Management Payment',
      'description': description,
      'currency': 'INR',
      'timeout': 300,
      'prefill': {
        'name': name ?? '',
        'email': email ?? '',
        'contact': contact ?? '',
      },
      'theme': {
        'color': '#5A98EA',
      },
      'method': {
        'card': true,
        'netbanking': false,
        'wallet': false,
        'upi': false,
        'paylater': false,
        'emi': true,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Card Razorpay: $e');
    }
  }

  /// Opens Razorpay checkout for Wallets only
  void openWalletCheckout({
    required double amount,
    required String description,
    String? name,
    String? email,
    String? contact,
  }) {
    int amountInPaise = (amount * 100).toInt();

    var options = {
      'key': _keyId,
      'amount': amountInPaise,
      'name': 'Temple Management Payment',
      'description': description,
      'currency': 'INR',
      'timeout': 300,
      'prefill': {
        'name': name ?? '',
        'email': email ?? '',
        'contact': contact ?? '',
      },
      'theme': {
        'color': '#5A98EA',
      },
      'method': {
        'card': false,
        'netbanking': false,
        'wallet': true,
        'upi': false,
        'paylater': false,
        'emi': false,
      },
      'external': {
        'wallets': ['paytm', 'phonepe', 'amazonpay', 'mobikwik', 'freecharge', 'airtel_money', 'ola_money', 'jio_money'],
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Wallet Razorpay: $e');
    }
  }

  /// Opens Razorpay checkout for Net Banking only
  void openNetBankingCheckout({
    required double amount,
    required String description,
    String? name,
    String? email,
    String? contact,
  }) {
    int amountInPaise = (amount * 100).toInt();

    var options = {
      'key': _keyId,
      'amount': amountInPaise,
      'name': 'Temple Management Payment',
      'description': description,
      'currency': 'INR',
      'timeout': 300,
      'prefill': {
        'name': name ?? '',
        'email': email ?? '',
        'contact': contact ?? '',
      },
      'theme': {
        'color': '#5A98EA',
      },
      'method': {
        'card': false,
        'netbanking': true,
        'wallet': false,
        'upi': false,
        'paylater': false,
        'emi': false,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Net Banking Razorpay: $e');
    }
  }

  void dispose() {
    _razorpay.clear();
  }
}
