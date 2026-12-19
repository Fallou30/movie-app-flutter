import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mdpCtrl = TextEditingController();
  bool _inscription = false;
  bool _chargement = false;
  bool _masquer = true;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _mdpCtrl.dispose();
    super.dispose();
  }

  void _info(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _chargement = true);

    final session = context.read<SessionProvider>();
    final erreur = _inscription
        ? await session.inscription(
            _nomCtrl.text.trim(), _emailCtrl.text.trim(), _mdpCtrl.text)
        : await session.connexion(_emailCtrl.text.trim(), _mdpCtrl.text);

    if (!mounted) return;
    setState(() => _chargement = false);
    if (erreur != null) _info(erreur);
    // En cas de succès, AuthGate affiche automatiquement l'application
  }

  Future<void> _mdpOublie() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      _info('Entrez votre email, puis touchez « Mot de passe oublié ».');
      return;
    }
    final erreur = await context.read<SessionProvider>().reinitialiser(email);
    if (!mounted) return;
    _info(erreur ?? 'Email de réinitialisation envoyé.');
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.movie_filter, size: 72, color: couleurs.primary),
                    const SizedBox(height: 12),
                    Text(
                      _inscription ? 'Créer un compte' : 'Connexion',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    if (_inscription) ...[
                      TextFormField(
                        controller: _nomCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nom affiché',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Entrez votre nom.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        return (t.contains('@') && t.contains('.'))
                            ? null
                            : 'Email invalide.';
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _mdpCtrl,
                      obscureText: _masquer,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_masquer
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _masquer = !_masquer),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? '6 caractères minimum.'
                          : null,
                      onFieldSubmitted: (_) => _valider(),
                    ),
                    if (!_inscription)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _mdpOublie,
                          child: const Text('Mot de passe oublié ?'),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _chargement ? null : _valider,
                      child: _chargement
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_inscription ? 'Créer mon compte' : 'Se connecter'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _chargement
                          ? null
                          : () => setState(() => _inscription = !_inscription),
                      child: Text(_inscription
                          ? 'J\'ai déjà un compte'
                          : 'Pas de compte ? S\'inscrire'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}