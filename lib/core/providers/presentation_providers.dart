import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/dashboard_snapshot_builder.dart';
import 'clock_provider.dart';
import 'domain_providers.dart';

final dashboardSnapshotProvider = Provider<AsyncValue<DashboardSnapshot?>>((ref) {
  final periodAsync = ref.watch(activePeriodStreamProvider);
  final envelopesAsync = ref.watch(activeEnvelopesStreamProvider);
  final settingsAsync = ref.watch(appSettingsStreamProvider);

  if (periodAsync.hasError) {
    return AsyncValue<DashboardSnapshot?>.error(
      periodAsync.error!,
      periodAsync.stackTrace!,
    );
  }
  if (envelopesAsync.hasError) {
    return AsyncValue<DashboardSnapshot?>.error(
      envelopesAsync.error!,
      envelopesAsync.stackTrace!,
    );
  }
  if (settingsAsync.hasError) {
    return AsyncValue<DashboardSnapshot?>.error(
      settingsAsync.error!,
      settingsAsync.stackTrace!,
    );
  }

  if (periodAsync.isLoading ||
      envelopesAsync.isLoading ||
      settingsAsync.isLoading) {
    return const AsyncValue<DashboardSnapshot?>.loading();
  }

  final period = periodAsync.value;
  if (period == null) {
    return const AsyncValue<DashboardSnapshot?>.data(null);
  }

  final snapshot = DashboardSnapshotBuilder.build(
    period: period,
    envelopes: envelopesAsync.requireValue,
    settings: settingsAsync.requireValue,
    today: ref.watch(clockProvider)(),
  );
  return AsyncValue<DashboardSnapshot?>.data(snapshot);
});
