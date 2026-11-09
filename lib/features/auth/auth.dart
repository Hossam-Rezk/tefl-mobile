import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/core.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final lang = ref.watch(localeProvider).languageCode;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Spacer(),
            CircleAvatar(
              radius: 52,
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.child_friendly_rounded, size: 56, color: scheme.primary),
            ),
            const SizedBox(height: 24),
            Text(l.appName, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(l.tagline, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text(l.chooseLanguage, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'ar', label: Text(l.arabic)),
                ButtonSegment(value: 'en', label: Text(l.english)),
              ],
              selected: {lang},
              onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: () => context.push('/sign-up'), child: Text(l.getStarted)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => context.push('/sign-in'), child: Text(l.haveAccount)),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () {
                ref.read(guestProvider.notifier).state = true;
                context.go('/');
              },
              child: Text(l.continueGuest),
            ),
          ]),
        ),
      ),
    );
  }
}

String? _validateEmail(BuildContext c, String? v) {
  if (v == null || v.trim().isEmpty) return c.l.required;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? null : c.l.invalidEmail;
}

String? _validatePassword(BuildContext c, String? v) {
  if (v == null || v.isEmpty) return c.l.required;
  return v.length < 8 ? c.l.tooShort : null;
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await db.auth.signInWithPassword(email: _email.text.trim(), password: _password.text);
      ref.read(guestProvider.notifier).state = false;
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email_not_confirmed') {
        final email = _email.text.trim();
        unawaited(db.auth.resend(type: OtpType.signup, email: email).catchError((_) => ResendResponse()));
        context.push('/verify-email', extra: email);
      } else {
        context.toast(context.l.invalidLogin);
      }
    } catch (_) {
      if (mounted) context.toast(context.l.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.signIn)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.email), validator: (v) => _validateEmail(context, v)),
          const SizedBox(height: 16),
          TextFormField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: l.password), validator: (v) => _validatePassword(context, v)),
          const SizedBox(height: 24),
          FilledButton(onPressed: _busy ? null : _submit, child: Text(l.signIn)),
        ]),
      ),
    );
  }
}

/// Confirms a new account with the code emailed by Supabase Auth.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});
  final String email;
  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends ConsumerState<VerifyEmailScreen> {
  static const _cooldown = 60;
  final _code = TextEditingController();
  Timer? _timer;
  int _wait = _cooldown;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _wait = _cooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_wait <= 1) t.cancel();
      setState(() => _wait--);
    });
  }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (code.length < 6) {
      context.toast(context.l.codeInvalid);
      return;
    }
    setState(() => _busy = true);
    try {
      // On success the auth listener in the router moves the user to Home.
      await db.auth.verifyOTP(type: OtpType.signup, email: widget.email, token: code);
      ref.read(guestProvider.notifier).state = false;
    } on AuthException {
      if (mounted) context.toast(context.l.codeInvalid);
    } catch (_) {
      if (mounted) context.toast(context.l.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final sent = context.l.codeResent;
    final failure = context.l.genericError;
    try {
      await db.auth.resend(type: OtpType.signup, email: widget.email);
      if (!mounted) return;
      context.toast(sent);
      _startCooldown();
    } catch (_) {
      if (mounted) context.toast(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.verifyTitle)),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        CircleAvatar(radius: 40, backgroundColor: scheme.primaryContainer, child: Icon(Icons.mark_email_read_outlined, size: 40, color: scheme.primary)),
        const SizedBox(height: 20),
        Text(l.verifyBody, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 4),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(widget.email, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 24),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 10,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(letterSpacing: 8, fontWeight: FontWeight.w700),
            decoration: InputDecoration(hintText: l.codeLabel, counterText: ''),
            onSubmitted: (_) => _verify(),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _busy ? null : _verify, child: Text(l.verify)),
        const SizedBox(height: 8),
        TextButton(onPressed: _wait > 0 ? null : _resend, child: Text(_wait > 0 ? l.resendIn(_wait) : l.resend)),
      ]),
    );
  }
}

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});
  @override
  ConsumerState<SignUpScreen> createState() => _SignUpState();
}

class _SignUpState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _consent = false;
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_consent) {
      context.toast(context.l.consentRequired);
      return;
    }
    setState(() => _busy = true);
    try {
      final res = await db.auth.signUp(
        email: _email.text.trim(),
        password: _password.text,
        data: {
          'full_name': _name.text.trim(),
          'language': ref.read(localeProvider).languageCode,
          'privacy_consent': true,
        },
      );
      ref.read(guestProvider.notifier).state = false;
      if (!mounted) return;
      if (res.session == null) {
        // Supabase hides existing accounts by returning a user with no identities.
        if (res.user?.identities?.isEmpty ?? false) {
          context.toast(context.l.accountExists);
          context.pushReplacement('/sign-in');
        } else {
          context.pushReplacement('/verify-email', extra: _email.text.trim());
        }
      }
    } on AuthException catch (e) {
      if (mounted) context.toast(e.message);
    } catch (_) {
      if (mounted) context.toast(context.l.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.signUp)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          TextFormField(controller: _name, decoration: InputDecoration(labelText: l.fullName), validator: (v) => (v == null || v.trim().isEmpty) ? l.required : null),
          const SizedBox(height: 16),
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.email), validator: (v) => _validateEmail(context, v)),
          const SizedBox(height: 16),
          TextFormField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: l.password, helperText: l.passwordHint), validator: (v) => _validatePassword(context, v)),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: _consent,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l.consent, style: Theme.of(context).textTheme.bodySmall),
            onChanged: (v) => setState(() => _consent = v ?? false),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (c) => AlertDialog(title: Text(l.privacyPolicy), content: Text(l.privacyBody), actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(MaterialLocalizations.of(c).okButtonLabel))]),
              ),
              child: Text(l.privacyPolicy),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _busy ? null : _submit, child: Text(l.signUp)),
        ]),
      ),
    );
  }
}
