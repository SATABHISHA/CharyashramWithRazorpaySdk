import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import 'payment_details_page_widget.dart' show PaymentDetailsPageWidget;
import 'package:flutter/material.dart';

class PaymentDetailsPageModel extends FlutterFlowModel<PaymentDetailsPageWidget> {
  /// State fields for stateful widgets in this page.

  // Selected payment method
  String selectedPaymentMethod = 'all'; // 'all', 'upi', 'card', 'netbanking', 'wallet'

  // State field(s) for UPI ID TextField widget.
  FocusNode? upiIdFocusNode;
  TextEditingController? upiIdController;
  String? Function(BuildContext, String?)? upiIdControllerValidator;

  // State field(s) for Phone Number TextField widget.
  FocusNode? phoneFocusNode;
  TextEditingController? phoneController;
  String? Function(BuildContext, String?)? phoneControllerValidator;

  // State field(s) for Name TextField widget.
  FocusNode? nameFocusNode;
  TextEditingController? nameController;
  String? Function(BuildContext, String?)? nameControllerValidator;

  // State field(s) for Email TextField widget.
  FocusNode? emailFocusNode;
  TextEditingController? emailController;
  String? Function(BuildContext, String?)? emailControllerValidator;

  // Amount
  double amount = 0.0;
  String description = 'Temple Donation';

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    upiIdFocusNode?.dispose();
    upiIdController?.dispose();
    phoneFocusNode?.dispose();
    phoneController?.dispose();
    nameFocusNode?.dispose();
    nameController?.dispose();
    emailFocusNode?.dispose();
    emailController?.dispose();
  }
}
