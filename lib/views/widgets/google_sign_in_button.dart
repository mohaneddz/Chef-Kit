import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/common/google_identity.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (googleWebClientId.isEmpty) return const SizedBox.shrink();
    final loading = context.watch<AuthCubit>().state.loading;
    // Colours from Google's sign-in branding guidelines.
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: OutlinedButton.icon(
        onPressed: loading
            ? null
            : () => context.read<AuthCubit>().loginWithGoogle(),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: dark ? const Color(0xFF131314) : Colors.white,
          foregroundColor: dark
              ? const Color(0xFFE3E3E3)
              : const Color(0xFF1F1F1F),
          side: BorderSide(
            color: dark ? const Color(0xFF8E918F) : const Color(0xFF747775),
          ),
        ),
        icon: SvgPicture.asset(
          'assets/images/icon/google.svg',
          width: 20,
          height: 20,
          excludeFromSemantics: true,
        ),
        label: Text(AppLocalizations.of(context)!.continueWithGoogle),
      ),
    );
  }
}
