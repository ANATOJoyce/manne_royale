
import 'package:flutter/material.dart';

import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class PaiementScreen extends StatefulWidget {
  final int orderId;
  final double orderTotal;
  final int itemCount;
  final VoidCallback onBack;
  final VoidCallback onPaymentSuccess;

  const PaiementScreen({
    super.key,
    required this.orderId,
    required this.orderTotal,
    required this.itemCount,
    required this.onBack,
    required this.onPaymentSuccess,
  });

  @override
  State<PaiementScreen> createState() => _PaiementScreenState();
}

class _PaiementScreenState extends State<PaiementScreen> {
  bool isPersonal = true;
  bool isMobileMoney = false;
  bool isLoading = false;
  bool isLoadingWallet = true;

  String selectedProvider = 'tmoney';

  final TextEditingController phoneController =
      TextEditingController();

  double? walletBalance;

  static const Color darkGreen = Color(0xFF063B2B);
  static const Color lightBackground = Color(0xFFF8FAF7);

  double get orderTotal => widget.orderTotal;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  // ==================================================
  // RÉCUPÉRATION DU SOLDE
  // ==================================================

  Future<void> _loadWallet() async {
    if (isMobileMoney) return;

    setState(() {
      isLoadingWallet = true;
    });

    try {
      final response = await ApiService.getWallet(
        walletType: isPersonal ? 'personal' : 'business',
      );

      final balance = _extractBalance(response);

      if (!mounted) return;

      setState(() {
        walletBalance = balance;
        isLoadingWallet = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        walletBalance = null;
        isLoadingWallet = false;
      });
    }
  }

  double? _extractBalance(dynamic response) {
    if (response is! Map) return null;

    final map = Map<String, dynamic>.from(response);

    for (final key in [
      'balance',
      'available_balance',
      'wallet_balance',
      'solde',
    ]) {
      final value = map[key];

      if (value != null) {
        final parsed = double.tryParse(
          value.toString().replaceAll(',', '.'),
        );

        if (parsed != null) return parsed;
      }
    }

    for (final key in ['data', 'wallet', 'result']) {
      final nested = map[key];

      if (nested is Map) {
        final balance = _extractBalance(nested);
        if (balance != null) return balance;
      }
    }

    return null;
  }

  String _formatPrice(double value) {
    final rounded = value.round();
    final digits = rounded.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);

      final remaining = digits.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(' ');
      }
    }

    return '${buffer.toString()} F';
  }

  // ==================================================
  // PAIEMENT
  // ==================================================

  Future<void> _pay() async {
    if (isLoading) return;

    if (orderTotal <= 0) {
      _showMessage(
        'Le montant de la commande est invalide.',
        isError: true,
      );
      return;
    }

    if (isMobileMoney && phoneController.text.trim().isEmpty) {
      _showMessage(
        'Veuillez saisir le numéro de téléphone du paiement.',
        isError: true,
      );
      return;
    }

    if (!isMobileMoney && walletBalance == null) {
      _showMessage(
        'Impossible de récupérer le solde du portefeuille.',
        isError: true,
      );
      return;
    }

    if (!isMobileMoney && walletBalance! < orderTotal) {
      _showMessage(
        'Votre solde est insuffisant pour effectuer ce paiement.',
        isError: true,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiService.payOrder(
        orderId: widget.orderId,
        paymentMethod: isMobileMoney ? 'mobile_money' : 'wallet',
        walletType: isMobileMoney
            ? null
            : (isPersonal ? 'personal' : 'business'),
        provider: isMobileMoney ? selectedProvider : null,
        phone: isMobileMoney ? phoneController.text.trim() : null,
      );

      if (!mounted) return;

      final status = _extractPaymentStatus(response);

      if (_isFailedPayment(response, status)) {
        throw Exception(
          'Le paiement a été refusé. Veuillez réessayer.',
        );
      }

      if (_isPendingPayment(status)) {
        setState(() {
          isLoading = false;
        });

        _showMessage(
          'Paiement initié. En attente de confirmation.',
        );
        return;
      }

      setState(() {
        isLoading = false;
      });

      widget.onPaymentSuccess();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  String? _extractPaymentStatus(dynamic response) {
    if (response is! Map) return null;

    final map = Map<String, dynamic>.from(response);

    for (final key in ['status', 'payment_status']) {
      final value = map[key];

      if (value != null) {
        return value.toString().toLowerCase();
      }
    }

    for (final key in ['data', 'payment', 'result']) {
      final nested = map[key];

      if (nested is Map) {
        final status = _extractPaymentStatus(nested);
        if (status != null) return status;
      }
    }

    return null;
  }

  bool _isFailedPayment(dynamic response, String? status) {
    if (response is Map) {
      final map = Map<String, dynamic>.from(response);

      if (map['success'] == false) return true;
    }

    const failedStatuses = [
      'failed',
      'failure',
      'rejected',
      'refused',
      'cancelled',
      'canceled',
      'échec',
      'refusé',
    ];

    return status != null && failedStatuses.contains(status);
  }

  bool _isPendingPayment(String? status) {
    if (status == null) return false;

    const pendingStatuses = [
      'pending',
      'processing',
      'initiated',
      'initiated_payment',
      'en_attente',
    ];

    return pendingStatuses.contains(status);
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : darkGreen,
      ),
    );
  }

  // ==================================================
  // INTERFACE PRINCIPALE
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Container(
      color: lightBackground,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 17),
                    _buildPaymentMethodSelector(),
                    const SizedBox(height: 11),
                    if (!isMobileMoney) ...[
                      _buildAccountSelector(),
                      const SizedBox(height: 11),
                      _buildWallet(),
                      const SizedBox(height: 13),
                    ],
                    if (isMobileMoney) ...[
                      _buildMobileMoneyForm(),
                      const SizedBox(height: 13),
                    ],
                    _buildOrderSummary(),
                    const SizedBox(height: 13),
                    if (!isMobileMoney) ...[
                      _buildRecharge(),
                      const SizedBox(height: 13),
                    ],
                    _buildPayButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // EN-TÊTE
  // ==================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          AppBackButton(onPressed: widget.onBack),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'FINALISER LA COMMANDE',
              style: AppTextStyles.body.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // TITRE
  // ==================================================

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paiement',
          style: AppTextStyles.heading.copyWith(
            fontSize: 23,
            color: darkGreen,
          ),
        ),
        Text(
          'Paiement requis avant préparation.',
          style: AppTextStyles.body.copyWith(
            fontSize: 10,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Commande n° ${widget.orderId}',
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  // ==================================================
  // MODE DE PAIEMENT
  // ==================================================

  Widget _buildPaymentMethodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF2EA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _paymentMethodOption(
            'Portefeuille',
            false,
            Icons.account_balance_wallet_outlined,
          ),
          _paymentMethodOption(
            'Mobile Money',
            true,
            Icons.phone_android,
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodOption(
    String label,
    bool mobileMoney,
    IconData icon,
  ) {
    final selected = isMobileMoney == mobileMoney;

    return Expanded(
      child: GestureDetector(
        onTap: isLoading
            ? null
            : () {
                setState(() {
                  isMobileMoney = mobileMoney;
                });

                if (!mobileMoney) {
                  _loadWallet();
                }
              },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? darkGreen : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 9,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? darkGreen : AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // CHOIX DU PORTEFEUILLE
  // ==================================================

  Widget _buildAccountSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF2EA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildAccountOption('Personnel', true),
          _buildAccountOption('Business', false),
        ],
      ),
    );
  }

  Widget _buildAccountOption(String label, bool personal) {
    final selected = isPersonal == personal;

    return Expanded(
      child: GestureDetector(
        onTap: isLoading
            ? null
            : () {
                setState(() {
                  isPersonal = personal;
                });

                _loadWallet();
              },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 7,
                backgroundColor: selected
                    ? const Color(0xFFDDEEE2)
                    : Colors.transparent,
                child: Text(
                  personal ? 'P' : 'B',
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF18734D),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 10,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? darkGreen : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // PORTEFEUILLE
  // ==================================================

  Widget _buildWallet() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF086044), Color(0xFF003B2C)],
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPersonal ? 'MON PORTEFEUILLE' : 'PORTEFEUILLE BUSINESS',
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          if (isLoadingWallet)
            const SizedBox(
              height: 29,
              width: 29,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          else
            Text(
              walletBalance == null
                  ? 'Solde indisponible'
                  : _formatPrice(walletBalance!),
              style: const TextStyle(
                fontSize: 21,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          const Text(
            'Solde disponible',
            style: TextStyle(fontSize: 9, color: Colors.white70),
          ),
          const SizedBox(height: 11),
          Container(height: 0.5, color: Colors.white30),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Après paiement',
                style: TextStyle(fontSize: 9, color: Colors.white70),
              ),
              Text(
                walletBalance == null
                    ? '--'
                    : _formatPrice(walletBalance! - orderTotal),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFE8C77D),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================================================
  // PAIEMENT MOBILE MONEY
  // ==================================================

  Widget _buildMobileMoneyForm() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choisir un opérateur',
            style: AppTextStyles.body.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _providerOption(
                  'T-Money',
                  'tmoney',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _providerOption(
                  'Flooz',
                  'flooz',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Numéro de téléphone',
            style: AppTextStyles.body.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: 'Ex. : 90 00 00 00',
              prefixIcon: const Icon(
                Icons.phone_android,
                color: AppColors.olive,
                size: 19,
              ),
              filled: true,
              fillColor: lightBackground,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _providerOption(String label, String provider) {
    final selected = selectedProvider == provider;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () {
              setState(() {
                selectedProvider = provider;
              });
            },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFE5F1E9)
              : lightBackground,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? darkGreen : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected)
              const Icon(
                Icons.check_circle,
                size: 14,
                color: darkGreen,
              ),
            if (selected) const SizedBox(width: 5),
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // RÉCAPITULATIF DE LA COMMANDE
  // ==================================================

  Widget _buildOrderSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Votre commande',
          style: AppTextStyles.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _summaryLine('Commande', '#${widget.orderId}'),
              const Divider(height: 14, color: AppColors.border),
              _summaryLine(
                '${widget.itemCount} repas',
                _formatPrice(orderTotal),
              ),
              const Divider(height: 14, color: AppColors.border),
              _summaryLine('Point de remise', 'Adresse confirmée'),
              const SizedBox(height: 6),
              _summaryLine('Frais éventuels', 'À confirmer'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            color: AppColors.muted,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: darkGreen,
          ),
        ),
      ],
    );
  }

  // ==================================================
  // RECHARGEMENT
  // ==================================================

  Widget _buildRecharge() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recharger mon portefeuille',
          style: AppTextStyles.body.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 29,
                height: 29,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5F1E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF168052),
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'T-Money · Flooz',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Options de rechargement',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 8,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                color: Color(0xFF168052),
                size: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================================================
  // BOUTON PAYER
  // ==================================================

  Widget _buildPayButton() {
    return Column(
      children: [
        Center(
          child: Text(
            'Total final présenté avant débit',
            style: AppTextStyles.body.copyWith(
              fontSize: 8,
              color: AppColors.muted,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: isLoading ? null : _pay,
            style: ElevatedButton.styleFrom(
              backgroundColor: darkGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  darkGreen.withValues(alpha: 0.5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Payer ${_formatPrice(orderTotal)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
