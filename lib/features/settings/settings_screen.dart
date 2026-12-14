import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_info.dart';
import '../../core/data/app_data.dart';
import '../../core/format/app_number_format.dart';
import '../../core/format/currency_data.dart';
import '../../core/format/number_style.dart';
import '../../core/settings/settings_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/choice_segment.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/square_icon_button.dart';
import '../../l10n/app_localizations.dart';
import 'currency_picker.dart';
import 'data_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.settings;
    final f = context.numberFormat;
    final theme = Theme.of(context);

    final auto = AppNumberFormat.resolve(deviceLocale: _deviceTag(context));
    final currencyLabel = switch (settings.currency.kind) {
      CurrencyKind.auto =>
        f.currencyCode == null
            ? l10n.currencyAuto
            : l10n.currencyAutoValue(f.currencyCode!),
      CurrencyKind.none => l10n.currencyNoneValue,
      CurrencyKind.code =>
        '${settings.currency.code} · ${currencyByCode(settings.currency.code)?.name ?? ''}',
    };
    final styleLabel = settings.numberStyle == NumberStyle.auto
        ? l10n.numberFormatAutoValue(_exampleOf(auto))
        : '${_styleName(l10n, settings.numberStyle)} · '
              '${settings.numberStyle.example}';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: AppBarBackButton.leadingWidth,
        leading: const AppBarBackButton(),
        titleSpacing: Gap.s,
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.l),
        children: [
          SectionCard(
            title: l10n.settingsAppearance,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsTheme, style: theme.textTheme.labelLarge),
                const SizedBox(height: Gap.s),
                ChoiceSegment<ThemeMode>(
                  selected: settings.themeMode,
                  onChanged: settings.setThemeMode,
                  options: [
                    ChoiceOption(ThemeMode.system, l10n.themeSystem),
                    ChoiceOption(ThemeMode.light, l10n.themeLight),
                    ChoiceOption(ThemeMode.dark, l10n.themeDark),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.l),
          SectionCard(
            title: l10n.settingsNumbersCurrency,
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.settingsCurrency),
                  subtitle: Text(currencyLabel),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await showCurrencyPicker(
                      context,
                      current: settings.currency,
                      autoCode: auto.currencyCode,
                    );
                    if (picked != null) await settings.setCurrency(picked);
                  },
                ),
                ListTile(
                  title: Text(l10n.settingsNumberFormat),
                  subtitle: Text(styleLabel),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await _pickStyle(
                      context,
                      settings.numberStyle,
                      _exampleOf(auto),
                    );
                    if (picked != null) await settings.setNumberStyle(picked);
                  },
                ),
                ListTile(
                  title: Text(l10n.settingsDecimals),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Keep the digits readable but on one line at 360 dp.
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.3,
                          child: ChoiceSegment<int?>(
                            compact: true,
                            selected: settings.decimals,
                            onChanged: settings.setDecimals,
                            options: [
                              ChoiceOption<int?>(null, l10n.currencyAuto),
                              for (final d in const [0, 1, 2, 3, 4])
                                ChoiceOption<int?>(d, '$d'),
                            ],
                          ),
                        ),
                        if (settings.decimals == null) ...[
                          const SizedBox(height: Gap.s),
                          Text(l10n.decimalsAutoValue(f.currencyDigits)),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Gap.l),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.settingsPreview(
                        '${f.currencyAmount(1234567.89)} · ${f.signedPercent(12.5)}',
                      ),
                      key: const Key('settings-preview'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (AppDataScope.maybeOf(context) != null) ...[
            const SizedBox(height: Gap.l),
            const DataSection(),
          ],
          const SizedBox(height: Gap.l),
          SectionCard(
            title: l10n.settingsAbout,
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            child: Column(
              children: [
                const ListTile(
                  leading: BrandMark(size: 40),
                  title: Text(appName),
                  subtitle: _VersionText(),
                ),
                ListTile(
                  title: Text(l10n.privacyTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/privacy'),
                ),
                ListTile(
                  title: Text(l10n.aboutLicences),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: appName,
                    applicationIcon: const Padding(
                      padding: EdgeInsets.all(Gap.s),
                      child: BrandMark(size: 48),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Gap.l),
                  child: Text(
                    l10n.aboutPrivacy,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: Gap.l),
            SectionCard(
              padding: const EdgeInsets.symmetric(vertical: Gap.s),
              child: ListTile(
                leading: const Icon(Icons.widgets_outlined),
                title: Text(l10n.settingsGallery),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/gallery'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _deviceTag(BuildContext context) =>
    WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag();

/// `1,234,567.89`-style example for a format.
String _exampleOf(AppNumberFormat f) => f.amount(1234567.89, decimals: 2);

Future<NumberStyle?> _pickStyle(
  BuildContext context,
  NumberStyle current,
  String autoExample,
) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<NumberStyle>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in NumberStyle.values)
              ListTile(
                title: Text(_styleName(l10n, s)),
                subtitle: Text(s == NumberStyle.auto ? autoExample : s.example),
                trailing: s == current
                    ? Icon(
                        Icons.check,
                        color: Theme.of(ctx).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      ),
    ),
  );
}

String _styleName(AppLocalizations l10n, NumberStyle s) => switch (s) {
  NumberStyle.auto => l10n.numberStyleAuto,
  NumberStyle.us => l10n.numberStyleUs,
  NumberStyle.indian => l10n.numberStyleIndian,
  NumberStyle.german => l10n.numberStyleGerman,
  NumberStyle.french => l10n.numberStyleFrench,
  NumberStyle.swiss => l10n.numberStyleSwiss,
};

class _VersionText extends StatelessWidget {
  const _VersionText();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) {
        final info = snap.data;
        if (info == null) return const Text('');
        return Text(l10n.aboutVersion('${info.version} (${info.buildNumber})'));
      },
    );
  }
}
