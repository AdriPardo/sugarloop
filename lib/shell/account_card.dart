import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:sugarloop/online/online_models.dart';
import 'package:sugarloop/services/sugar_services.dart';
import 'package:sugarloop/shell/strings.dart';
import 'package:sugarloop/shell/sugar_colors.dart';
import 'package:sugarloop/shell/sugar_dialog.dart';
import 'package:sugarloop/shell/sugar_primary_button.dart';
import 'package:sugarloop/shell/sugar_widgets.dart';

/// Explains what joining the rankings sends. True when the player joins.
Future<bool> showRankingsConsentDialog(BuildContext context) async {
  final Strings s = Strings.of(context);
  final bool? join = await showSugarDialog<bool>(
    context,
    dismissible: false,
    builder: (BuildContext context) => SugarDialog(
      icon: Icons.emoji_events_rounded,
      color: SugarColors.sun,
      title: s.rankings,
      message: s.rankingsConsentBody,
      actions: <SugarDialogAction>[
        SugarDialogAction(
          label: s.rankingsJoin,
          icon: Icons.emoji_events_rounded,
          tone: ButtonTone.sun,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        SugarDialogAction(
          label: s.notNow,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    ),
  );
  return join == true;
}

const ButtonTone _appleTone = ButtonTone(
  Color(0xFFFFFFFF),
  Color(0xFFF0C8D6),
  Color(0xFF000000),
);

const ButtonTone _googleTone = ButtonTone(
  Color(0xFF131314),
  Color(0xFF000000),
  Color(0xFFE3E3E3),
);

/// A round white badge with the G, drawn here since no logo is bundled.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontSize: 16,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}

/// Player name, Google and Apple sign-in, sign out, and account deletion.
class AccountCard extends StatelessWidget {
  const AccountCard({required this.services, super.key});

  final SugarServices services;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        services.online,
        services.progress,
      ]),
      builder: (BuildContext context, Widget? child) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final Strings s = Strings.of(context);
    final AccountInfo? account = services.online.account;
    final Set<AccountProvider> offered = services.online.signInProviders;
    const TextStyle body = TextStyle(
      color: SugarColors.mist,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.35,
    );
    final Widget rankingsSwitch = Switch(
      value: services.rankingsOptedIn,
      onChanged: (bool on) => unawaited(_setRankings(context, on)),
    );
    if (!services.rankingsOptedIn) {
      return SugarCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.emoji_events_rounded, color: SugarColors.sun),
                const SizedBox(width: 8),
                Expanded(child: Text(s.rankings, style: body)),
                rankingsSwitch,
              ],
            ),
            const SizedBox(height: 6),
            Text(
              services.progress.save.rankingsEverOn
                  ? s.rankingsConsentBody
                  : s.rankingsOff,
              style: body,
            ),
            if (services.progress.save.rankingsEverOn) ...<Widget>[
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: SugarColors.coral),
                onPressed: () => unawaited(_deleteOnline(context)),
                child: Text(s.deleteOnlineData),
              ),
            ],
          ],
        ),
      );
    }
    if (account == null) {
      return SugarCard(
        child: Row(
          children: <Widget>[
            Expanded(child: Text(s.offlineRankings, style: body)),
            rankingsSwitch,
          ],
        ),
      );
    }
    final String providerName =
        account.providers.contains(AccountProvider.apple) ? 'Apple' : 'Google';
    final List<AccountProvider> missing = <AccountProvider>[
      for (final AccountProvider p in <AccountProvider>[
        AccountProvider.apple,
        AccountProvider.google,
      ])
        if (offered.contains(p) && !account.providers.contains(p)) p,
    ];
    return SugarCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(s.rankings, style: body)),
              rankingsSwitch,
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Icon(Icons.person_rounded, color: SugarColors.sun),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SugarColors.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => unawaited(_editName(context, account.name)),
                child: Text(s.editName),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            account.linked ? s.linkedAccount(providerName) : s.guestAccount,
            style: body,
          ),
          if (!account.linked && offered.isEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(s.signInSoon, style: body),
          ],
          if (!account.linked)
            for (final AccountProvider provider in missing) ...<Widget>[
              const SizedBox(height: 10),
              // Apple and Google ask for their own button styles: Apple's
              // white button on dark screens, Google's dark one with the G.
              ChunkyButton(
                label: provider == AccountProvider.apple
                    ? s.signInApple
                    : s.signInGoogle,
                icon: provider == AccountProvider.apple
                    ? Icons.apple_rounded
                    : null,
                leading: provider == AccountProvider.google
                    ? const _GoogleMark()
                    : null,
                tone: provider == AccountProvider.apple
                    ? _appleTone
                    : _googleTone,
                height: 50,
                fontSize: 16,
                onPressed: () => unawaited(_signIn(context, provider)),
              ),
            ],
          if (account.linked) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: <Widget>[
                TextButton(
                  onPressed: () => unawaited(_signOut(context)),
                  child: Text(s.signOut),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: SugarColors.coral,
                  ),
                  onPressed: () => unawaited(_delete(context)),
                  child: Text(s.deleteAccount),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _setRankings(BuildContext context, bool on) async {
    if (on && !await showRankingsConsentDialog(context)) {
      return;
    }
    await services.setRankingsConsent(on);
  }

  Future<void> _deleteOnline(BuildContext context) async {
    final Strings s = Strings.of(context);
    final bool? ok = await _confirm(
      context,
      s.deleteOnlineData,
      s.deleteOnlineDataWarning,
      destructive: true,
      icon: Icons.cloud_off_rounded,
    );
    if (ok != true) {
      return;
    }
    final bool deleted = await services.deleteOnlineData();
    if (context.mounted) {
      _toast(context, deleted ? s.accountDeleted : s.somethingFailed);
    }
  }

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _signIn(BuildContext context, AccountProvider provider) async {
    final Strings s = Strings.of(context);
    final LinkOutcome outcome = await services.signIn(provider);
    if (!context.mounted) {
      return;
    }
    if (outcome == LinkOutcome.failed) {
      _toast(context, s.signInFailed);
    } else if (outcome != LinkOutcome.cancelled) {
      _toast(context, s.signedIn);
    }
  }

  Future<void> _signOut(BuildContext context) async {
    final Strings s = Strings.of(context);
    final bool? ok = await _confirm(
      context,
      s.signOut,
      s.signOutWarning,
      icon: Icons.logout_rounded,
    );
    if (ok == true) {
      await services.uploadSaveNow();
      await services.online.signOut();
    }
  }

  Future<void> _delete(BuildContext context) async {
    final Strings s = Strings.of(context);
    final bool? ok = await _confirm(
      context,
      s.deleteAccount,
      s.deleteAccountWarning,
      destructive: true,
      icon: Icons.delete_forever_rounded,
    );
    if (ok != true) {
      return;
    }
    final bool deleted = await services.online.deleteAccount();
    if (context.mounted) {
      _toast(context, deleted ? s.accountDeleted : s.somethingFailed);
    }
  }

  Future<bool?> _confirm(
    BuildContext context,
    String title,
    String message, {
    required IconData icon,
    bool destructive = false,
  }) {
    final Strings s = Strings.of(context);
    // The safe choice is the big one; a destructive action sits below it
    // in coral so it is never hit by accident.
    return showSugarDialog<bool>(
      context,
      builder: (BuildContext context) => SugarDialog(
        icon: icon,
        color: destructive ? SugarColors.coral : SugarColors.sky,
        title: title,
        message: message,
        actions: destructive
            ? <SugarDialogAction>[
                SugarDialogAction(
                  label: s.cancel,
                  tone: ButtonTone.night,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                SugarDialogAction(
                  label: title,
                  tone: ButtonTone.coral,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ]
            : <SugarDialogAction>[
                SugarDialogAction(
                  label: title,
                  tone: ButtonTone.sky,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                SugarDialogAction(
                  label: s.cancel,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, String current) async {
    final String? error = await showSugarDialog<String>(
      context,
      builder: (BuildContext context) =>
          _NameDialog(services: services, initial: current),
    );
    if (error != null && context.mounted) {
      _toast(context, Strings.of(context).nameError(error));
    }
  }
}

/// Returns null when saved or dismissed, or the refusal reason.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.services, required this.initial});

  final SugarServices services;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final String? error = await widget.services.online.setName(
      _controller.text,
    );
    if (!mounted) {
      return;
    }
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = Strings.of(context).nameError(error);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Strings s = Strings.of(context);
    return SugarDialog(
      icon: Icons.badge_rounded,
      color: SugarColors.sun,
      title: s.playerName,
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 16,
        textAlign: TextAlign.center,
        textCapitalization: TextCapitalization.words,
        cursorColor: SugarColors.sun,
        style: const TextStyle(
          color: SugarColors.cream,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        decoration: sugarInputDecoration(errorText: _error),
        onSubmitted: (_) => unawaited(_save()),
      ),
      actions: <SugarDialogAction>[
        SugarDialogAction(
          label: s.save,
          icon: Icons.check_rounded,
          tone: ButtonTone.mint,
          onPressed: _busy ? null : () => unawaited(_save()),
        ),
        SugarDialogAction(
          label: s.cancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Asks which progress to keep when an account's and this phone's differ.
Future<void> showSaveConflictDialog(
  BuildContext context,
  SugarServices services,
) async {
  final conflict = services.saveConflict.value;
  if (conflict == null) {
    return;
  }
  final Strings s = Strings.of(context);
  final levels = services.progress.levels;
  SugarDialogAction option(
    BuildContext context,
    String title,
    int xp,
    int coins,
    bool useCloud,
  ) {
    return SugarDialogAction(
      label: '$title · ${s.progressSummary(levels.levelFor(xp), coins)}',
      icon: useCloud ? Icons.cloud_rounded : Icons.smartphone_rounded,
      tone: useCloud ? ButtonTone.sky : ButtonTone.night,
      onPressed: () {
        Navigator.of(context).pop();
        unawaited(services.resolveSaveConflict(useCloud: useCloud));
      },
    );
  }

  await showSugarDialog<void>(
    context,
    dismissible: false,
    builder: (BuildContext context) => SugarDialog(
      icon: Icons.sync_problem_rounded,
      color: SugarColors.sky,
      title: s.saveConflictTitle,
      message: s.saveConflictBody,
      actions: <SugarDialogAction>[
        option(
          context,
          s.cloudProgress,
          conflict.cloud.xp,
          conflict.cloud.coins,
          true,
        ),
        option(
          context,
          s.deviceProgress,
          conflict.local.xp,
          conflict.local.coins,
          false,
        ),
      ],
    ),
  );
}
