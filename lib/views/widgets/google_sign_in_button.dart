import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/common/google_identity.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (googleWebClientId.isEmpty) return const SizedBox.shrink();
    final loading = context.watch<AuthCubit>().state.loading;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: OutlinedButton(
        onPressed: loading
            ? null
            : () => context.read<AuthCubit>().loginWithGoogle(),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        child: Text(AppLocalizations.of(context)!.continueWithGoogle),
      ),
    );
  }
}
