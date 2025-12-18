import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/payment/razorpay_payment_service.dart';
import '/payment/payment_success_page_widget.dart';
import '/pages/family_dashboard/family_dashboard_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'payment_details_page_model.dart';
export 'payment_details_page_model.dart';

class PaymentDetailsPageWidget extends StatefulWidget {
  const PaymentDetailsPageWidget({
    super.key,
    this.amount,
    this.description,
  });

  final double? amount;
  final String? description;

  static String routeName = 'PaymentDetailsPage';
  static String routePath = '/paymentDetailsPage';

  @override
  State<PaymentDetailsPageWidget> createState() =>
      _PaymentDetailsPageWidgetState();
}

class _PaymentDetailsPageWidgetState extends State<PaymentDetailsPageWidget> {
  late PaymentDetailsPageModel _model;
  late RazorpayPaymentService _paymentService;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PaymentDetailsPageModel());

    _model.upiIdController ??= TextEditingController();
    _model.upiIdFocusNode ??= FocusNode();
    _model.phoneController ??= TextEditingController();
    _model.phoneFocusNode ??= FocusNode();
    _model.nameController ??= TextEditingController();
    _model.nameFocusNode ??= FocusNode();
    _model.emailController ??= TextEditingController();
    _model.emailFocusNode ??= FocusNode();

    _model.amount = widget.amount ?? 100.0;
    _model.description = widget.description ?? 'Temple Donation';

    // Initialize Razorpay
    _paymentService = RazorpayPaymentService();
    _paymentService.init(
      onSuccess: _handlePaymentSuccess,
      onError: _handlePaymentError,
      onWallet: _handleExternalWallet,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSuccessPageWidget(
          paymentId: response.paymentId ?? '',
          amount: _model.amount,
          orderId: response.orderId,
        ),
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment Failed: ${response.message ?? 'Unknown error'}'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('External Wallet: ${response.walletName}'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _model.dispose();
    _paymentService.dispose();
    super.dispose();
  }

  void _initiatePayment() {
    switch (_model.selectedPaymentMethod) {
      case 'upi':
        _paymentService.openUPICheckout(
          amount: _model.amount,
          description: _model.description,
          name: _model.nameController?.text,
          email: _model.emailController?.text,
          contact: _model.phoneController?.text,
          upiId: _model.upiIdController?.text,
        );
        break;
      case 'card':
        _paymentService.openCardCheckout(
          amount: _model.amount,
          description: _model.description,
          name: _model.nameController?.text,
          email: _model.emailController?.text,
          contact: _model.phoneController?.text,
        );
        break;
      case 'wallet':
        _paymentService.openWalletCheckout(
          amount: _model.amount,
          description: _model.description,
          name: _model.nameController?.text,
          email: _model.emailController?.text,
          contact: _model.phoneController?.text,
        );
        break;
      case 'netbanking':
        _paymentService.openNetBankingCheckout(
          amount: _model.amount,
          description: _model.description,
          name: _model.nameController?.text,
          email: _model.emailController?.text,
          contact: _model.phoneController?.text,
        );
        break;
      default:
        _paymentService.openCheckout(
          amount: _model.amount,
          description: _model.description,
          name: _model.nameController?.text,
          email: _model.emailController?.text,
          contact: _model.phoneController?.text,
          prefillVpa: _model.upiIdController?.text,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: const Color(0xFFF1F4F8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF5A98EA),
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30,
            borderWidth: 1,
            buttonSize: 60,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            'Temple Management Payment',
            style: GoogleFonts.interTight(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          elevation: 2,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Amount Card
                _buildAmountCard(),

                // Payment Methods Section
                _buildPaymentMethodsSection(),

                // UPI Apps Section
                _buildUPIAppsSection(),

                // Customer Details Section
                _buildCustomerDetailsSection(),

                // Pay Button
                _buildPayButton(),

                const SizedBox(height: 24),

                // Secure Payment Badge
                _buildSecureBadge(),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5A98EA), Color(0xFF3D7CC9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5A98EA).withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.payment, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Text(
                'Payment Amount',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '₹',
                style: GoogleFonts.interTight(
                  fontSize: 32,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                ),
              ),
              Text(
                _model.amount.toStringAsFixed(0),
                style: GoogleFonts.interTight(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '.00',
                style: GoogleFonts.interTight(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _model.description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Payment Method',
            style: GoogleFonts.interTight(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF14181B),
            ),
          ),
          const SizedBox(height: 16),
          // Payment Method Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _buildPaymentMethodTile(
                'all',
                'All Methods',
                Icons.apps,
                const Color(0xFF5A98EA),
              ),
              _buildPaymentMethodTile(
                'upi',
                'UPI',
                Icons.account_balance_wallet,
                const Color(0xFF56913F),
              ),
              _buildPaymentMethodTile(
                'card',
                'Cards',
                Icons.credit_card,
                const Color(0xFFE91E63),
              ),
              _buildPaymentMethodTile(
                'netbanking',
                'Net Banking',
                Icons.account_balance,
                const Color(0xFF9C27B0),
              ),
              _buildPaymentMethodTile(
                'wallet',
                'Wallets',
                Icons.wallet,
                const Color(0xFFFF9800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    final isSelected = _model.selectedPaymentMethod == value;
    return InkWell(
      onTap: () {
        setState(() {
          _model.selectedPaymentMethod = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? color : const Color(0xFF57636C),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildUPIAppsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF56913F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.touch_app,
                  color: Color(0xFF56913F),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Pay using UPI Apps',
                style: GoogleFonts.interTight(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14181B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tap on any app icon to pay instantly',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF57636C),
            ),
          ),
          const SizedBox(height: 16),
          // UPI Apps Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildUPIAppIcon('PhonePe', '📱', const Color(0xFF5F259F), () => _openUPIApp('phonepe')),
                _buildUPIAppIcon('GPay', '🔵', const Color(0xFF4285F4), () => _openUPIApp('gpay')),
                _buildUPIAppIcon('Paytm', '💰', const Color(0xFF00BAF2), () => _openUPIApp('paytm')),
                _buildUPIAppIcon('CRED', '💳', const Color(0xFF1A1A1A), () => _openUPIApp('cred')),
                _buildUPIAppIcon('BHIM', '🏦', const Color(0xFF00A9A5), () => _openUPIApp('bhim')),
                _buildUPIAppIcon('Amazon', '📦', const Color(0xFFFF9900), () => _openUPIApp('amazonpay')),
                _buildUPIAppIcon('WhatsApp', '💬', const Color(0xFF25D366), () => _openUPIApp('whatsapp')),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // UPI ID Input
          Text(
            'Or pay using UPI ID',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF14181B),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _model.upiIdController,
            focusNode: _model.upiIdFocusNode,
            decoration: InputDecoration(
              hintText: 'Enter UPI ID (e.g., name@upi)',
              hintStyle: GoogleFonts.inter(
                color: const Color(0xFF9E9E9E),
              ),
              prefixIcon: const Icon(Icons.alternate_email, color: Color(0xFF5A98EA)),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF5A98EA), width: 2),
              ),
            ),
            style: GoogleFonts.inter(
              fontSize: 16,
              color: const Color(0xFF14181B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUPIAppIcon(String name, String emoji, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF57636C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openUPIApp(String appName) {
    // Open Razorpay with UPI intent for the specific app
    _paymentService.openCheckout(
      amount: _model.amount,
      description: _model.description,
      name: _model.nameController?.text,
      email: _model.emailController?.text,
      contact: _model.phoneController?.text,
      prefillVpa: _model.upiIdController?.text,
    );
  }

  Widget _buildCustomerDetailsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF5A98EA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person,
                  color: Color(0xFF5A98EA),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Customer Details (Optional)',
                style: GoogleFonts.interTight(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14181B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Name
          _buildTextField(
            controller: _model.nameController!,
            focusNode: _model.nameFocusNode!,
            label: 'Full Name',
            icon: Icons.person_outline,
            hint: 'Enter your name',
          ),
          const SizedBox(height: 12),
          // Email
          _buildTextField(
            controller: _model.emailController!,
            focusNode: _model.emailFocusNode!,
            label: 'Email Address',
            icon: Icons.email_outlined,
            hint: 'Enter your email',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          // Phone
          _buildTextField(
            controller: _model.phoneController!,
            focusNode: _model.phoneFocusNode!,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            hint: 'Enter 10-digit mobile number',
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF57636C),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              color: const Color(0xFF9E9E9E),
            ),
            prefixIcon: Icon(icon, color: const Color(0xFF5A98EA)),
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF5A98EA), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          style: GoogleFonts.inter(
            fontSize: 16,
            color: const Color(0xFF14181B),
          ),
        ),
      ],
    );
  }

  Widget _buildPayButton() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: FFButtonWidget(
        onPressed: _initiatePayment,
        text: 'Pay ₹${_model.amount.toStringAsFixed(0)} Now',
        icon: const Icon(
          Icons.lock,
          color: Colors.white,
          size: 20,
        ),
        options: FFButtonOptions(
          width: double.infinity,
          height: 60,
          padding: const EdgeInsets.all(8),
          color: const Color(0xFF56913F),
          textStyle: GoogleFonts.interTight(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          elevation: 4,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildSecureBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_user,
            color: Color(0xFF56913F),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Secured by Razorpay',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF57636C),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 16,
            color: const Color(0xFFE0E0E0),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.lock,
            color: Color(0xFF5A98EA),
            size: 18,
          ),
          const SizedBox(width: 4),
          Text(
            '256-bit SSL',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF57636C),
            ),
          ),
        ],
      ),
    );
  }
}
