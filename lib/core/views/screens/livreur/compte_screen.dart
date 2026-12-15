import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_journee_screen.dart';
import 'package:manne_royale/core/views/widgets/livreur_bottom_navigation.dart';

class CompteScreen extends StatefulWidget {
  const CompteScreen({super.key});

  @override
  State<CompteScreen> createState() => _CompteScreenState();
}

class _CompteScreenState extends State<CompteScreen> {
  String _nom = 'Livreur MANNE ROYALE';
  String _telephone = '+228 90 00 00 00';
  String _email = 'livreur@manneroyale.com';

  double _solde = 25000;

  final String _codeParrainage = 'MANNE2026';

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.olive,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatMoney(double value) {
    return '${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ' ')} FCFA';
  }

  // Modification du profil
  void _editProfile() {
    final nomController = TextEditingController(text: _nom);
    final telephoneController = TextEditingController(text: _telephone);
    final emailController = TextEditingController(text: _email);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Modifier mon profil',
            style: TextStyle(
              color: AppColors.olive,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _editField(nomController, 'Nom complet', Icons.person_outline),
                const SizedBox(height: 12),
                _editField(
                  telephoneController,
                  'Téléphone',
                  Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _editField(
                  emailController,
                  'Adresse e-mail',
                  Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Annuler',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.olive,
                foregroundColor: AppColors.white,
              ),
              onPressed: () {
                if (nomController.text.trim().isEmpty) return;

                setState(() {
                  _nom = nomController.text.trim();
                  _telephone = telephoneController.text.trim();
                  _email = emailController.text.trim();
                });

                Navigator.pop(dialogContext);
                _showMessage('Profil modifié avec succès.');
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  Widget _editField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.olive),
        filled: true,
        fillColor: AppColors.canvas,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  // Portefeuille
  void _openWallet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mon portefeuille',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Solde disponible',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 5),
              Text(
                _formatMoney(_solde),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.leaf,
                ),
                title: const Text('Simuler un versement'),
                subtitle: const Text('Ajouter 5 000 FCFA pour le test'),
                onTap: () {
                  setState(() => _solde += 5000);
                  Navigator.pop(context);
                  _showMessage('Versement simulé de 5 000 FCFA.');
                },
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  // Historique
  void _openHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Historique des activités',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(height: 20),
              _historyItem(
                Icons.check_circle,
                'Livraison effectuée',
                'Aujourd’hui · 10 repas livrés',
                '+ 2 500 FCFA',
              ),
              _historyItem(
                Icons.local_shipping_outlined,
                'Tournée terminée',
                'Hier · Zone Centre',
                'Terminée',
              ),
              _historyItem(
                Icons.account_balance_wallet_outlined,
                'Versement reçu',
                'Hier · Portefeuille',
                '+ 5 000 FCFA',
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Widget _historyItem(
    IconData icon,
    String title,
    String subtitle,
    String trailing,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.tint,
        child: Icon(icon, color: AppColors.olive),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: AppColors.muted),
      ),
      trailing: Text(
        trailing,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.olive,
        ),
      ),
    );
  }

  // Code promotionnel
  void _openPromotions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text(
          'Mes avantages',
          style: TextStyle(color: AppColors.olive),
        ),
        content: const Text(
          'Aucun code promotionnel disponible pour le moment. '
          'Les offres seront affichées ici.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Fermer',
              style: TextStyle(color: AppColors.olive),
            ),
          ),
        ],
      ),
    );
  }

  // Parrainage
  void _openReferral() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text(
          'Mon code de parrainage',
          style: TextStyle(color: AppColors.olive),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Partage ton code avec tes collègues.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _codeParrainage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: AppColors.olive,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _codeParrainage));
              Navigator.pop(dialogContext);
              _showMessage('Code de parrainage copié.');
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copier le code'),
          ),
        ],
      ),
    );
  }

  // Paramètres
  void _openSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Paramètres du compte',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: const Icon(Icons.lock_outline, color: AppColors.olive),
                title: const Text('Changer le mot de passe'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage(
                    'La modification du mot de passe sera bientôt disponible.',
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.olive,
                ),
                title: const Text('Notifications'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage('Paramètres de notifications.');
                },
              ),
              ListTile(
                leading: const Icon(Icons.language, color: AppColors.olive),
                title: const Text('Langue'),
                subtitle: const Text('Français'),
                onTap: () {
                  Navigator.pop(context);
                  _showMessage('Langue actuelle : Français.');
                },
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  // Déconnexion
  // Déconnexion
  void _logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Déconnexion',
          style: TextStyle(color: AppColors.olive, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Voulez-vous vraiment vous déconnecter de votre compte ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);

              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Mon compte',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 22),
            _buildSectionTitle('Mon espace'),
            const SizedBox(height: 12),
            _buildMenuItem(
              icon: Icons.history_rounded,
              title: 'Historique des activités',
              subtitle: 'Consultez vos livraisons et opérations',
              onTap: _openHistory,
            ),
            const SizedBox(height: 12),
            _buildMenuItem(
              icon: Icons.local_offer_outlined,
              title: 'Mes avantages',
              subtitle: 'Retrouvez vos offres et promotions',
              onTap: _openPromotions,
            ),
            const SizedBox(height: 12),
            _buildMenuItem(
              icon: Icons.card_giftcard_rounded,
              title: 'Parrainage',
              subtitle: 'Partagez votre code avec vos collègues',
              onTap: _openReferral,
            ),
            const SizedBox(height: 22),
            _buildSectionTitle('Préférences'),
            const SizedBox(height: 12),
            _buildMenuItem(
              icon: Icons.settings_outlined,
              title: 'Paramètres du compte',
              subtitle: 'Sécurité, notifications et langue',
              onTap: _openSettings,
            ),
            const SizedBox(height: 22),
            _buildLogout(),
          ],
        ),
      ),
      bottomNavigationBar: LivreurBottomNavigation(
        selectedIndex: 4,
        onTap: (index) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => MaJourneeScreen(initialIndex: index),
            ),
            (route) => false,
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.olive,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: _editProfile,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.white,
                    child: const Icon(
                      Icons.person_rounded,
                      size: 42,
                      color: AppColors.olive,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nom,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _telephone,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.edit_outlined,
                    color: AppColors.white,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          Container(height: 1, color: Colors.white30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mon portefeuille',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatMoney(_solde),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: _openWallet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: AppColors.olive,
                      size: 25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppColors.olive,
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.olive, size: 23),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogout() {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: _logout,
        borderRadius: BorderRadius.circular(14),
        child: const Padding(
          padding: EdgeInsets.all(15),
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 30, color: AppColors.red),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Déconnexion',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Se déconnecter de votre compte',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
