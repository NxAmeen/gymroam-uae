import 'package:domain_models/domain_models.dart';
import 'package:localization/localization.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;

IconData amenityIcon(String code) => switch (code) {
  'weights' => LucideIcons.dumbbell,
  'cardio' => LucideIcons.heartPulse,
  'classes' => LucideIcons.users,
  'showers' => LucideIcons.showerHead,
  'parking' => LucideIcons.circleParking,
  'pool' => LucideIcons.waves,
  'sauna' => LucideIcons.thermometerSun,
  'prayer_room' => LucideIcons.moonStar,
  _ => LucideIcons.sparkles,
};

String emirateName(AppLocalizations l, Emirate e) => switch (e) {
  Emirate.abuDhabi => l.abuDhabi,
  Emirate.dubai => l.dubai,
  Emirate.sharjah => l.sharjah,
  Emirate.ajman => l.ajman,
  Emirate.ummAlQuwain => l.ummAlQuwain,
  Emirate.rasAlKhaimah => l.rasAlKhaimah,
  Emirate.fujairah => l.fujairah,
};

String amenityName(AppLocalizations l, String code) => switch (code) {
  'weights' => l.amenityWeights,
  'cardio' => l.amenityCardio,
  'classes' => l.amenityClasses,
  'showers' => l.amenityShowers,
  'parking' => l.amenityParking,
  'pool' => l.amenityPool,
  'sauna' => l.amenitySauna,
  'prayer_room' => l.amenityPrayerRoom,
  _ => code,
};

String tierName(AppLocalizations l, GymTier tier) =>
    tier == GymTier.premium ? l.tierPremium : l.tierStandard;

String statusName(AppLocalizations l, GymStatus status) => switch (status) {
  GymStatus.pending => l.statusPending,
  GymStatus.active => l.statusActive,
  GymStatus.suspended => l.statusSuspended,
};

String gymName(AppLocalizations l, Gym gym) =>
    l.localeName == 'ar' ? gym.nameAr : gym.nameEn;
