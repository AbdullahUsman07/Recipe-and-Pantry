import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/spacing.dart';
import '../../data/app_providers.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/sample_data.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _runAuthAction(Future<void> Function() action) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      await action();
      if (!mounted) return;
      context.go('/home');
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    await _runAuthAction(() async {
      final auth = ref.read(authRepositoryProvider);
      final localGuest = ref.read(offlineGuestModeProvider);
      final localPantry = ref.read(localGuestPantryRepositoryProvider);
      final localItems =
          localGuest ? await localPantry.getAllOnce() : const <PantryItem>[];
      final pantry = ref.read(cloudPantryRepositoryProvider);
      var guestItems = const <PantryItem>[];
      if (_isRegister) {
        await auth.registerWithEmail(
          _emailController.text,
          _passwordController.text,
          _usernameController.text,
        );
      } else {
        final currentUser = auth.currentUser;
        // Read guest items before sign-in while still authorized for the guest UID.
        if (!localGuest && currentUser != null && currentUser.isAnonymous) {
          guestItems = await pantry.getAllOnce();
        }
        await auth.signInWithEmail(
          _emailController.text,
          _passwordController.text,
        );
      }

      if (localGuest) {
        await pantry.mergeItems(localItems);
        await localPantry.clearAll();
        await ref.read(offlineGuestModeProvider.notifier).disable();
      }

      if (guestItems.isNotEmpty) {
        await pantry.mergeItems(guestItems);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Merged ${guestItems.length} guest pantry item(s) into your account',
              ),
            ),
          );
        }
      }
    });
  }

  Future<void> _skipAsGuest() => _runAuthAction(() async {
        if (ref.read(offlineGuestModeProvider)) return;
        try {
          await ref.read(authRepositoryProvider).ensureGuestSession();
        } catch (_) {
          await ref.read(offlineGuestModeProvider.notifier).enable();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'You are using a local guest pantry. Sign in when online to sync it.',
                ),
              ),
            );
          }
        }
      });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Your account')),
      body: ScreenBody(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(Gap.l),
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Sign in')),
                  ButtonSegment(value: true, label: Text('Register')),
                ],
                selected: {_isRegister},
                onSelectionChanged: (val) => setState(() {
                  _isRegister = val.first;
                  _errorMessage = null;
                }),
              ),
              const SizedBox(height: Gap.l),
              if (_isRegister) ...[
                TextFormField(
                  controller: _usernameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'USERNAME',
                    hintText: 'Your name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a username'
                      : null,
                ),
                const SizedBox(height: Gap.m),
              ],
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'EMAIL',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) => (v == null || !v.trim().contains('@'))
                    ? 'Please enter a valid email containing @'
                    : null,
              ),
              const SizedBox(height: Gap.m),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'PASSWORD',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip:
                        _obscurePassword ? 'Show password' : 'Hide password',
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: (v) => (v == null || v.trim().length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: Gap.s),
              SizedBox(
                height: 20,
                child: _errorMessage != null
                    ? Text(
                        _errorMessage!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.error),
                      )
                    : null,
              ),
              const SizedBox(height: Gap.s),
              PrimaryButton(
                label: _loading
                    ? 'Please wait...'
                    : (_isRegister ? 'Create account' : 'Continue'),
                onPressed: _submit,
              ),
              const SizedBox(height: Gap.l),
              Container(
                padding: const EdgeInsets.all(Gap.m),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Guest session sync: Registering or signing in from a guest '
                  'session preserves and merges your pantry items automatically.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: Gap.m),
              TextButton(
                onPressed: _loading ? null : _skipAsGuest,
                child: const Text('Skip for now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}