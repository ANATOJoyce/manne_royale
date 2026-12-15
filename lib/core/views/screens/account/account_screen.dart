import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/auth/register_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _becomeDriver(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RegisterScreen(),
      ),
    );
  }

  void _logout(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('La déconnexion sera disponible prochainement.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mon compte',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Gérez vos informations personnelles.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.tint,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: AppColors.olive,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Utilisateur Manne Royale',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'client@manneroyale.com',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'MES INFORMATIONS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(height: 10),

              _accountOption(Icons.person_outline, 'Informations personnelles'),
              _accountOption(Icons.location_on_outlined, 'Mes adresses'),
              _accountOption(Icons.notifications_outlined, 'Notifications'),
              _accountOption(Icons.lock_outline, 'Sécurité et confidentialité'),
              _accountOption(Icons.help_outline, 'Aide et assistance'),

              const SizedBox(height: 20),

              const Text(
                'DEVENIR PARTENAIRE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(height: 10),

              _accountOption(
                Icons.delivery_dining,
                'Devenir livreur',
                onTap: () => _becomeDriver(context),
                color: AppColors.olive,
              ),

              const SizedBox(height: 12),

              _accountOption(
                Icons.logout,
                'Se déconnecter',
                color: AppColors.red,
                onTap: () => _logout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _accountOption(
    IconData icon,
    String title, {
    Color color = AppColors.ink,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 12,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}