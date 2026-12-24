import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/outlined_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:chefkit/views/screens/authentication/login_page.dart';
import 'package:chefkit/views/screens/authentication/singup_page.dart';

class OtpVerifyPage extends StatefulWidget {
  final String email;
  final bool fromSignup; // Track if arriving from signup or login
  const OtpVerifyPage({
    super.key,
    required this.email,
    this.fromSignup = false,
  });

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {
  final TextEditingController otpController = TextEditingController();
  int _cooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Start cooldown immediately since an OTP was just sent
    _startCooldown();
  }

  void _startCooldown() {
    setState(() {
      _cooldown = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_cooldown <= 0) {
        t.cancel();
      } else {
        setState(() {
          _cooldown -= 1;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.read<AuthCubit>();
    final code = otpController.text.trim();
    if (code.isEmpty) {
      _say(l10n.codeRequired);
      return;
    }
    await auth.verifyOtp(widget.email, code);
    if (!mounted || auth.state.loading) return;
    if (auth.state.error != null) {
      _say(l10n.codeRejected);
    } else if (!auth.state.needsOtp) {
      _say(l10n.emailVerified);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context)!;
    var isSent = false;
    try {
      final response = await http.post(
        Uri.parse('${context.read<AuthCubit>().baseUrl}/auth/resend'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': widget.email}),
      );
      isSent = response.statusCode == 200;
    } on Exception {
      isSent = false;
    }
    if (!mounted) return;
    _say(isSent ? l10n.codeResent : l10n.codeResendFailed);
    if (isSent) _startCooldown();
  }

  void _goBack() {
    context.read<AuthCubit>().resetOtpAndSignupState();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            widget.fromSignup ? const SingupPage() : const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = context.watch<AuthCubit>().state.loading;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.mark_email_unread_outlined,
                size: 56,
                color: context.brandText,
              ),
              const SizedBox(height: 20),
              Text(
                l10n.verifyEmailTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.verifyEmailMessage(widget.email),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: context.mutedText),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: otpController,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, letterSpacing: 6),
                onSubmitted: (_) => _verify(),
                decoration: outlinedField(
                  context,
                  label: l10n.verificationCode,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : _verify,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                child: isLoading
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.verifyAction),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _cooldown > 0 || isLoading ? null : _resend,
                child: Text(
                  _cooldown > 0
                      ? l10n.resendCodeIn(_cooldown)
                      : l10n.resendCode,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
