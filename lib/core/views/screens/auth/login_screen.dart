import 'package:flutter/material.dart';

import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/screens/accueil/accueil_screen.dart';
import 'package:manne_royale/core/views/screens/auth/register_screen.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_journee_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final phone = _phoneController.text.trim().replaceAll(RegExp(r'\s+'), '');

    try {
      // Connexion à l'API.
      // ApiService enregistre automatiquement le access_token.
      final response = await ApiService.login(
        phone: phone,
        password: _passwordController.text,
      );

      if (!mounted) return;

      final user = response['user'];

      if (user is! Map<String, dynamic>) {
        await ApiService.logout();

        throw Exception('Informations utilisateur absentes du serveur.');
      }

      // Le rôle est retourné par l'API dans user.role.
      final role = user['role']?.toString().toLowerCase();

      Widget destination;

      switch (role) {
        case 'client':
          destination = const AccueilScreen();
          break;

        case 'livreur':
          destination = const MaJourneeScreen();
          break;

        case 'admin':
        case 'livreur_cargo':
          await ApiService.logout();

          throw Exception(
            'Cet espace utilisateur n’est pas encore disponible.',
          );

        default:
          await ApiService.logout();

          throw Exception(
            'Rôle utilisateur inconnu. Contactez l’administration.',
          );
      }

      if (!mounted) return;

      // Suppression de l'écran de connexion dans l'historique.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => destination),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue chez La Manne Royale',
                  style: AppTextStyles.section.copyWith(
                    color: AppColors.authGreen,
                    fontSize: 20,
                    height: 1.25,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Votre déjeuner, réservé avant la production.',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 14),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F2E8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1 000 repas. Une journée orchestrée.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.authGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Réservez tôt, bénéficiez du prix du moment.',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 11,
                          color: AppColors.authGreen,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                _buildLabel('Téléphone'),

                const SizedBox(height: 5),

                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: AppTextStyles.body,
                  decoration: _inputDecoration(hint: '+228 90 00 00 00'),
                  validator: (value) {
                    final phone = (value ?? '').replaceAll(RegExp(r'\s+'), '');

                    if (phone.isEmpty) {
                      return 'Veuillez saisir votre téléphone';
                    }

                    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
                      return 'Format international invalide (+228...)';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                _buildLabel('Mot de passe'),

                const SizedBox(height: 5),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: AppTextStyles.body,
                  decoration: _inputDecoration(hint: 'Mot de passe').copyWith(
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 19,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez saisir votre mot de passe';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: 160,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.authGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Se connecter',
                            style: AppTextStyles.body.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 8),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Créer un compte',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.leaf,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: AppTextStyles.body.copyWith(color: AppColors.muted, fontSize: 11),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(
        color: AppColors.authGreen,
        fontSize: 11,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE7E2D8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE7E2D8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.authGreen, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.red),
      ),
    );
  }
}
