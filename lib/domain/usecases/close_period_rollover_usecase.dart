import '../../core/errors/app_exception.dart';
import '../contracts/i_envelope_repository.dart';
import '../contracts/i_period_repository.dart';
import '../contracts/i_reward_goal_repository.dart';
import '../entities/envelope_entity.dart';
import '../entities/reward_goal_entity.dart';

enum RolloverTargetType { rewardGoal, envelope }

class ClosePeriodRolloverUseCase {
  final IPeriodRepository periodRepository;
  final IEnvelopeRepository envelopeRepository;
  final IRewardGoalRepository rewardGoalRepository;

  const ClosePeriodRolloverUseCase({
    required this.periodRepository,
    required this.envelopeRepository,
    required this.rewardGoalRepository,
  });

  Future<int> execute({
    required String periodId,
    RolloverTargetType? targetType,
    String? targetId,
    DateTime? nowUtc,
  }) async {
    if ((targetType == null) != (targetId == null)) {
      throw const DomainValidationException(
        'Tipe tujuan dan ID tujuan rollover harus diisi bersamaan.',
      );
    }

    final period = await periodRepository.getById(periodId);
    if (period == null) {
      throw const DomainValidationException('Periode anggaran tidak ditemukan.');
    }
    if (period.isClosed) {
      throw const DomainValidationException('Periode anggaran ini sudah ditutup.');
    }

    final summaries = await envelopeRepository.getSummariesByPeriod(periodId);
    int surplus = 0;
    for (final s in summaries) {
      if (s.envelope.envelopeType == EnvelopeType.expense &&
          s.envelope.includeInSafeToSpend &&
          s.remaining > 0) {
        surplus += s.remaining;
      }
    }

    final closedAt = (nowUtc ?? DateTime.now()).toUtc();
    RewardGoalEntity? updatedGoal;
    EnvelopeEntity? updatedEnvelope;

    if (targetType != null && targetId != null) {
      switch (targetType) {
        case RolloverTargetType.rewardGoal:
          final goal = await rewardGoalRepository.getById(targetId);
          if (goal == null) {
            throw const DomainValidationException(
              'Target Self-Reward tidak ditemukan.',
            );
          }
          if (surplus > 0) {
            final nextSaved = goal.savedAmount + surplus;
            final achieved = goal.isAchieved || nextSaved >= goal.targetAmount;
            updatedGoal = goal.copyWith(
              savedAmount: nextSaved,
              isAchieved: achieved,
              achievedAt: goal.achievedAt ?? (achieved ? closedAt : null),
              updatedAt: closedAt,
            );
          }

        case RolloverTargetType.envelope:
          final env = await envelopeRepository.getById(targetId);
          if (env == null) {
            throw const DomainValidationException('Pos tujuan rollover tidak ditemukan.');
          }
          if (env.periodId == periodId) {
            throw const DomainValidationException(
              'Tidak dapat memindahkan sisa anggaran ke pos di periode yang sedang ditutup.',
            );
          }
          final targetPeriod = await periodRepository.getById(env.periodId);
          if (targetPeriod == null || targetPeriod.isClosed) {
            throw const DomainValidationException(
              'Periode tujuan rollover tidak aktif atau sudah ditutup.',
            );
          }
          if (surplus > 0) {
            updatedEnvelope = env.copyWith(
              rolloverInAmount: env.rolloverInAmount + surplus,
              updatedAt: closedAt,
            );
          }
      }
    }

    await periodRepository.closePeriodWithRolloverAtomic(
      periodId: periodId,
      closedAtUtc: closedAt,
      updatedRewardGoal: updatedGoal,
      updatedTargetEnvelope: updatedEnvelope,
    );

    return surplus;
  }
}
