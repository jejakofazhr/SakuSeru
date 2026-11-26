import 'package:drift/drift.dart';

class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  IntColumn get id => integer()();
  TextColumn get displayName => text().withDefault(const Constant('Sobat Saku'))();
  IntColumn get defaultPaydayDay => integer().withDefault(const Constant(25))();
  IntColumn get defaultMonthlyIncome => integer().withDefault(const Constant(0))();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  IntColumn get streakFreezesLeft => integer().withDefault(const Constant(1))();
  TextColumn get lastLoggedDate => text().nullable()();
  TextColumn get lastFreezeResetWeek => text().nullable()();
  IntColumn get biometricLockEnabled => integer().withDefault(const Constant(0))();
  IntColumn get lastBackupAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (id = 1)',
        'CHECK (default_payday_day BETWEEN 1 AND 31)',
      ];
}

class BudgetPeriodsTable extends Table {
  @override
  String get tableName => 'budget_periods';

  TextColumn get id => text()();
  TextColumn get label => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  IntColumn get totalIncome => integer().withDefault(const Constant(0))();
  IntColumn get isClosed => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class EnvelopesTable extends Table {
  @override
  String get tableName => 'envelopes';

  TextColumn get id => text()();
  TextColumn get periodId =>
      text().references(BudgetPeriodsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get envelopeType => text().withDefault(const Constant('expense'))();
  TextColumn get iconKey => text()();
  TextColumn get colorToken => text()();
  IntColumn get allocatedAmount => integer().withDefault(const Constant(0))();
  IntColumn get rolloverInAmount => integer().withDefault(const Constant(0))();
  IntColumn get includeInSafeToSpend => integer().withDefault(const Constant(1))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (envelope_type IN ('expense', 'savings', 'self_reward', 'fixed_bill'))",
      ];
}

class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();
  TextColumn get periodId =>
      text().references(BudgetPeriodsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get txType => text().withDefault(const Constant('expense'))();
  TextColumn get merchantName => text()();
  IntColumn get totalAmount => integer()();
  TextColumn get paymentMethod => text().nullable()();
  TextColumn get inputSource => text()();
  RealColumn get ocrConfidence => real().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get occurredAt => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (tx_type IN ('expense', 'income', 'envelope_transfer'))",
        'CHECK (total_amount > 0)',
        "CHECK (input_source IN ('scan_receipt', 'qris_screenshot', 'quick_text', 'manual'))",
      ];
}

class TransactionSplitsTable extends Table {
  @override
  String get tableName => 'transaction_splits';

  TextColumn get id => text()();
  TextColumn get transactionId =>
      text().references(TransactionsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get envelopeId =>
      text().references(EnvelopesTable, #id, onDelete: KeyAction.restrict)();
  IntColumn get amount => integer()();
  TextColumn get itemSummary => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (amount > 0)',
      ];
}

class MerchantCategoryRulesTable extends Table {
  @override
  String get tableName => 'merchant_category_rules';

  TextColumn get id => text()();
  TextColumn get normalizedMerchant => text().unique()();
  TextColumn get preferredEnvelopeName => text()();
  IntColumn get matchCount => integer().withDefault(const Constant(1))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class RewardGoalsTable extends Table {
  @override
  String get tableName => 'reward_goals';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get iconKey => text()();
  IntColumn get targetAmount => integer()();
  IntColumn get savedAmount => integer().withDefault(const Constant(0))();
  IntColumn get isAchieved => integer().withDefault(const Constant(0))();
  IntColumn get achievedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (target_amount > 0)',
      ];
}
