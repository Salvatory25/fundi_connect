import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LocalizationHelpers {
  static String getLocalizedRegion(BuildContext context, String region) {
    final l10n = AppLocalizations.of(context);
    switch (region) {
      case 'Arusha': return l10n?.regionArusha ?? 'Arusha';
      case 'Dar es Salaam': return l10n?.regionDarEsSalaam ?? 'Dar es Salaam';
      case 'Kilimanjaro': return l10n?.regionKilimanjaro ?? 'Kilimanjaro';
      case 'Mwanza': return l10n?.regionMwanza ?? 'Mwanza';
      case 'Tanga': return l10n?.regionTanga ?? 'Tanga';
      case 'Mbeya': return l10n?.regionMbeya ?? 'Mbeya';
      case 'Morogoro': return l10n?.regionMorogoro ?? 'Morogoro';
      case 'Zanzibar': return l10n?.regionZanzibar ?? 'Zanzibar';
      default: return region;
    }
  }

  static String getLocalizedCategory(BuildContext context, String category) {
    final l10n = AppLocalizations.of(context);
    switch (category) {
      case 'Electrical': return l10n?.categoryElectrical ?? 'Electrical';
      case 'Plumbing': return l10n?.categoryPlumbing ?? 'Plumbing';
      case 'Carpentry': return l10n?.categoryCarpentry ?? 'Carpentry';
      case 'Mechanical': return l10n?.categoryMechanical ?? 'Mechanical';
      case 'ICT': return l10n?.categoryICT ?? 'ICT';
      case 'Electronics': return l10n?.categoryElectronics ?? 'Electronics';
      case 'Solar': return l10n?.categorySolar ?? 'Solar';
      case 'HVAC': return l10n?.categoryHVAC ?? 'HVAC';
      case 'Construction': return l10n?.categoryConstruction ?? 'Construction';
      default: return category;
    }
  }
}
