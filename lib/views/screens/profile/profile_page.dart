import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/locale/locale_cubit.dart';
import 'package:chefkit/blocs/profile/popups/language_popup.dart';
import 'package:chefkit/blocs/profile/profile_bloc.dart';
import 'package:chefkit/blocs/profile/profile_events.dart';
import 'package:chefkit/blocs/profile/profile_state.dart';
import 'package:chefkit/blocs/theme/theme_cubit.dart';
import 'package:chefkit/common/config.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/models/user_profile.dart';
import 'package:chefkit/domain/repositories/profile_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/authentication/login_page.dart';
import 'package:chefkit/views/screens/profile/comfort_page.dart';
import 'package:chefkit/views/screens/profile/credits_page.dart';
import 'package:chefkit/views/screens/profile/personal_info_page.dart';
import 'package:chefkit/views/screens/profile/security_page.dart';
import 'package:chefkit/views/screens/recipe/my_recipes_page.dart';
import 'package:chefkit/views/widgets/profile/developer_tools.dart';
import 'package:chefkit/views/widgets/profile/profile_stats.dart';
import 'package:chefkit/views/widgets/profile/user_avatar.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/views/widgets/header_backdrop.dart';
import 'package:chefkit/views/widgets/top_navbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthCubit>().state;
    final userId = auth.userId;
    return Scaffold(
      appBar: TopNavBar(
        title: l10n.profileTitle,
        subtitle: l10n.profileSubtitle,
        art: HeaderArt.chefHat,
      ),
      body: userId == null
          ? const _GuestProfile()
          : BlocProvider(
              create: (_) => ProfileBloc(
                repository: ProfileRepository(
                  baseUrl: AppConfig.baseUrl,
                  accessToken: auth.accessToken,
                ),
              )..add(LoadProfile(userId: userId)),
              child: _SignedInProfile(userId),
            ),
    );
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        _Identity(name: l10n.notLoggedIn, detail: l10n.guestProfileMessage),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          ),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
          ),
          child: Text(l10n.signIn),
        ),
        const _Preferences(),
      ],
    );
  }
}

class _SignedInProfile extends StatelessWidget {
  final String userId;

  const _SignedInProfile(this.userId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        if (profile != null) return _account(context, l10n, profile);
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return StateMessage(
          art: StateArt.offline,
          title: l10n.errorLoadingProfile,
          message: l10n.connectionIssueMessage,
          actionLabel: l10n.retry,
          onAction: () =>
              context.read<ProfileBloc>().add(LoadProfile(userId: userId)),
          otherActions: {l10n.logOut: () => _logOut(context)},
        );
      },
    );
  }

  static void _logOut(BuildContext context) {
    context.read<AuthCubit>().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _account(
    BuildContext context,
    AppLocalizations l10n,
    UserProfile profile,
  ) {
    void openWithProfile(Widget page) {
      final bloc = context.read<ProfileBloc>();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(value: bloc, child: page),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        _Identity(
          name: profile.name,
          detail: profile.email,
          photo: profile.avatarUrl,
        ),
        const SizedBox(height: 20),
        ProfileStats({
          if (profile.isChef) l10n.recipesCount: profile.recipesCount,
          l10n.followingCount: profile.followingCount,
          if (profile.isChef) l10n.followersCount: profile.followersCount,
        }),
        if (profile.isChef)
          _Section(l10n.chefsCorner, [
            _MenuItem(
              icon: Icons.restaurant_menu_rounded,
              title: l10n.myRecipes,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyRecipesPage()),
              ),
            ),
          ]),
        _Section(l10n.general, [
          _MenuItem(
            icon: Icons.person_outline_rounded,
            title: l10n.personalInfo,
            onTap: () => openWithProfile(const PersonalInfoPage()),
          ),
          _MenuItem(
            icon: Icons.security_outlined,
            title: l10n.security,
            onTap: () => openWithProfile(const SecurityPage()),
          ),
        ]),
        const _Preferences(),
        // Shown only when built with --dart-define=DEV_TOOLS=true.
        if (const bool.fromEnvironment('DEV_TOOLS'))
          const _Section('Developer', [DeveloperTools()]),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => _logOut(context),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.logout),
          label: Text(l10n.logOut),
        ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  final String name;
  final String detail;
  final String? photo;

  const _Identity({required this.name, required this.detail, this.photo});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      UserAvatar(url: photo, radius: 52),
      const SizedBox(height: 14),
      Text(
        name,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).textTheme.titleLarge?.color,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        detail,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, color: context.mutedText),
      ),
    ],
  );
}

class _Preferences extends StatelessWidget {
  const _Preferences();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _Section(l10n.preferences, [
      _MenuItem(
        icon: Icons.accessibility_new_rounded,
        title: l10n.makeItYours,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ComfortPage()),
        ),
      ),
      _MenuItem(
        icon: Icons.language_rounded,
        title: l10n.language,
        value: switch (context.watch<LocaleCubit>().state.languageCode) {
          'fr' => l10n.french,
          'ar' => l10n.arabic,
          _ => l10n.english,
        },
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => const LanguagePopup(),
        ),
      ),
      SwitchListTile(
        value: context.watch<ThemeCubit>().state == ThemeMode.dark,
        onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
        secondary: const Icon(Icons.dark_mode_outlined),
        activeTrackColor: AppColors.red600,
        activeThumbColor: Colors.white,
        title: Text(l10n.darkMode),
      ),
      _MenuItem(
        icon: Icons.description_outlined,
        title: l10n.credits,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreditsPage()),
        ),
      ),
    ]);
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const _Section(this.title, this.rows);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: context.cardSurface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Theme.of(context).dividerColor),
          ),
          child: Column(children: rows),
        ),
      ],
    ),
  );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: value == null
        ? null
        : Text(value!, style: TextStyle(color: context.mutedText)),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
