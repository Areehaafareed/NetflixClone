import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/account.dart';
import 'package:netflix_app/screens/plan_screen.dart';
import 'package:netflix_app/services/account_backend.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/widgets/profile_avatar.dart';

/// "Who's watching?" Also adds, renames and deletes profiles.
class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key});

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  final _session = Session.instance;
  bool _editing = false;
  bool _opening = false;

  Future<void> _open(Profile profile) async {
    if (_opening) return;
    if (!_session.canOpen(profile)) {
      _showPlanLimit();
      return;
    }
    setState(() => _opening = true);
    try {
      await _session.openProfile(profile);
    } on AccountException catch (e) {
      _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _add() async {
    if (!_session.canAddProfile) {
      _showPlanLimit();
      return;
    }
    final name = await _askName(title: "Add a profile", action: "Add");
    if (name == null) return;
    await _session.addProfile(name, _session.account!.profiles.length);
  }

  Future<void> _edit(Profile profile) async {
    final name = await _askName(
      title: "Edit profile",
      action: "Save",
      initial: profile.name,
      onDelete: () => _delete(profile),
    );
    if (name != null) await _session.renameProfile(profile, name);
  }

  Future<void> _delete(Profile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete ${profile.name}?"),
        content: const Text(
          "This also deletes the profile's Watch Later list and progress.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Keep"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirmed == true) await _session.deleteProfile(profile);
  }

  Future<String?> _askName({
    required String title,
    required String action,
    String initial = "",
    VoidCallback? onDelete,
  }) =>
      showDialog<String>(
        context: context,
        builder: (_) => _NameDialog(
          title: title,
          action: action,
          initial: initial,
          onDelete: onDelete,
        ),
      );

  void _showPlanLimit() {
    final plan = _session.plan;
    final count =
        plan.maxProfiles == 1 ? "1 profile" : "${plan.maxProfiles} profiles";
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${plan.label} includes $count."),
        action: SnackBarAction(
          label: "See plans",
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PlanScreen()),
          ),
        ),
      ),
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: _session.signOut,
            child: const Text("Sign out"),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _session,
          builder: (context, _) {
            final profiles = _session.account?.profiles ?? const [];
            final editing = _editing && profiles.isNotEmpty;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      profiles.isEmpty
                          ? "Add your first profile"
                          : "Who's watching?",
                      textAlign: TextAlign.center,
                      style: pageHeadingStyle,
                    ),
                    const SizedBox(height: 32),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 24,
                      runSpacing: 24,
                      children: [
                        for (final profile in profiles)
                          _tile(
                            label: profile.name,
                            onTap: () =>
                                editing ? _edit(profile) : _open(profile),
                            child: _avatar(profile, editing),
                          ),
                        if (!editing)
                          _tile(
                            label: "Add profile",
                            onTap: _add,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 36),
                    if (_opening)
                      const CircularProgressIndicator()
                    else if (profiles.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => setState(() => _editing = !editing),
                        icon: Icon(editing ? Icons.check : Icons.edit),
                        label: Text(editing ? "Done" : "Edit profiles"),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _avatar(Profile profile, bool editing) {
    final icon = editing
        ? Icons.edit
        : _session.canOpen(profile)
            ? null
            : Icons.lock;
    return Stack(
      fit: StackFit.expand,
      children: [
        ProfileAvatar(profile: profile, size: 100),
        if (icon != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
      ],
    );
  }

  Widget _tile({
    required String label,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 100,
        child: Column(
          children: [
            SizedBox.square(dimension: 100, child: child),
            const SizedBox(height: 10),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String title;
  final String action;
  final String initial;
  final VoidCallback? onDelete;

  const _NameDialog({
    required this.title,
    required this.action,
    required this.initial,
    this.onDelete,
  });

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Leaves room for the keyboard on small screens.
      scrollable: true,
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 16,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(labelText: "Name"),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete!();
            },
            child: const Text("Delete"),
          ),
        TextButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}
