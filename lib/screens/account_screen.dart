import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/screens/plan_screen.dart';
import 'package:netflix_app/services/my_list_service.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/widgets/continue_watching_row.dart';
import 'package:netflix_app/widgets/movie_row.dart';
import 'package:netflix_app/widgets/profile_avatar.dart';

/// "My Nightreel" tab: the profile, its lists, the plan and sign out.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _cancelPlan(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cancel your plan?"),
        content: const Text(
          "You'll need to pick a plan again to keep watching. Your profiles "
          "and lists stay saved.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Keep plan"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Cancel plan"),
          ),
        ],
      ),
    );
    if (confirmed == true) await Session.instance.setPlan(null);
  }

  @override
  Widget build(BuildContext context) {
    final session = Session.instance;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: session,
          builder: (context, _) {
            final account = session.account;
            final profile = session.profile;
            // Both are empty for a moment while signing out.
            if (account == null || profile == null) {
              return const SizedBox.shrink();
            }
            return ListView(
              padding: const EdgeInsets.only(top: 20, bottom: 32),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
                    children: [
                      ProfileAvatar(profile: profile, size: 60),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              account.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(color: AppColors.greyText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const ContinueWatchingRow(),
                _watchLater(),
                const SizedBox(height: 24),
                const Divider(color: AppColors.outline, height: 1),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text("${session.plan.label} plan"),
                  subtitle: Text(session.plan.features.first),
                  trailing: const Text(
                    "Change",
                    style: TextStyle(color: AppColors.accent, fontSize: 14),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const PlanScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.switch_account_outlined),
                  title: const Text("Switch or edit profiles"),
                  onTap: session.switchProfile,
                ),
                ListTile(
                  leading: const Icon(Icons.cancel_outlined),
                  title: const Text("Cancel plan"),
                  onTap: () => _cancelPlan(context),
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("Sign out"),
                  onTap: session.signOut,
                ),
                const Divider(color: AppColors.outline, height: 1),
                const Padding(
                  padding: EdgeInsets.fromLTRB(15, 16, 15, 0),
                  child: Text(
                    "This product uses the TMDB API but is not endorsed or "
                    "certified by TMDB. Free films are Blender Open Movies, "
                    "shared under Creative Commons Attribution. Nightreel is a "
                    "demo project and takes no payments.",
                    style: TextStyle(
                      color: AppColors.greyText,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _watchLater() {
    return ValueListenableBuilder<List<Movie>>(
      valueListenable: MyListService.instance.items,
      builder: (context, items, _) {
        if (items.isNotEmpty) {
          return MovieRow(title: "Watch Later", movies: items);
        }
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RowTitle("Watch Later"),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "Tap Watch Later on any title to save it here.",
                style: TextStyle(color: AppColors.greyText),
              ),
            ),
          ],
        );
      },
    );
  }
}
