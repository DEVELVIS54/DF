// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../config/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/fx_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final email = auth.user?.email ?? '';
    const bg = Color(0xFF1C1C1C);
    const card = Color(0xFF262626);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text('Paramètres',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Divider(
              height: 0.5,
              thickness: 0.5,
              color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ── Compte ──────────────────────────────────────────────
          _SectionTitle('Compte'),
          _Tile(
            card: card,
            icon: Icons.person_outline,
            title: 'Email',
            subtitle: email,
          ),
          _Tile(
            card: card,
            icon: Icons.lock_outline,
            title: 'Changer le mot de passe',
            onTap: () => _showChangePwd(context),
          ),


          // ── Apparence ───────────────────────────────────────────
          _SectionTitle('Apparence'),
          _ThemeTile(card: card),

          // ── Données ─────────────────────────────────────────────
          _SectionTitle('Données'),
          _Tile(
            card: card,
            icon: Icons.delete_sweep_outlined,
            title: 'Supprimer toutes les conversations',
            titleColor: AppColors.rouge,
            onTap: () => _confirmDeleteAll(context),
          ),

          // ── À propos ────────────────────────────────────────────
          _SectionTitle('À propos'),
          _Tile(
            card: card,
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: '1.0.0',
          ),
          _Tile(
            card: card,
            icon: Icons.gavel_outlined,
            title: 'Mentions légales',
            onTap: () => _showMentions(context),
          ),
          _Tile(
            card: card,
            icon: Icons.shield_outlined,
            title: 'Avertissement juridique',
            onTap: () => _showDisclaimer(context),
          ),

          // ── Déconnexion ─────────────────────────────────────────
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () async {
                await context.read<AuthProvider>().deconnexion();
                if (!context.mounted) return;
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: AppColors.rouge.withValues(alpha: 0.4)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: AppColors.rouge, size: 18),
                    SizedBox(width: 8),
                    Text('Déconnexion',
                        style: TextStyle(
                            color: AppColors.rouge,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // ── Logo bas ────────────────────────────────────────────
          Center(
            child: Column(children: [
              FxLogo(size: 36, color: Colors.white.withValues(alpha: 0.15)),
              const SizedBox(height: 8),
              Text('FasoX IA',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.2),
                      fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }


  void _showChangePwd(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF262626),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          String? error;
          bool loading = false;
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Changer le mot de passe',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _PwdField(ctrl: oldCtrl, hint: 'Mot de passe actuel'),
              const SizedBox(height: 10),
              _PwdField(ctrl: newCtrl, hint: 'Nouveau mot de passe'),
              const SizedBox(height: 10),
              _PwdField(ctrl: confirmCtrl, hint: 'Confirmer le nouveau mot de passe'),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: const TextStyle(color: AppColors.rouge, fontSize: 12)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.or, foregroundColor: AppColors.noir),
                  onPressed: loading ? null : () async {
                    if (oldCtrl.text.isEmpty) {
                      setState(() => error = 'Entrez votre mot de passe actuel');
                      return;
                    }
                    if (newCtrl.text.length < 6) {
                      setState(() => error = 'Minimum 6 caractères');
                      return;
                    }
                    if (newCtrl.text != confirmCtrl.text) {
                      setState(() => error = 'Les mots de passe ne correspondent pas');
                      return;
                    }
                    setState(() { loading = true; error = null; });
                    try {
                      final api = ApiService(StorageService());
                      await api.post('/auth/change-password/', {
                        'old_password': oldCtrl.text,
                        'new_password': newCtrl.text,
                      });
                      if (!context.mounted) return;
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Mot de passe modifié avec succès'),
                          backgroundColor: Color(0xFF1B5E20)));
                    } on ApiException catch (e) {
                      setState(() {
                        loading = false;
                        error = e.statusCode == 400
                            ? 'Mot de passe actuel incorrect'
                            : 'Erreur serveur. Réessayez.';
                      });
                    } catch (_) {
                      setState(() { loading = false; error = 'Erreur de connexion'; });
                    }
                  },
                  child: loading
                      ? const SizedBox(height: 18, width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.noir))
                      : const Text('Confirmer'),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }

  void _confirmDeleteAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF262626),
        title: const Text('Supprimer tout',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'Toutes vos conversations seront supprimées définitivement.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler',
                  style: TextStyle(color: Colors.white54))),
          TextButton(
            onPressed: () async {
              final chat = context.read<ChatProvider>();
              for (final c in List.from(chat.conversations)) {
                await chat.deleteConversation(c.id);
              }
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Conversations supprimées')));
            },
            child: const Text('Supprimer',
                style: TextStyle(color: AppColors.rouge)),
          ),
        ],
      ),
    );
  }

  void _showMentions(BuildContext context) {
    _showSheet(context, 'Mentions légales',
        'FasoX IA est un assistant juridique basé sur l\'intelligence artificielle, conçu pour le contexte juridique du Burkina Faso.\n\nDéveloppé par SEBGO Elvis.\n\nToute reproduction ou utilisation commerciale sans autorisation est interdite.');
  }

  void _showDisclaimer(BuildContext context) {
    _showSheet(context, 'Avertissement juridique',
        'Les réponses fournies par FasoX IA sont générées par intelligence artificielle et ont une valeur indicative uniquement.\n\nElles ne constituent pas un avis juridique professionnel et ne remplacent pas la consultation d\'un avocat ou juriste qualifié.\n\nPour toute situation juridique importante, consultez un professionnel du droit.');
  }

  void _showSheet(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF262626),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(content,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.6)),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}

// ─── Widgets internes ────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Text(title,
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: .8)),
    );
  }
}

class _Tile extends StatelessWidget {
  final Color card;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _Tile({
    required this.card,
    required this.icon,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Material(
        color: card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Icon(icon,
                  color: titleColor ??
                      Colors.white.withValues(alpha: 0.6),
                  size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: titleColor ?? Colors.white,
                              fontSize: 14)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!,
                            style: TextStyle(
                                color:
                                Colors.white.withValues(alpha: 0.4),
                                fontSize: 12)),
                      ],
                    ]),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right,
                    color: Colors.white.withValues(alpha: 0.2), size: 18),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final Color card;
  const _ThemeTile({required this.card});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(builder: (context, tp, _) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        child: Container(
          decoration: BoxDecoration(
              color: card, borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Icon(Icons.palette_outlined,
                color: Colors.white.withValues(alpha: 0.6), size: 20),
            const SizedBox(width: 14),
            const Text('Thème',
                style: TextStyle(color: Colors.white, fontSize: 14)),
            const Spacer(),
            _ThemeChip(label: '☀', mode: ThemeMode.light, current: tp.mode,
                onTap: () => tp.setMode(ThemeMode.light)),
            const SizedBox(width: 6),
            _ThemeChip(label: '◐', mode: ThemeMode.system, current: tp.mode,
                onTap: () => tp.setMode(ThemeMode.system)),
            const SizedBox(width: 6),
            _ThemeChip(label: '☾', mode: ThemeMode.dark, current: tp.mode,
                onTap: () => tp.setMode(ThemeMode.dark)),
          ]),
        ),
      );
    });
  }
}

class _ThemeChip extends StatelessWidget {
  final String label;
  final ThemeMode mode;
  final ThemeMode current;
  final VoidCallback onTap;
  const _ThemeChip({required this.label, required this.mode,
    required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = current == mode;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? AppColors.or.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isActive ? AppColors.or : Colors.white.withValues(alpha: 0.15),
              width: 0.8),
        ),
        child: Text(label,
            style: TextStyle(
                color: isActive ? AppColors.or : Colors.white54,
                fontSize: 14)),
      ),
    );
  }
}

class _PwdField extends StatefulWidget {
  final TextEditingController ctrl;
  final String hint;
  const _PwdField({required this.ctrl, required this.hint});
  @override
  State<_PwdField> createState() => _PwdFieldState();
}
class _PwdFieldState extends State<_PwdField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.ctrl,
      obscureText: _obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
        filled: true,
        fillColor: const Color(0xFF1C1C1C),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white38, size: 18),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}