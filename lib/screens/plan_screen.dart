import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/plan.dart';
import 'package:netflix_app/services/session.dart';

/// Picks the plan after sign-up, and changes it later from the account page.
class PlanScreen extends StatefulWidget {
  /// The plan to select first, for example when a title needs Premium.
  final Plan? suggested;

  const PlanScreen({super.key, this.suggested});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final _session = Session.instance;
  late final Plan? _current = _session.account?.plan;
  late Plan _selected = widget.suggested ?? _current ?? Plan.standard;

  Future<void> _confirm() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final isChange = _current != null;
    await _session.setPlan(_selected);
    if (!isChange) return;
    if (mounted && navigator.canPop()) navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text("You're now on ${_selected.label}.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isChange = _current != null;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!isChange)
            TextButton(
              onPressed: _session.signOut,
              child: const Text("Sign out"),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                children: [
                  Text(
                    isChange ? "Change your plan" : "Choose your plan",
                    style: pageHeadingStyle,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "This is a demo, so no payment is taken. You can switch "
                    "at any time.",
                    style: TextStyle(color: AppColors.greyText, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  for (final plan in Plan.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PlanCard(
                        plan: plan,
                        selected: plan == _selected,
                        isCurrent: plan == _current,
                        onTap: () => setState(() => _selected = plan),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selected == _current ? null : _confirm,
                  child: Text(
                    _selected == _current
                        ? "This is your plan"
                        : "${isChange ? "Switch to" : "Start"} "
                            "${_selected.label}",
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final bool selected;
  final bool isCurrent;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: AppColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.cardBg,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The price drops below the name when the text is large.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(
                        isCurrent ? "${plan.label} (current)" : plan.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${plan.monthlyPrice} a month",
                        style: const TextStyle(color: AppColors.greyText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final feature in plan.features)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check,
                          size: 18,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
