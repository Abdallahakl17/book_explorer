import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/localization/locale_cubit.dart';

/// Switches between English and Arabic. The layout flips to right to left on
/// its own once the locale changes.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.language,
      icon: const Icon(Icons.translate),
      onPressed: () => _showLanguageSheet(context),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCubit = context.read<LocaleCubit>();
    final currentCode = localeCubit.state.languageCode;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                title: Text(
                  l10n.chooseLanguage,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              ListTile(
                title: Text(l10n.languageEnglish),
                trailing: currentCode == LocaleCubit.english.languageCode
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  localeCubit.setLocale(LocaleCubit.english);
                },
              ),
              ListTile(
                title: Text(l10n.languageArabic),
                trailing: currentCode == LocaleCubit.arabic.languageCode
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  localeCubit.setLocale(LocaleCubit.arabic);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
