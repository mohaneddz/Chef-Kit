import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/authentication/login_page.dart';
import 'package:chefkit/views/screens/authentication/otp_verify_page.dart';
import 'package:chefkit/views/screens/home_page.dart';
import 'package:chefkit/views/widgets/google_sign_in_button.dart';
import 'package:chefkit/views/widgets/text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SingupPage extends StatefulWidget {
  const SingupPage({super.key});

  @override
  State<SingupPage> createState() => _SingupPageState();
}

class _SingupPageState extends State<SingupPage> {
  final TextEditingController fullnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _askingName = false;

  void _next() {
    final accepted = context.read<AuthCubit>().checkCredentials(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
    if (accepted) setState(() => _askingName = true);
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AuthCubit>().clearAuthFieldErrors();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final errors = context.watch<AuthCubit>().state.fieldErrors;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // A Google account needs no verification code or name step.
        if (!state.loading && state.user != null && !state.signedUp) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }

        // The server can reject the email only once the name is sent.
        if (_askingName &&
            (state.fieldErrors['email'] != null ||
                state.fieldErrors['password'] != null)) {
          setState(() => _askingName = false);
        }

        if (!state.loading &&
            state.signedUp &&
            state.error == null &&
            state.fieldErrors.isEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerifyPage(
                email: emailController.text.trim(),
                fromSignup: true,
              ),
            ),
          );
        }

        if (state.error != null &&
            !state.loading &&
            state.fieldErrors.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red[700],
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
      child: PopScope(
        canPop: !_askingName,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _askingName = false);
        },
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- Brand Section ---
                      const SizedBox(height: 20),
                      Image.asset(
                        Theme.of(context).brightness == Brightness.dark
                            ? 'assets/images/icon/logo-dark.webp'
                            : 'assets/images/icon/logo.webp',
                        height: 120, // Same size as login
                      ),
                      const SizedBox(height: 30),
                      Text(
                        _askingName
                            ? AppLocalizations.of(context)!.whatIsYourName
                            : AppLocalizations.of(context)!.createAccount,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleLarge?.color,
                          fontFamily: "Outfit",
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)!.joinUsSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontFamily: "Outfit",
                        ),
                      ),
                      const SizedBox(height: 48),

                      // --- Form Section ---
                      if (_askingName)
                        TextFieldWidget(
                          key: const ValueKey('name'),
                          controller: fullnameController,
                          hintText: AppLocalizations.of(context)!.fullName,
                          trailingIcon: Icons.person_outline,
                          errorText: errors["name"],
                          textColor:
                              Theme.of(context).textTheme.bodyLarge?.color ??
                              Colors.black87,
                          hintColor:
                              Theme.of(context).textTheme.bodySmall?.color ??
                              Colors.grey[500]!,
                          fillColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? Color(0xFF2A2A2A)
                              : const Color(0xFFF5F5F5),
                          borderColor: Colors.transparent,
                        )
                      else ...[
                        TextFieldWidget(
                          key: const ValueKey('email'),
                          controller: emailController,
                          hintText: AppLocalizations.of(context)!.emailAddress,
                          trailingIcon: Icons.email_outlined,
                          errorText: errors["email"],
                          textColor:
                              Theme.of(context).textTheme.bodyLarge?.color ??
                              Colors.black87,
                          hintColor:
                              Theme.of(context).textTheme.bodySmall?.color ??
                              Colors.grey[500]!,
                          fillColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? Color(0xFF2A2A2A)
                              : const Color(0xFFF5F5F5),
                          borderColor: Colors.transparent,
                        ),
                        const SizedBox(height: 16),
                        TextFieldWidget(
                          key: const ValueKey('password'),
                          controller: passwordController,
                          hintText: AppLocalizations.of(context)!.password,
                          trailingIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          errorText: errors["password"],
                          textColor:
                              Theme.of(context).textTheme.bodyLarge?.color ??
                              Colors.black87,
                          hintColor:
                              Theme.of(context).textTheme.bodySmall?.color ??
                              Colors.grey[500]!,
                          fillColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? Color(0xFF2A2A2A)
                              : const Color(0xFFF5F5F5),
                          borderColor: Colors.transparent,
                        ),
                      ],

                      const SizedBox(height: 40),

                      // --- Actions Section ---
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.red600.withOpacity(0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: context.watch<AuthCubit>().state.loading
                              ? null
                              : !_askingName
                              ? _next
                              : () => context.read<AuthCubit>().signup(
                                  fullnameController.text.trim(),
                                  emailController.text.trim(),
                                  passwordController.text.trim(),
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandDeep,
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          child: context.watch<AuthCubit>().state.loading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _askingName
                                      ? AppLocalizations.of(
                                          context,
                                        )!.createAccount
                                      : AppLocalizations.of(context)!.next,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Outfit",
                                  ),
                                ),
                        ),
                      ),

                      if (!_askingName) const GoogleSignInButton(),
                      const SizedBox(height: 22),

                      if (_askingName)
                        TextButton(
                          onPressed: () => setState(() => _askingName = false),
                          child: Text(AppLocalizations.of(context)!.back),
                        ),

                      // Toggle Link
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.alreadyHaveAccount,
                            style: TextStyle(
                              color: context.mutedText,
                              fontSize: 15,
                              fontFamily: "Outfit",
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pushReplacement(
                              context,
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        const LoginPage(),
                                transitionsBuilder:
                                    (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      );
                                    },
                                transitionDuration: const Duration(
                                  milliseconds: 200,
                                ),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.signIn,
                              style: TextStyle(
                                color: context.brandText,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                fontFamily: "Outfit",
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HomePage(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.continueAsGuest,
                                style: TextStyle(
                                  color: context.brandText,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: context.brandText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
