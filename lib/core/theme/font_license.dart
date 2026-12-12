import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

bool _registered = false;

/// Registers the Plus Jakarta Sans licence (SIL OFL 1.1) with the licence page.
void registerFontLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(
      'assets/fonts/PlusJakartaSans-LICENSE.txt',
    );
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans font'], text);
  });
}
