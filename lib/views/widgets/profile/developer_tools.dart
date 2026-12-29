import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/token_storage.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

/// Crash and token checks for the team. Only debug builds show these.
class DeveloperTools extends StatelessWidget {
  const DeveloperTools({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        leading: const Icon(Icons.bug_report_outlined),
        title: const Text('Test Crashlytics (Non-Fatal)'),
        onTap: () {
          FirebaseCrashlytics.instance.recordError(
            Exception('Test non-fatal error from Chef-Kit'),
            StackTrace.current,
            reason: 'Testing Crashlytics integration',
            fatal: false,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Non-fatal error sent to Crashlytics!'),
              backgroundColor: AppColors.red600,
            ),
          );
        },
      ),
      ListTile(
        leading: const Icon(Icons.warning_amber_rounded),
        title: const Text('Force Crash (CAUTION!)'),
        onTap: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Force Crash?'),
              content: const Text(
                'This will crash the app to test Crashlytics. '
                'The app will close immediately. Continue?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    FirebaseCrashlytics.instance.crash();
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Crash Now'),
                ),
              ],
            ),
          );
        },
      ),
      ListTile(
        leading: const Icon(Icons.token_outlined),
        title: const Text('Expire Token (Test Refresh)'),
        onTap: () async {
          // Set an INVALID token to simulate expiry (not delete it)
          // This triggers 401 response from backend, which triggers refresh
          await TokenStorage().saveAccessToken('expired_test_token');
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Token invalidated! Go to Favorites to test refresh.',
              ),
              backgroundColor: AppColors.orange,
            ),
          );
        },
      ),
    ],
  );
}
