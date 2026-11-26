// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Sobat Saku'),
  );
  static const VerificationMeta _defaultPaydayDayMeta = const VerificationMeta(
    'defaultPaydayDay',
  );
  @override
  late final GeneratedColumn<int> defaultPaydayDay = GeneratedColumn<int>(
    'default_payday_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(25),
  );
  static const VerificationMeta _defaultMonthlyIncomeMeta =
      const VerificationMeta('defaultMonthlyIncome');
  @override
  late final GeneratedColumn<int> defaultMonthlyIncome = GeneratedColumn<int>(
    'default_monthly_income',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _longestStreakMeta = const VerificationMeta(
    'longestStreak',
  );
  @override
  late final GeneratedColumn<int> longestStreak = GeneratedColumn<int>(
    'longest_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _streakFreezesLeftMeta = const VerificationMeta(
    'streakFreezesLeft',
  );
  @override
  late final GeneratedColumn<int> streakFreezesLeft = GeneratedColumn<int>(
    'streak_freezes_left',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastLoggedDateMeta = const VerificationMeta(
    'lastLoggedDate',
  );
  @override
  late final GeneratedColumn<String> lastLoggedDate = GeneratedColumn<String>(
    'last_logged_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFreezeResetWeekMeta =
      const VerificationMeta('lastFreezeResetWeek');
  @override
  late final GeneratedColumn<String> lastFreezeResetWeek =
      GeneratedColumn<String>(
        'last_freeze_reset_week',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _biometricLockEnabledMeta =
      const VerificationMeta('biometricLockEnabled');
  @override
  late final GeneratedColumn<int> biometricLockEnabled = GeneratedColumn<int>(
    'biometric_lock_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastBackupAtMeta = const VerificationMeta(
    'lastBackupAt',
  );
  @override
  late final GeneratedColumn<int> lastBackupAt = GeneratedColumn<int>(
    'last_backup_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    defaultPaydayDay,
    defaultMonthlyIncome,
    currentStreak,
    longestStreak,
    streakFreezesLeft,
    lastLoggedDate,
    lastFreezeResetWeek,
    biometricLockEnabled,
    lastBackupAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('default_payday_day')) {
      context.handle(
        _defaultPaydayDayMeta,
        defaultPaydayDay.isAcceptableOrUnknown(
          data['default_payday_day']!,
          _defaultPaydayDayMeta,
        ),
      );
    }
    if (data.containsKey('default_monthly_income')) {
      context.handle(
        _defaultMonthlyIncomeMeta,
        defaultMonthlyIncome.isAcceptableOrUnknown(
          data['default_monthly_income']!,
          _defaultMonthlyIncomeMeta,
        ),
      );
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('longest_streak')) {
      context.handle(
        _longestStreakMeta,
        longestStreak.isAcceptableOrUnknown(
          data['longest_streak']!,
          _longestStreakMeta,
        ),
      );
    }
    if (data.containsKey('streak_freezes_left')) {
      context.handle(
        _streakFreezesLeftMeta,
        streakFreezesLeft.isAcceptableOrUnknown(
          data['streak_freezes_left']!,
          _streakFreezesLeftMeta,
        ),
      );
    }
    if (data.containsKey('last_logged_date')) {
      context.handle(
        _lastLoggedDateMeta,
        lastLoggedDate.isAcceptableOrUnknown(
          data['last_logged_date']!,
          _lastLoggedDateMeta,
        ),
      );
    }
    if (data.containsKey('last_freeze_reset_week')) {
      context.handle(
        _lastFreezeResetWeekMeta,
        lastFreezeResetWeek.isAcceptableOrUnknown(
          data['last_freeze_reset_week']!,
          _lastFreezeResetWeekMeta,
        ),
      );
    }
    if (data.containsKey('biometric_lock_enabled')) {
      context.handle(
        _biometricLockEnabledMeta,
        biometricLockEnabled.isAcceptableOrUnknown(
          data['biometric_lock_enabled']!,
          _biometricLockEnabledMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
        _lastBackupAtMeta,
        lastBackupAt.isAcceptableOrUnknown(
          data['last_backup_at']!,
          _lastBackupAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      defaultPaydayDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_payday_day'],
      )!,
      defaultMonthlyIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_monthly_income'],
      )!,
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      )!,
      longestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}longest_streak'],
      )!,
      streakFreezesLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_freezes_left'],
      )!,
      lastLoggedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_logged_date'],
      ),
      lastFreezeResetWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_freeze_reset_week'],
      ),
      biometricLockEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}biometric_lock_enabled'],
      )!,
      lastBackupAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_backup_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  final int id;
  final String displayName;
  final int defaultPaydayDay;
  final int defaultMonthlyIncome;
  final int currentStreak;
  final int longestStreak;
  final int streakFreezesLeft;
  final String? lastLoggedDate;
  final String? lastFreezeResetWeek;
  final int biometricLockEnabled;
  final int? lastBackupAt;
  final int createdAt;
  final int updatedAt;
  const AppSettingsTableData({
    required this.id,
    required this.displayName,
    required this.defaultPaydayDay,
    required this.defaultMonthlyIncome,
    required this.currentStreak,
    required this.longestStreak,
    required this.streakFreezesLeft,
    this.lastLoggedDate,
    this.lastFreezeResetWeek,
    required this.biometricLockEnabled,
    this.lastBackupAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_name'] = Variable<String>(displayName);
    map['default_payday_day'] = Variable<int>(defaultPaydayDay);
    map['default_monthly_income'] = Variable<int>(defaultMonthlyIncome);
    map['current_streak'] = Variable<int>(currentStreak);
    map['longest_streak'] = Variable<int>(longestStreak);
    map['streak_freezes_left'] = Variable<int>(streakFreezesLeft);
    if (!nullToAbsent || lastLoggedDate != null) {
      map['last_logged_date'] = Variable<String>(lastLoggedDate);
    }
    if (!nullToAbsent || lastFreezeResetWeek != null) {
      map['last_freeze_reset_week'] = Variable<String>(lastFreezeResetWeek);
    }
    map['biometric_lock_enabled'] = Variable<int>(biometricLockEnabled);
    if (!nullToAbsent || lastBackupAt != null) {
      map['last_backup_at'] = Variable<int>(lastBackupAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      displayName: Value(displayName),
      defaultPaydayDay: Value(defaultPaydayDay),
      defaultMonthlyIncome: Value(defaultMonthlyIncome),
      currentStreak: Value(currentStreak),
      longestStreak: Value(longestStreak),
      streakFreezesLeft: Value(streakFreezesLeft),
      lastLoggedDate: lastLoggedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastLoggedDate),
      lastFreezeResetWeek: lastFreezeResetWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFreezeResetWeek),
      biometricLockEnabled: Value(biometricLockEnabled),
      lastBackupAt: lastBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      defaultPaydayDay: serializer.fromJson<int>(json['defaultPaydayDay']),
      defaultMonthlyIncome: serializer.fromJson<int>(
        json['defaultMonthlyIncome'],
      ),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      longestStreak: serializer.fromJson<int>(json['longestStreak']),
      streakFreezesLeft: serializer.fromJson<int>(json['streakFreezesLeft']),
      lastLoggedDate: serializer.fromJson<String?>(json['lastLoggedDate']),
      lastFreezeResetWeek: serializer.fromJson<String?>(
        json['lastFreezeResetWeek'],
      ),
      biometricLockEnabled: serializer.fromJson<int>(
        json['biometricLockEnabled'],
      ),
      lastBackupAt: serializer.fromJson<int?>(json['lastBackupAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String>(displayName),
      'defaultPaydayDay': serializer.toJson<int>(defaultPaydayDay),
      'defaultMonthlyIncome': serializer.toJson<int>(defaultMonthlyIncome),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'longestStreak': serializer.toJson<int>(longestStreak),
      'streakFreezesLeft': serializer.toJson<int>(streakFreezesLeft),
      'lastLoggedDate': serializer.toJson<String?>(lastLoggedDate),
      'lastFreezeResetWeek': serializer.toJson<String?>(lastFreezeResetWeek),
      'biometricLockEnabled': serializer.toJson<int>(biometricLockEnabled),
      'lastBackupAt': serializer.toJson<int?>(lastBackupAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingsTableData copyWith({
    int? id,
    String? displayName,
    int? defaultPaydayDay,
    int? defaultMonthlyIncome,
    int? currentStreak,
    int? longestStreak,
    int? streakFreezesLeft,
    Value<String?> lastLoggedDate = const Value.absent(),
    Value<String?> lastFreezeResetWeek = const Value.absent(),
    int? biometricLockEnabled,
    Value<int?> lastBackupAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => AppSettingsTableData(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    defaultPaydayDay: defaultPaydayDay ?? this.defaultPaydayDay,
    defaultMonthlyIncome: defaultMonthlyIncome ?? this.defaultMonthlyIncome,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    streakFreezesLeft: streakFreezesLeft ?? this.streakFreezesLeft,
    lastLoggedDate: lastLoggedDate.present
        ? lastLoggedDate.value
        : this.lastLoggedDate,
    lastFreezeResetWeek: lastFreezeResetWeek.present
        ? lastFreezeResetWeek.value
        : this.lastFreezeResetWeek,
    biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
    lastBackupAt: lastBackupAt.present ? lastBackupAt.value : this.lastBackupAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      defaultPaydayDay: data.defaultPaydayDay.present
          ? data.defaultPaydayDay.value
          : this.defaultPaydayDay,
      defaultMonthlyIncome: data.defaultMonthlyIncome.present
          ? data.defaultMonthlyIncome.value
          : this.defaultMonthlyIncome,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      longestStreak: data.longestStreak.present
          ? data.longestStreak.value
          : this.longestStreak,
      streakFreezesLeft: data.streakFreezesLeft.present
          ? data.streakFreezesLeft.value
          : this.streakFreezesLeft,
      lastLoggedDate: data.lastLoggedDate.present
          ? data.lastLoggedDate.value
          : this.lastLoggedDate,
      lastFreezeResetWeek: data.lastFreezeResetWeek.present
          ? data.lastFreezeResetWeek.value
          : this.lastFreezeResetWeek,
      biometricLockEnabled: data.biometricLockEnabled.present
          ? data.biometricLockEnabled.value
          : this.biometricLockEnabled,
      lastBackupAt: data.lastBackupAt.present
          ? data.lastBackupAt.value
          : this.lastBackupAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('defaultPaydayDay: $defaultPaydayDay, ')
          ..write('defaultMonthlyIncome: $defaultMonthlyIncome, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('streakFreezesLeft: $streakFreezesLeft, ')
          ..write('lastLoggedDate: $lastLoggedDate, ')
          ..write('lastFreezeResetWeek: $lastFreezeResetWeek, ')
          ..write('biometricLockEnabled: $biometricLockEnabled, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    defaultPaydayDay,
    defaultMonthlyIncome,
    currentStreak,
    longestStreak,
    streakFreezesLeft,
    lastLoggedDate,
    lastFreezeResetWeek,
    biometricLockEnabled,
    lastBackupAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.defaultPaydayDay == this.defaultPaydayDay &&
          other.defaultMonthlyIncome == this.defaultMonthlyIncome &&
          other.currentStreak == this.currentStreak &&
          other.longestStreak == this.longestStreak &&
          other.streakFreezesLeft == this.streakFreezesLeft &&
          other.lastLoggedDate == this.lastLoggedDate &&
          other.lastFreezeResetWeek == this.lastFreezeResetWeek &&
          other.biometricLockEnabled == this.biometricLockEnabled &&
          other.lastBackupAt == this.lastBackupAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<int> id;
  final Value<String> displayName;
  final Value<int> defaultPaydayDay;
  final Value<int> defaultMonthlyIncome;
  final Value<int> currentStreak;
  final Value<int> longestStreak;
  final Value<int> streakFreezesLeft;
  final Value<String?> lastLoggedDate;
  final Value<String?> lastFreezeResetWeek;
  final Value<int> biometricLockEnabled;
  final Value<int?> lastBackupAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.defaultPaydayDay = const Value.absent(),
    this.defaultMonthlyIncome = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.streakFreezesLeft = const Value.absent(),
    this.lastLoggedDate = const Value.absent(),
    this.lastFreezeResetWeek = const Value.absent(),
    this.biometricLockEnabled = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.defaultPaydayDay = const Value.absent(),
    this.defaultMonthlyIncome = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.streakFreezesLeft = const Value.absent(),
    this.lastLoggedDate = const Value.absent(),
    this.lastFreezeResetWeek = const Value.absent(),
    this.biometricLockEnabled = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingsTableData> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<int>? defaultPaydayDay,
    Expression<int>? defaultMonthlyIncome,
    Expression<int>? currentStreak,
    Expression<int>? longestStreak,
    Expression<int>? streakFreezesLeft,
    Expression<String>? lastLoggedDate,
    Expression<String>? lastFreezeResetWeek,
    Expression<int>? biometricLockEnabled,
    Expression<int>? lastBackupAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (defaultPaydayDay != null) 'default_payday_day': defaultPaydayDay,
      if (defaultMonthlyIncome != null)
        'default_monthly_income': defaultMonthlyIncome,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (longestStreak != null) 'longest_streak': longestStreak,
      if (streakFreezesLeft != null) 'streak_freezes_left': streakFreezesLeft,
      if (lastLoggedDate != null) 'last_logged_date': lastLoggedDate,
      if (lastFreezeResetWeek != null)
        'last_freeze_reset_week': lastFreezeResetWeek,
      if (biometricLockEnabled != null)
        'biometric_lock_enabled': biometricLockEnabled,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? displayName,
    Value<int>? defaultPaydayDay,
    Value<int>? defaultMonthlyIncome,
    Value<int>? currentStreak,
    Value<int>? longestStreak,
    Value<int>? streakFreezesLeft,
    Value<String?>? lastLoggedDate,
    Value<String?>? lastFreezeResetWeek,
    Value<int>? biometricLockEnabled,
    Value<int?>? lastBackupAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      defaultPaydayDay: defaultPaydayDay ?? this.defaultPaydayDay,
      defaultMonthlyIncome: defaultMonthlyIncome ?? this.defaultMonthlyIncome,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      streakFreezesLeft: streakFreezesLeft ?? this.streakFreezesLeft,
      lastLoggedDate: lastLoggedDate ?? this.lastLoggedDate,
      lastFreezeResetWeek: lastFreezeResetWeek ?? this.lastFreezeResetWeek,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (defaultPaydayDay.present) {
      map['default_payday_day'] = Variable<int>(defaultPaydayDay.value);
    }
    if (defaultMonthlyIncome.present) {
      map['default_monthly_income'] = Variable<int>(defaultMonthlyIncome.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (longestStreak.present) {
      map['longest_streak'] = Variable<int>(longestStreak.value);
    }
    if (streakFreezesLeft.present) {
      map['streak_freezes_left'] = Variable<int>(streakFreezesLeft.value);
    }
    if (lastLoggedDate.present) {
      map['last_logged_date'] = Variable<String>(lastLoggedDate.value);
    }
    if (lastFreezeResetWeek.present) {
      map['last_freeze_reset_week'] = Variable<String>(
        lastFreezeResetWeek.value,
      );
    }
    if (biometricLockEnabled.present) {
      map['biometric_lock_enabled'] = Variable<int>(biometricLockEnabled.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<int>(lastBackupAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('defaultPaydayDay: $defaultPaydayDay, ')
          ..write('defaultMonthlyIncome: $defaultMonthlyIncome, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('streakFreezesLeft: $streakFreezesLeft, ')
          ..write('lastLoggedDate: $lastLoggedDate, ')
          ..write('lastFreezeResetWeek: $lastFreezeResetWeek, ')
          ..write('biometricLockEnabled: $biometricLockEnabled, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BudgetPeriodsTableTable extends BudgetPeriodsTable
    with TableInfo<$BudgetPeriodsTableTable, BudgetPeriodsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetPeriodsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalIncomeMeta = const VerificationMeta(
    'totalIncome',
  );
  @override
  late final GeneratedColumn<int> totalIncome = GeneratedColumn<int>(
    'total_income',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isClosedMeta = const VerificationMeta(
    'isClosed',
  );
  @override
  late final GeneratedColumn<int> isClosed = GeneratedColumn<int>(
    'is_closed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    startDate,
    endDate,
    totalIncome,
    isClosed,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetPeriodsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
        _totalIncomeMeta,
        totalIncome.isAcceptableOrUnknown(
          data['total_income']!,
          _totalIncomeMeta,
        ),
      );
    }
    if (data.containsKey('is_closed')) {
      context.handle(
        _isClosedMeta,
        isClosed.isAcceptableOrUnknown(data['is_closed']!, _isClosedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetPeriodsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetPeriodsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      totalIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_income'],
      )!,
      isClosed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_closed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $BudgetPeriodsTableTable createAlias(String alias) {
    return $BudgetPeriodsTableTable(attachedDatabase, alias);
  }
}

class BudgetPeriodsTableData extends DataClass
    implements Insertable<BudgetPeriodsTableData> {
  final String id;
  final String label;
  final String startDate;
  final String endDate;
  final int totalIncome;
  final int isClosed;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const BudgetPeriodsTableData({
    required this.id,
    required this.label,
    required this.startDate,
    required this.endDate,
    required this.totalIncome,
    required this.isClosed,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['total_income'] = Variable<int>(totalIncome);
    map['is_closed'] = Variable<int>(isClosed);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  BudgetPeriodsTableCompanion toCompanion(bool nullToAbsent) {
    return BudgetPeriodsTableCompanion(
      id: Value(id),
      label: Value(label),
      startDate: Value(startDate),
      endDate: Value(endDate),
      totalIncome: Value(totalIncome),
      isClosed: Value(isClosed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory BudgetPeriodsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetPeriodsTableData(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      totalIncome: serializer.fromJson<int>(json['totalIncome']),
      isClosed: serializer.fromJson<int>(json['isClosed']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'totalIncome': serializer.toJson<int>(totalIncome),
      'isClosed': serializer.toJson<int>(isClosed),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  BudgetPeriodsTableData copyWith({
    String? id,
    String? label,
    String? startDate,
    String? endDate,
    int? totalIncome,
    int? isClosed,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => BudgetPeriodsTableData(
    id: id ?? this.id,
    label: label ?? this.label,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    totalIncome: totalIncome ?? this.totalIncome,
    isClosed: isClosed ?? this.isClosed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  BudgetPeriodsTableData copyWithCompanion(BudgetPeriodsTableCompanion data) {
    return BudgetPeriodsTableData(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      totalIncome: data.totalIncome.present
          ? data.totalIncome.value
          : this.totalIncome,
      isClosed: data.isClosed.present ? data.isClosed.value : this.isClosed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetPeriodsTableData(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('isClosed: $isClosed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    startDate,
    endDate,
    totalIncome,
    isClosed,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetPeriodsTableData &&
          other.id == this.id &&
          other.label == this.label &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.totalIncome == this.totalIncome &&
          other.isClosed == this.isClosed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class BudgetPeriodsTableCompanion
    extends UpdateCompanion<BudgetPeriodsTableData> {
  final Value<String> id;
  final Value<String> label;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<int> totalIncome;
  final Value<int> isClosed;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const BudgetPeriodsTableCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.isClosed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetPeriodsTableCompanion.insert({
    required String id,
    required String label,
    required String startDate,
    required String endDate,
    this.totalIncome = const Value.absent(),
    this.isClosed = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       startDate = Value(startDate),
       endDate = Value(endDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BudgetPeriodsTableData> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<int>? totalIncome,
    Expression<int>? isClosed,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (totalIncome != null) 'total_income': totalIncome,
      if (isClosed != null) 'is_closed': isClosed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetPeriodsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<int>? totalIncome,
    Value<int>? isClosed,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return BudgetPeriodsTableCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalIncome: totalIncome ?? this.totalIncome,
      isClosed: isClosed ?? this.isClosed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (totalIncome.present) {
      map['total_income'] = Variable<int>(totalIncome.value);
    }
    if (isClosed.present) {
      map['is_closed'] = Variable<int>(isClosed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetPeriodsTableCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('isClosed: $isClosed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnvelopesTableTable extends EnvelopesTable
    with TableInfo<$EnvelopesTableTable, EnvelopesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvelopesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<String> periodId = GeneratedColumn<String>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_periods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _envelopeTypeMeta = const VerificationMeta(
    'envelopeType',
  );
  @override
  late final GeneratedColumn<String> envelopeType = GeneratedColumn<String>(
    'envelope_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorTokenMeta = const VerificationMeta(
    'colorToken',
  );
  @override
  late final GeneratedColumn<String> colorToken = GeneratedColumn<String>(
    'color_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allocatedAmountMeta = const VerificationMeta(
    'allocatedAmount',
  );
  @override
  late final GeneratedColumn<int> allocatedAmount = GeneratedColumn<int>(
    'allocated_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rolloverInAmountMeta = const VerificationMeta(
    'rolloverInAmount',
  );
  @override
  late final GeneratedColumn<int> rolloverInAmount = GeneratedColumn<int>(
    'rollover_in_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _includeInSafeToSpendMeta =
      const VerificationMeta('includeInSafeToSpend');
  @override
  late final GeneratedColumn<int> includeInSafeToSpend = GeneratedColumn<int>(
    'include_in_safe_to_spend',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodId,
    name,
    envelopeType,
    iconKey,
    colorToken,
    allocatedAmount,
    rolloverInAmount,
    includeInSafeToSpend,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnvelopesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_periodIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('envelope_type')) {
      context.handle(
        _envelopeTypeMeta,
        envelopeType.isAcceptableOrUnknown(
          data['envelope_type']!,
          _envelopeTypeMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('color_token')) {
      context.handle(
        _colorTokenMeta,
        colorToken.isAcceptableOrUnknown(data['color_token']!, _colorTokenMeta),
      );
    } else if (isInserting) {
      context.missing(_colorTokenMeta);
    }
    if (data.containsKey('allocated_amount')) {
      context.handle(
        _allocatedAmountMeta,
        allocatedAmount.isAcceptableOrUnknown(
          data['allocated_amount']!,
          _allocatedAmountMeta,
        ),
      );
    }
    if (data.containsKey('rollover_in_amount')) {
      context.handle(
        _rolloverInAmountMeta,
        rolloverInAmount.isAcceptableOrUnknown(
          data['rollover_in_amount']!,
          _rolloverInAmountMeta,
        ),
      );
    }
    if (data.containsKey('include_in_safe_to_spend')) {
      context.handle(
        _includeInSafeToSpendMeta,
        includeInSafeToSpend.isAcceptableOrUnknown(
          data['include_in_safe_to_spend']!,
          _includeInSafeToSpendMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnvelopesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvelopesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      envelopeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_type'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_token'],
      )!,
      allocatedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allocated_amount'],
      )!,
      rolloverInAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rollover_in_amount'],
      )!,
      includeInSafeToSpend: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}include_in_safe_to_spend'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $EnvelopesTableTable createAlias(String alias) {
    return $EnvelopesTableTable(attachedDatabase, alias);
  }
}

class EnvelopesTableData extends DataClass
    implements Insertable<EnvelopesTableData> {
  final String id;
  final String periodId;
  final String name;
  final String envelopeType;
  final String iconKey;
  final String colorToken;
  final int allocatedAmount;
  final int rolloverInAmount;
  final int includeInSafeToSpend;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const EnvelopesTableData({
    required this.id,
    required this.periodId,
    required this.name,
    required this.envelopeType,
    required this.iconKey,
    required this.colorToken,
    required this.allocatedAmount,
    required this.rolloverInAmount,
    required this.includeInSafeToSpend,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['period_id'] = Variable<String>(periodId);
    map['name'] = Variable<String>(name);
    map['envelope_type'] = Variable<String>(envelopeType);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_token'] = Variable<String>(colorToken);
    map['allocated_amount'] = Variable<int>(allocatedAmount);
    map['rollover_in_amount'] = Variable<int>(rolloverInAmount);
    map['include_in_safe_to_spend'] = Variable<int>(includeInSafeToSpend);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  EnvelopesTableCompanion toCompanion(bool nullToAbsent) {
    return EnvelopesTableCompanion(
      id: Value(id),
      periodId: Value(periodId),
      name: Value(name),
      envelopeType: Value(envelopeType),
      iconKey: Value(iconKey),
      colorToken: Value(colorToken),
      allocatedAmount: Value(allocatedAmount),
      rolloverInAmount: Value(rolloverInAmount),
      includeInSafeToSpend: Value(includeInSafeToSpend),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory EnvelopesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvelopesTableData(
      id: serializer.fromJson<String>(json['id']),
      periodId: serializer.fromJson<String>(json['periodId']),
      name: serializer.fromJson<String>(json['name']),
      envelopeType: serializer.fromJson<String>(json['envelopeType']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorToken: serializer.fromJson<String>(json['colorToken']),
      allocatedAmount: serializer.fromJson<int>(json['allocatedAmount']),
      rolloverInAmount: serializer.fromJson<int>(json['rolloverInAmount']),
      includeInSafeToSpend: serializer.fromJson<int>(
        json['includeInSafeToSpend'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'periodId': serializer.toJson<String>(periodId),
      'name': serializer.toJson<String>(name),
      'envelopeType': serializer.toJson<String>(envelopeType),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorToken': serializer.toJson<String>(colorToken),
      'allocatedAmount': serializer.toJson<int>(allocatedAmount),
      'rolloverInAmount': serializer.toJson<int>(rolloverInAmount),
      'includeInSafeToSpend': serializer.toJson<int>(includeInSafeToSpend),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  EnvelopesTableData copyWith({
    String? id,
    String? periodId,
    String? name,
    String? envelopeType,
    String? iconKey,
    String? colorToken,
    int? allocatedAmount,
    int? rolloverInAmount,
    int? includeInSafeToSpend,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => EnvelopesTableData(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    name: name ?? this.name,
    envelopeType: envelopeType ?? this.envelopeType,
    iconKey: iconKey ?? this.iconKey,
    colorToken: colorToken ?? this.colorToken,
    allocatedAmount: allocatedAmount ?? this.allocatedAmount,
    rolloverInAmount: rolloverInAmount ?? this.rolloverInAmount,
    includeInSafeToSpend: includeInSafeToSpend ?? this.includeInSafeToSpend,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  EnvelopesTableData copyWithCompanion(EnvelopesTableCompanion data) {
    return EnvelopesTableData(
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      name: data.name.present ? data.name.value : this.name,
      envelopeType: data.envelopeType.present
          ? data.envelopeType.value
          : this.envelopeType,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorToken: data.colorToken.present
          ? data.colorToken.value
          : this.colorToken,
      allocatedAmount: data.allocatedAmount.present
          ? data.allocatedAmount.value
          : this.allocatedAmount,
      rolloverInAmount: data.rolloverInAmount.present
          ? data.rolloverInAmount.value
          : this.rolloverInAmount,
      includeInSafeToSpend: data.includeInSafeToSpend.present
          ? data.includeInSafeToSpend.value
          : this.includeInSafeToSpend,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesTableData(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('name: $name, ')
          ..write('envelopeType: $envelopeType, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorToken: $colorToken, ')
          ..write('allocatedAmount: $allocatedAmount, ')
          ..write('rolloverInAmount: $rolloverInAmount, ')
          ..write('includeInSafeToSpend: $includeInSafeToSpend, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodId,
    name,
    envelopeType,
    iconKey,
    colorToken,
    allocatedAmount,
    rolloverInAmount,
    includeInSafeToSpend,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvelopesTableData &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.name == this.name &&
          other.envelopeType == this.envelopeType &&
          other.iconKey == this.iconKey &&
          other.colorToken == this.colorToken &&
          other.allocatedAmount == this.allocatedAmount &&
          other.rolloverInAmount == this.rolloverInAmount &&
          other.includeInSafeToSpend == this.includeInSafeToSpend &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class EnvelopesTableCompanion extends UpdateCompanion<EnvelopesTableData> {
  final Value<String> id;
  final Value<String> periodId;
  final Value<String> name;
  final Value<String> envelopeType;
  final Value<String> iconKey;
  final Value<String> colorToken;
  final Value<int> allocatedAmount;
  final Value<int> rolloverInAmount;
  final Value<int> includeInSafeToSpend;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const EnvelopesTableCompanion({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.name = const Value.absent(),
    this.envelopeType = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorToken = const Value.absent(),
    this.allocatedAmount = const Value.absent(),
    this.rolloverInAmount = const Value.absent(),
    this.includeInSafeToSpend = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvelopesTableCompanion.insert({
    required String id,
    required String periodId,
    required String name,
    this.envelopeType = const Value.absent(),
    required String iconKey,
    required String colorToken,
    this.allocatedAmount = const Value.absent(),
    this.rolloverInAmount = const Value.absent(),
    this.includeInSafeToSpend = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       periodId = Value(periodId),
       name = Value(name),
       iconKey = Value(iconKey),
       colorToken = Value(colorToken),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EnvelopesTableData> custom({
    Expression<String>? id,
    Expression<String>? periodId,
    Expression<String>? name,
    Expression<String>? envelopeType,
    Expression<String>? iconKey,
    Expression<String>? colorToken,
    Expression<int>? allocatedAmount,
    Expression<int>? rolloverInAmount,
    Expression<int>? includeInSafeToSpend,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (name != null) 'name': name,
      if (envelopeType != null) 'envelope_type': envelopeType,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorToken != null) 'color_token': colorToken,
      if (allocatedAmount != null) 'allocated_amount': allocatedAmount,
      if (rolloverInAmount != null) 'rollover_in_amount': rolloverInAmount,
      if (includeInSafeToSpend != null)
        'include_in_safe_to_spend': includeInSafeToSpend,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvelopesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? periodId,
    Value<String>? name,
    Value<String>? envelopeType,
    Value<String>? iconKey,
    Value<String>? colorToken,
    Value<int>? allocatedAmount,
    Value<int>? rolloverInAmount,
    Value<int>? includeInSafeToSpend,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return EnvelopesTableCompanion(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      name: name ?? this.name,
      envelopeType: envelopeType ?? this.envelopeType,
      iconKey: iconKey ?? this.iconKey,
      colorToken: colorToken ?? this.colorToken,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      rolloverInAmount: rolloverInAmount ?? this.rolloverInAmount,
      includeInSafeToSpend: includeInSafeToSpend ?? this.includeInSafeToSpend,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<String>(periodId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (envelopeType.present) {
      map['envelope_type'] = Variable<String>(envelopeType.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorToken.present) {
      map['color_token'] = Variable<String>(colorToken.value);
    }
    if (allocatedAmount.present) {
      map['allocated_amount'] = Variable<int>(allocatedAmount.value);
    }
    if (rolloverInAmount.present) {
      map['rollover_in_amount'] = Variable<int>(rolloverInAmount.value);
    }
    if (includeInSafeToSpend.present) {
      map['include_in_safe_to_spend'] = Variable<int>(
        includeInSafeToSpend.value,
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesTableCompanion(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('name: $name, ')
          ..write('envelopeType: $envelopeType, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorToken: $colorToken, ')
          ..write('allocatedAmount: $allocatedAmount, ')
          ..write('rolloverInAmount: $rolloverInAmount, ')
          ..write('includeInSafeToSpend: $includeInSafeToSpend, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTableTable extends TransactionsTable
    with TableInfo<$TransactionsTableTable, TransactionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<String> periodId = GeneratedColumn<String>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_periods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _txTypeMeta = const VerificationMeta('txType');
  @override
  late final GeneratedColumn<String> txType = GeneratedColumn<String>(
    'tx_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  static const VerificationMeta _merchantNameMeta = const VerificationMeta(
    'merchantName',
  );
  @override
  late final GeneratedColumn<String> merchantName = GeneratedColumn<String>(
    'merchant_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<int> totalAmount = GeneratedColumn<int>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inputSourceMeta = const VerificationMeta(
    'inputSource',
  );
  @override
  late final GeneratedColumn<String> inputSource = GeneratedColumn<String>(
    'input_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ocrConfidenceMeta = const VerificationMeta(
    'ocrConfidence',
  );
  @override
  late final GeneratedColumn<double> ocrConfidence = GeneratedColumn<double>(
    'ocr_confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodId,
    txType,
    merchantName,
    totalAmount,
    paymentMethod,
    inputSource,
    ocrConfidence,
    note,
    occurredAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_periodIdMeta);
    }
    if (data.containsKey('tx_type')) {
      context.handle(
        _txTypeMeta,
        txType.isAcceptableOrUnknown(data['tx_type']!, _txTypeMeta),
      );
    }
    if (data.containsKey('merchant_name')) {
      context.handle(
        _merchantNameMeta,
        merchantName.isAcceptableOrUnknown(
          data['merchant_name']!,
          _merchantNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_merchantNameMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('input_source')) {
      context.handle(
        _inputSourceMeta,
        inputSource.isAcceptableOrUnknown(
          data['input_source']!,
          _inputSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputSourceMeta);
    }
    if (data.containsKey('ocr_confidence')) {
      context.handle(
        _ocrConfidenceMeta,
        ocrConfidence.isAcceptableOrUnknown(
          data['ocr_confidence']!,
          _ocrConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_id'],
      )!,
      txType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tx_type'],
      )!,
      merchantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant_name'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_amount'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      ),
      inputSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_source'],
      )!,
      ocrConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ocr_confidence'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TransactionsTableTable createAlias(String alias) {
    return $TransactionsTableTable(attachedDatabase, alias);
  }
}

class TransactionsTableData extends DataClass
    implements Insertable<TransactionsTableData> {
  final String id;
  final String periodId;
  final String txType;
  final String merchantName;
  final int totalAmount;
  final String? paymentMethod;
  final String inputSource;
  final double? ocrConfidence;
  final String? note;
  final int occurredAt;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const TransactionsTableData({
    required this.id,
    required this.periodId,
    required this.txType,
    required this.merchantName,
    required this.totalAmount,
    this.paymentMethod,
    required this.inputSource,
    this.ocrConfidence,
    this.note,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['period_id'] = Variable<String>(periodId);
    map['tx_type'] = Variable<String>(txType);
    map['merchant_name'] = Variable<String>(merchantName);
    map['total_amount'] = Variable<int>(totalAmount);
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(paymentMethod);
    }
    map['input_source'] = Variable<String>(inputSource);
    if (!nullToAbsent || ocrConfidence != null) {
      map['ocr_confidence'] = Variable<double>(ocrConfidence);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  TransactionsTableCompanion toCompanion(bool nullToAbsent) {
    return TransactionsTableCompanion(
      id: Value(id),
      periodId: Value(periodId),
      txType: Value(txType),
      merchantName: Value(merchantName),
      totalAmount: Value(totalAmount),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      inputSource: Value(inputSource),
      ocrConfidence: ocrConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrConfidence),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory TransactionsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionsTableData(
      id: serializer.fromJson<String>(json['id']),
      periodId: serializer.fromJson<String>(json['periodId']),
      txType: serializer.fromJson<String>(json['txType']),
      merchantName: serializer.fromJson<String>(json['merchantName']),
      totalAmount: serializer.fromJson<int>(json['totalAmount']),
      paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),
      inputSource: serializer.fromJson<String>(json['inputSource']),
      ocrConfidence: serializer.fromJson<double?>(json['ocrConfidence']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'periodId': serializer.toJson<String>(periodId),
      'txType': serializer.toJson<String>(txType),
      'merchantName': serializer.toJson<String>(merchantName),
      'totalAmount': serializer.toJson<int>(totalAmount),
      'paymentMethod': serializer.toJson<String?>(paymentMethod),
      'inputSource': serializer.toJson<String>(inputSource),
      'ocrConfidence': serializer.toJson<double?>(ocrConfidence),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  TransactionsTableData copyWith({
    String? id,
    String? periodId,
    String? txType,
    String? merchantName,
    int? totalAmount,
    Value<String?> paymentMethod = const Value.absent(),
    String? inputSource,
    Value<double?> ocrConfidence = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? occurredAt,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => TransactionsTableData(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    txType: txType ?? this.txType,
    merchantName: merchantName ?? this.merchantName,
    totalAmount: totalAmount ?? this.totalAmount,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
    inputSource: inputSource ?? this.inputSource,
    ocrConfidence: ocrConfidence.present
        ? ocrConfidence.value
        : this.ocrConfidence,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  TransactionsTableData copyWithCompanion(TransactionsTableCompanion data) {
    return TransactionsTableData(
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      txType: data.txType.present ? data.txType.value : this.txType,
      merchantName: data.merchantName.present
          ? data.merchantName.value
          : this.merchantName,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      inputSource: data.inputSource.present
          ? data.inputSource.value
          : this.inputSource,
      ocrConfidence: data.ocrConfidence.present
          ? data.ocrConfidence.value
          : this.ocrConfidence,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableData(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('txType: $txType, ')
          ..write('merchantName: $merchantName, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('inputSource: $inputSource, ')
          ..write('ocrConfidence: $ocrConfidence, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodId,
    txType,
    merchantName,
    totalAmount,
    paymentMethod,
    inputSource,
    ocrConfidence,
    note,
    occurredAt,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionsTableData &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.txType == this.txType &&
          other.merchantName == this.merchantName &&
          other.totalAmount == this.totalAmount &&
          other.paymentMethod == this.paymentMethod &&
          other.inputSource == this.inputSource &&
          other.ocrConfidence == this.ocrConfidence &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TransactionsTableCompanion
    extends UpdateCompanion<TransactionsTableData> {
  final Value<String> id;
  final Value<String> periodId;
  final Value<String> txType;
  final Value<String> merchantName;
  final Value<int> totalAmount;
  final Value<String?> paymentMethod;
  final Value<String> inputSource;
  final Value<double?> ocrConfidence;
  final Value<String?> note;
  final Value<int> occurredAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const TransactionsTableCompanion({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.txType = const Value.absent(),
    this.merchantName = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.inputSource = const Value.absent(),
    this.ocrConfidence = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsTableCompanion.insert({
    required String id,
    required String periodId,
    this.txType = const Value.absent(),
    required String merchantName,
    required int totalAmount,
    this.paymentMethod = const Value.absent(),
    required String inputSource,
    this.ocrConfidence = const Value.absent(),
    this.note = const Value.absent(),
    required int occurredAt,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       periodId = Value(periodId),
       merchantName = Value(merchantName),
       totalAmount = Value(totalAmount),
       inputSource = Value(inputSource),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TransactionsTableData> custom({
    Expression<String>? id,
    Expression<String>? periodId,
    Expression<String>? txType,
    Expression<String>? merchantName,
    Expression<int>? totalAmount,
    Expression<String>? paymentMethod,
    Expression<String>? inputSource,
    Expression<double>? ocrConfidence,
    Expression<String>? note,
    Expression<int>? occurredAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (txType != null) 'tx_type': txType,
      if (merchantName != null) 'merchant_name': merchantName,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (inputSource != null) 'input_source': inputSource,
      if (ocrConfidence != null) 'ocr_confidence': ocrConfidence,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? periodId,
    Value<String>? txType,
    Value<String>? merchantName,
    Value<int>? totalAmount,
    Value<String?>? paymentMethod,
    Value<String>? inputSource,
    Value<double?>? ocrConfidence,
    Value<String?>? note,
    Value<int>? occurredAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TransactionsTableCompanion(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      txType: txType ?? this.txType,
      merchantName: merchantName ?? this.merchantName,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      inputSource: inputSource ?? this.inputSource,
      ocrConfidence: ocrConfidence ?? this.ocrConfidence,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<String>(periodId.value);
    }
    if (txType.present) {
      map['tx_type'] = Variable<String>(txType.value);
    }
    if (merchantName.present) {
      map['merchant_name'] = Variable<String>(merchantName.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<int>(totalAmount.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (inputSource.present) {
      map['input_source'] = Variable<String>(inputSource.value);
    }
    if (ocrConfidence.present) {
      map['ocr_confidence'] = Variable<double>(ocrConfidence.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableCompanion(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('txType: $txType, ')
          ..write('merchantName: $merchantName, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('inputSource: $inputSource, ')
          ..write('ocrConfidence: $ocrConfidence, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionSplitsTableTable extends TransactionSplitsTable
    with TableInfo<$TransactionSplitsTableTable, TransactionSplitsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionSplitsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  @override
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES envelopes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemSummaryMeta = const VerificationMeta(
    'itemSummary',
  );
  @override
  late final GeneratedColumn<String> itemSummary = GeneratedColumn<String>(
    'item_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionId,
    envelopeId,
    amount,
    itemSummary,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_splits';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionSplitsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('item_summary')) {
      context.handle(
        _itemSummaryMeta,
        itemSummary.isAcceptableOrUnknown(
          data['item_summary']!,
          _itemSummaryMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionSplitsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionSplitsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      itemSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_summary'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TransactionSplitsTableTable createAlias(String alias) {
    return $TransactionSplitsTableTable(attachedDatabase, alias);
  }
}

class TransactionSplitsTableData extends DataClass
    implements Insertable<TransactionSplitsTableData> {
  final String id;
  final String transactionId;
  final String envelopeId;
  final int amount;
  final String? itemSummary;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const TransactionSplitsTableData({
    required this.id,
    required this.transactionId,
    required this.envelopeId,
    required this.amount,
    this.itemSummary,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['envelope_id'] = Variable<String>(envelopeId);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || itemSummary != null) {
      map['item_summary'] = Variable<String>(itemSummary);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  TransactionSplitsTableCompanion toCompanion(bool nullToAbsent) {
    return TransactionSplitsTableCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      envelopeId: Value(envelopeId),
      amount: Value(amount),
      itemSummary: itemSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(itemSummary),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory TransactionSplitsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionSplitsTableData(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      envelopeId: serializer.fromJson<String>(json['envelopeId']),
      amount: serializer.fromJson<int>(json['amount']),
      itemSummary: serializer.fromJson<String?>(json['itemSummary']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'envelopeId': serializer.toJson<String>(envelopeId),
      'amount': serializer.toJson<int>(amount),
      'itemSummary': serializer.toJson<String?>(itemSummary),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  TransactionSplitsTableData copyWith({
    String? id,
    String? transactionId,
    String? envelopeId,
    int? amount,
    Value<String?> itemSummary = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => TransactionSplitsTableData(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    envelopeId: envelopeId ?? this.envelopeId,
    amount: amount ?? this.amount,
    itemSummary: itemSummary.present ? itemSummary.value : this.itemSummary,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  TransactionSplitsTableData copyWithCompanion(
    TransactionSplitsTableCompanion data,
  ) {
    return TransactionSplitsTableData(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      amount: data.amount.present ? data.amount.value : this.amount,
      itemSummary: data.itemSummary.present
          ? data.itemSummary.value
          : this.itemSummary,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionSplitsTableData(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('amount: $amount, ')
          ..write('itemSummary: $itemSummary, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transactionId,
    envelopeId,
    amount,
    itemSummary,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionSplitsTableData &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.envelopeId == this.envelopeId &&
          other.amount == this.amount &&
          other.itemSummary == this.itemSummary &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TransactionSplitsTableCompanion
    extends UpdateCompanion<TransactionSplitsTableData> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String> envelopeId;
  final Value<int> amount;
  final Value<String?> itemSummary;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const TransactionSplitsTableCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.amount = const Value.absent(),
    this.itemSummary = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionSplitsTableCompanion.insert({
    required String id,
    required String transactionId,
    required String envelopeId,
    required int amount,
    this.itemSummary = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       transactionId = Value(transactionId),
       envelopeId = Value(envelopeId),
       amount = Value(amount),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TransactionSplitsTableData> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? envelopeId,
    Expression<int>? amount,
    Expression<String>? itemSummary,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (amount != null) 'amount': amount,
      if (itemSummary != null) 'item_summary': itemSummary,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionSplitsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? transactionId,
    Value<String>? envelopeId,
    Value<int>? amount,
    Value<String?>? itemSummary,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TransactionSplitsTableCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      envelopeId: envelopeId ?? this.envelopeId,
      amount: amount ?? this.amount,
      itemSummary: itemSummary ?? this.itemSummary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (itemSummary.present) {
      map['item_summary'] = Variable<String>(itemSummary.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionSplitsTableCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('amount: $amount, ')
          ..write('itemSummary: $itemSummary, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MerchantCategoryRulesTableTable extends MerchantCategoryRulesTable
    with
        TableInfo<
          $MerchantCategoryRulesTableTable,
          MerchantCategoryRulesTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantCategoryRulesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedMerchantMeta =
      const VerificationMeta('normalizedMerchant');
  @override
  late final GeneratedColumn<String> normalizedMerchant =
      GeneratedColumn<String>(
        'normalized_merchant',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      );
  static const VerificationMeta _preferredEnvelopeNameMeta =
      const VerificationMeta('preferredEnvelopeName');
  @override
  late final GeneratedColumn<String> preferredEnvelopeName =
      GeneratedColumn<String>(
        'preferred_envelope_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _matchCountMeta = const VerificationMeta(
    'matchCount',
  );
  @override
  late final GeneratedColumn<int> matchCount = GeneratedColumn<int>(
    'match_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    normalizedMerchant,
    preferredEnvelopeName,
    matchCount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_category_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantCategoryRulesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('normalized_merchant')) {
      context.handle(
        _normalizedMerchantMeta,
        normalizedMerchant.isAcceptableOrUnknown(
          data['normalized_merchant']!,
          _normalizedMerchantMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedMerchantMeta);
    }
    if (data.containsKey('preferred_envelope_name')) {
      context.handle(
        _preferredEnvelopeNameMeta,
        preferredEnvelopeName.isAcceptableOrUnknown(
          data['preferred_envelope_name']!,
          _preferredEnvelopeNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preferredEnvelopeNameMeta);
    }
    if (data.containsKey('match_count')) {
      context.handle(
        _matchCountMeta,
        matchCount.isAcceptableOrUnknown(data['match_count']!, _matchCountMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MerchantCategoryRulesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantCategoryRulesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      normalizedMerchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_merchant'],
      )!,
      preferredEnvelopeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_envelope_name'],
      )!,
      matchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MerchantCategoryRulesTableTable createAlias(String alias) {
    return $MerchantCategoryRulesTableTable(attachedDatabase, alias);
  }
}

class MerchantCategoryRulesTableData extends DataClass
    implements Insertable<MerchantCategoryRulesTableData> {
  final String id;
  final String normalizedMerchant;
  final String preferredEnvelopeName;
  final int matchCount;
  final int updatedAt;
  const MerchantCategoryRulesTableData({
    required this.id,
    required this.normalizedMerchant,
    required this.preferredEnvelopeName,
    required this.matchCount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['normalized_merchant'] = Variable<String>(normalizedMerchant);
    map['preferred_envelope_name'] = Variable<String>(preferredEnvelopeName);
    map['match_count'] = Variable<int>(matchCount);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MerchantCategoryRulesTableCompanion toCompanion(bool nullToAbsent) {
    return MerchantCategoryRulesTableCompanion(
      id: Value(id),
      normalizedMerchant: Value(normalizedMerchant),
      preferredEnvelopeName: Value(preferredEnvelopeName),
      matchCount: Value(matchCount),
      updatedAt: Value(updatedAt),
    );
  }

  factory MerchantCategoryRulesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantCategoryRulesTableData(
      id: serializer.fromJson<String>(json['id']),
      normalizedMerchant: serializer.fromJson<String>(
        json['normalizedMerchant'],
      ),
      preferredEnvelopeName: serializer.fromJson<String>(
        json['preferredEnvelopeName'],
      ),
      matchCount: serializer.fromJson<int>(json['matchCount']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'normalizedMerchant': serializer.toJson<String>(normalizedMerchant),
      'preferredEnvelopeName': serializer.toJson<String>(preferredEnvelopeName),
      'matchCount': serializer.toJson<int>(matchCount),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  MerchantCategoryRulesTableData copyWith({
    String? id,
    String? normalizedMerchant,
    String? preferredEnvelopeName,
    int? matchCount,
    int? updatedAt,
  }) => MerchantCategoryRulesTableData(
    id: id ?? this.id,
    normalizedMerchant: normalizedMerchant ?? this.normalizedMerchant,
    preferredEnvelopeName: preferredEnvelopeName ?? this.preferredEnvelopeName,
    matchCount: matchCount ?? this.matchCount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MerchantCategoryRulesTableData copyWithCompanion(
    MerchantCategoryRulesTableCompanion data,
  ) {
    return MerchantCategoryRulesTableData(
      id: data.id.present ? data.id.value : this.id,
      normalizedMerchant: data.normalizedMerchant.present
          ? data.normalizedMerchant.value
          : this.normalizedMerchant,
      preferredEnvelopeName: data.preferredEnvelopeName.present
          ? data.preferredEnvelopeName.value
          : this.preferredEnvelopeName,
      matchCount: data.matchCount.present
          ? data.matchCount.value
          : this.matchCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantCategoryRulesTableData(')
          ..write('id: $id, ')
          ..write('normalizedMerchant: $normalizedMerchant, ')
          ..write('preferredEnvelopeName: $preferredEnvelopeName, ')
          ..write('matchCount: $matchCount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    normalizedMerchant,
    preferredEnvelopeName,
    matchCount,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantCategoryRulesTableData &&
          other.id == this.id &&
          other.normalizedMerchant == this.normalizedMerchant &&
          other.preferredEnvelopeName == this.preferredEnvelopeName &&
          other.matchCount == this.matchCount &&
          other.updatedAt == this.updatedAt);
}

class MerchantCategoryRulesTableCompanion
    extends UpdateCompanion<MerchantCategoryRulesTableData> {
  final Value<String> id;
  final Value<String> normalizedMerchant;
  final Value<String> preferredEnvelopeName;
  final Value<int> matchCount;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const MerchantCategoryRulesTableCompanion({
    this.id = const Value.absent(),
    this.normalizedMerchant = const Value.absent(),
    this.preferredEnvelopeName = const Value.absent(),
    this.matchCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantCategoryRulesTableCompanion.insert({
    required String id,
    required String normalizedMerchant,
    required String preferredEnvelopeName,
    this.matchCount = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       normalizedMerchant = Value(normalizedMerchant),
       preferredEnvelopeName = Value(preferredEnvelopeName),
       updatedAt = Value(updatedAt);
  static Insertable<MerchantCategoryRulesTableData> custom({
    Expression<String>? id,
    Expression<String>? normalizedMerchant,
    Expression<String>? preferredEnvelopeName,
    Expression<int>? matchCount,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (normalizedMerchant != null) 'normalized_merchant': normalizedMerchant,
      if (preferredEnvelopeName != null)
        'preferred_envelope_name': preferredEnvelopeName,
      if (matchCount != null) 'match_count': matchCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantCategoryRulesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? normalizedMerchant,
    Value<String>? preferredEnvelopeName,
    Value<int>? matchCount,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return MerchantCategoryRulesTableCompanion(
      id: id ?? this.id,
      normalizedMerchant: normalizedMerchant ?? this.normalizedMerchant,
      preferredEnvelopeName:
          preferredEnvelopeName ?? this.preferredEnvelopeName,
      matchCount: matchCount ?? this.matchCount,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (normalizedMerchant.present) {
      map['normalized_merchant'] = Variable<String>(normalizedMerchant.value);
    }
    if (preferredEnvelopeName.present) {
      map['preferred_envelope_name'] = Variable<String>(
        preferredEnvelopeName.value,
      );
    }
    if (matchCount.present) {
      map['match_count'] = Variable<int>(matchCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantCategoryRulesTableCompanion(')
          ..write('id: $id, ')
          ..write('normalizedMerchant: $normalizedMerchant, ')
          ..write('preferredEnvelopeName: $preferredEnvelopeName, ')
          ..write('matchCount: $matchCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RewardGoalsTableTable extends RewardGoalsTable
    with TableInfo<$RewardGoalsTableTable, RewardGoalsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardGoalsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAmountMeta = const VerificationMeta(
    'savedAmount',
  );
  @override
  late final GeneratedColumn<int> savedAmount = GeneratedColumn<int>(
    'saved_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isAchievedMeta = const VerificationMeta(
    'isAchieved',
  );
  @override
  late final GeneratedColumn<int> isAchieved = GeneratedColumn<int>(
    'is_achieved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<int> achievedAt = GeneratedColumn<int>(
    'achieved_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    iconKey,
    targetAmount,
    savedAmount,
    isAchieved,
    achievedAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reward_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<RewardGoalsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('saved_amount')) {
      context.handle(
        _savedAmountMeta,
        savedAmount.isAcceptableOrUnknown(
          data['saved_amount']!,
          _savedAmountMeta,
        ),
      );
    }
    if (data.containsKey('is_achieved')) {
      context.handle(
        _isAchievedMeta,
        isAchieved.isAcceptableOrUnknown(data['is_achieved']!, _isAchievedMeta),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RewardGoalsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RewardGoalsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount'],
      )!,
      savedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_amount'],
      )!,
      isAchieved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_achieved'],
      )!,
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}achieved_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $RewardGoalsTableTable createAlias(String alias) {
    return $RewardGoalsTableTable(attachedDatabase, alias);
  }
}

class RewardGoalsTableData extends DataClass
    implements Insertable<RewardGoalsTableData> {
  final String id;
  final String title;
  final String iconKey;
  final int targetAmount;
  final int savedAmount;
  final int isAchieved;
  final int? achievedAt;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const RewardGoalsTableData({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.targetAmount,
    required this.savedAmount,
    required this.isAchieved,
    this.achievedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['icon_key'] = Variable<String>(iconKey);
    map['target_amount'] = Variable<int>(targetAmount);
    map['saved_amount'] = Variable<int>(savedAmount);
    map['is_achieved'] = Variable<int>(isAchieved);
    if (!nullToAbsent || achievedAt != null) {
      map['achieved_at'] = Variable<int>(achievedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  RewardGoalsTableCompanion toCompanion(bool nullToAbsent) {
    return RewardGoalsTableCompanion(
      id: Value(id),
      title: Value(title),
      iconKey: Value(iconKey),
      targetAmount: Value(targetAmount),
      savedAmount: Value(savedAmount),
      isAchieved: Value(isAchieved),
      achievedAt: achievedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(achievedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory RewardGoalsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RewardGoalsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      savedAmount: serializer.fromJson<int>(json['savedAmount']),
      isAchieved: serializer.fromJson<int>(json['isAchieved']),
      achievedAt: serializer.fromJson<int?>(json['achievedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'iconKey': serializer.toJson<String>(iconKey),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'savedAmount': serializer.toJson<int>(savedAmount),
      'isAchieved': serializer.toJson<int>(isAchieved),
      'achievedAt': serializer.toJson<int?>(achievedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  RewardGoalsTableData copyWith({
    String? id,
    String? title,
    String? iconKey,
    int? targetAmount,
    int? savedAmount,
    int? isAchieved,
    Value<int?> achievedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => RewardGoalsTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    iconKey: iconKey ?? this.iconKey,
    targetAmount: targetAmount ?? this.targetAmount,
    savedAmount: savedAmount ?? this.savedAmount,
    isAchieved: isAchieved ?? this.isAchieved,
    achievedAt: achievedAt.present ? achievedAt.value : this.achievedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  RewardGoalsTableData copyWithCompanion(RewardGoalsTableCompanion data) {
    return RewardGoalsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      savedAmount: data.savedAmount.present
          ? data.savedAmount.value
          : this.savedAmount,
      isAchieved: data.isAchieved.present
          ? data.isAchieved.value
          : this.isAchieved,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RewardGoalsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('iconKey: $iconKey, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('isAchieved: $isAchieved, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    iconKey,
    targetAmount,
    savedAmount,
    isAchieved,
    achievedAt,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RewardGoalsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.iconKey == this.iconKey &&
          other.targetAmount == this.targetAmount &&
          other.savedAmount == this.savedAmount &&
          other.isAchieved == this.isAchieved &&
          other.achievedAt == this.achievedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RewardGoalsTableCompanion extends UpdateCompanion<RewardGoalsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> iconKey;
  final Value<int> targetAmount;
  final Value<int> savedAmount;
  final Value<int> isAchieved;
  final Value<int?> achievedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const RewardGoalsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.savedAmount = const Value.absent(),
    this.isAchieved = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RewardGoalsTableCompanion.insert({
    required String id,
    required String title,
    required String iconKey,
    required int targetAmount,
    this.savedAmount = const Value.absent(),
    this.isAchieved = const Value.absent(),
    this.achievedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       iconKey = Value(iconKey),
       targetAmount = Value(targetAmount),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RewardGoalsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? iconKey,
    Expression<int>? targetAmount,
    Expression<int>? savedAmount,
    Expression<int>? isAchieved,
    Expression<int>? achievedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (iconKey != null) 'icon_key': iconKey,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (savedAmount != null) 'saved_amount': savedAmount,
      if (isAchieved != null) 'is_achieved': isAchieved,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RewardGoalsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? iconKey,
    Value<int>? targetAmount,
    Value<int>? savedAmount,
    Value<int>? isAchieved,
    Value<int?>? achievedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RewardGoalsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      isAchieved: isAchieved ?? this.isAchieved,
      achievedAt: achievedAt ?? this.achievedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (savedAmount.present) {
      map['saved_amount'] = Variable<int>(savedAmount.value);
    }
    if (isAchieved.present) {
      map['is_achieved'] = Variable<int>(isAchieved.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<int>(achievedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardGoalsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('iconKey: $iconKey, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('isAchieved: $isAchieved, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $BudgetPeriodsTableTable budgetPeriodsTable =
      $BudgetPeriodsTableTable(this);
  late final $EnvelopesTableTable envelopesTable = $EnvelopesTableTable(this);
  late final $TransactionsTableTable transactionsTable =
      $TransactionsTableTable(this);
  late final $TransactionSplitsTableTable transactionSplitsTable =
      $TransactionSplitsTableTable(this);
  late final $MerchantCategoryRulesTableTable merchantCategoryRulesTable =
      $MerchantCategoryRulesTableTable(this);
  late final $RewardGoalsTableTable rewardGoalsTable = $RewardGoalsTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettingsTable,
    budgetPeriodsTable,
    envelopesTable,
    transactionsTable,
    transactionSplitsTable,
    merchantCategoryRulesTable,
    rewardGoalsTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_periods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('envelopes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_periods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transaction_splits', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> displayName,
      Value<int> defaultPaydayDay,
      Value<int> defaultMonthlyIncome,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<int> streakFreezesLeft,
      Value<String?> lastLoggedDate,
      Value<String?> lastFreezeResetWeek,
      Value<int> biometricLockEnabled,
      Value<int?> lastBackupAt,
      required int createdAt,
      required int updatedAt,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> displayName,
      Value<int> defaultPaydayDay,
      Value<int> defaultMonthlyIncome,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<int> streakFreezesLeft,
      Value<String?> lastLoggedDate,
      Value<String?> lastFreezeResetWeek,
      Value<int> biometricLockEnabled,
      Value<int?> lastBackupAt,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultPaydayDay => $composableBuilder(
    column: $table.defaultPaydayDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultMonthlyIncome => $composableBuilder(
    column: $table.defaultMonthlyIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakFreezesLeft => $composableBuilder(
    column: $table.streakFreezesLeft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastLoggedDate => $composableBuilder(
    column: $table.lastLoggedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastFreezeResetWeek => $composableBuilder(
    column: $table.lastFreezeResetWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get biometricLockEnabled => $composableBuilder(
    column: $table.biometricLockEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultPaydayDay => $composableBuilder(
    column: $table.defaultPaydayDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultMonthlyIncome => $composableBuilder(
    column: $table.defaultMonthlyIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakFreezesLeft => $composableBuilder(
    column: $table.streakFreezesLeft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastLoggedDate => $composableBuilder(
    column: $table.lastLoggedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastFreezeResetWeek => $composableBuilder(
    column: $table.lastFreezeResetWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get biometricLockEnabled => $composableBuilder(
    column: $table.biometricLockEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultPaydayDay => $composableBuilder(
    column: $table.defaultPaydayDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultMonthlyIncome => $composableBuilder(
    column: $table.defaultMonthlyIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakFreezesLeft => $composableBuilder(
    column: $table.streakFreezesLeft,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastLoggedDate => $composableBuilder(
    column: $table.lastLoggedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastFreezeResetWeek => $composableBuilder(
    column: $table.lastFreezeResetWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get biometricLockEnabled => $composableBuilder(
    column: $table.biometricLockEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsTableData
            >,
          ),
          AppSettingsTableData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> defaultPaydayDay = const Value.absent(),
                Value<int> defaultMonthlyIncome = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<int> streakFreezesLeft = const Value.absent(),
                Value<String?> lastLoggedDate = const Value.absent(),
                Value<String?> lastFreezeResetWeek = const Value.absent(),
                Value<int> biometricLockEnabled = const Value.absent(),
                Value<int?> lastBackupAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                displayName: displayName,
                defaultPaydayDay: defaultPaydayDay,
                defaultMonthlyIncome: defaultMonthlyIncome,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                streakFreezesLeft: streakFreezesLeft,
                lastLoggedDate: lastLoggedDate,
                lastFreezeResetWeek: lastFreezeResetWeek,
                biometricLockEnabled: biometricLockEnabled,
                lastBackupAt: lastBackupAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> defaultPaydayDay = const Value.absent(),
                Value<int> defaultMonthlyIncome = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<int> streakFreezesLeft = const Value.absent(),
                Value<String?> lastLoggedDate = const Value.absent(),
                Value<String?> lastFreezeResetWeek = const Value.absent(),
                Value<int> biometricLockEnabled = const Value.absent(),
                Value<int?> lastBackupAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => AppSettingsTableCompanion.insert(
                id: id,
                displayName: displayName,
                defaultPaydayDay: defaultPaydayDay,
                defaultMonthlyIncome: defaultMonthlyIncome,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                streakFreezesLeft: streakFreezesLeft,
                lastLoggedDate: lastLoggedDate,
                lastFreezeResetWeek: lastFreezeResetWeek,
                biometricLockEnabled: biometricLockEnabled,
                lastBackupAt: lastBackupAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsTableData,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData
        >,
      ),
      AppSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$BudgetPeriodsTableTableCreateCompanionBuilder =
    BudgetPeriodsTableCompanion Function({
      required String id,
      required String label,
      required String startDate,
      required String endDate,
      Value<int> totalIncome,
      Value<int> isClosed,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$BudgetPeriodsTableTableUpdateCompanionBuilder =
    BudgetPeriodsTableCompanion Function({
      Value<String> id,
      Value<String> label,
      Value<String> startDate,
      Value<String> endDate,
      Value<int> totalIncome,
      Value<int> isClosed,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$BudgetPeriodsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BudgetPeriodsTableTable,
          BudgetPeriodsTableData
        > {
  $$BudgetPeriodsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$EnvelopesTableTable, List<EnvelopesTableData>>
  _envelopesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.envelopesTable,
    aliasName: 'budget_periods__id__envelopes__period_id',
  );

  $$EnvelopesTableTableProcessedTableManager get envelopesTableRefs {
    final manager = $$EnvelopesTableTableTableManager(
      $_db,
      $_db.envelopesTable,
    ).filter((f) => f.periodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_envelopesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TransactionsTableTable,
    List<TransactionsTableData>
  >
  _transactionsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionsTable,
        aliasName: 'budget_periods__id__transactions__period_id',
      );

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager = $$TransactionsTableTableTableManager(
      $_db,
      $_db.transactionsTable,
    ).filter((f) => f.periodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BudgetPeriodsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetPeriodsTableTable> {
  $$BudgetPeriodsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isClosed => $composableBuilder(
    column: $table.isClosed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> envelopesTableRefs(
    Expression<bool> Function($$EnvelopesTableTableFilterComposer f) f,
  ) {
    final $$EnvelopesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopesTable,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvelopesTableTableFilterComposer(
            $db: $db,
            $table: $db.envelopesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> transactionsTableRefs(
    Expression<bool> Function($$TransactionsTableTableFilterComposer f) f,
  ) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionsTable,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableTableFilterComposer(
            $db: $db,
            $table: $db.transactionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetPeriodsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetPeriodsTableTable> {
  $$BudgetPeriodsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isClosed => $composableBuilder(
    column: $table.isClosed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetPeriodsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetPeriodsTableTable> {
  $$BudgetPeriodsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isClosed =>
      $composableBuilder(column: $table.isClosed, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> envelopesTableRefs<T extends Object>(
    Expression<T> Function($$EnvelopesTableTableAnnotationComposer a) f,
  ) {
    final $$EnvelopesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopesTable,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvelopesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> transactionsTableRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionsTable,
          getReferencedColumn: (t) => t.periodId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BudgetPeriodsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetPeriodsTableTable,
          BudgetPeriodsTableData,
          $$BudgetPeriodsTableTableFilterComposer,
          $$BudgetPeriodsTableTableOrderingComposer,
          $$BudgetPeriodsTableTableAnnotationComposer,
          $$BudgetPeriodsTableTableCreateCompanionBuilder,
          $$BudgetPeriodsTableTableUpdateCompanionBuilder,
          (BudgetPeriodsTableData, $$BudgetPeriodsTableTableReferences),
          BudgetPeriodsTableData,
          PrefetchHooks Function({
            bool envelopesTableRefs,
            bool transactionsTableRefs,
          })
        > {
  $$BudgetPeriodsTableTableTableManager(
    _$AppDatabase db,
    $BudgetPeriodsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetPeriodsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetPeriodsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetPeriodsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<int> totalIncome = const Value.absent(),
                Value<int> isClosed = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetPeriodsTableCompanion(
                id: id,
                label: label,
                startDate: startDate,
                endDate: endDate,
                totalIncome: totalIncome,
                isClosed: isClosed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String label,
                required String startDate,
                required String endDate,
                Value<int> totalIncome = const Value.absent(),
                Value<int> isClosed = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetPeriodsTableCompanion.insert(
                id: id,
                label: label,
                startDate: startDate,
                endDate: endDate,
                totalIncome: totalIncome,
                isClosed: isClosed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetPeriodsTableTable, BudgetPeriodsTableData>(
                    table,
                  ),
                  $$BudgetPeriodsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({envelopesTableRefs = false, transactionsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (envelopesTableRefs) db.envelopesTable,
                    if (transactionsTableRefs) db.transactionsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (envelopesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          BudgetPeriodsTableData,
                          $BudgetPeriodsTableTable,
                          EnvelopesTableData,
                          $EnvelopesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetPeriodsTableTableReferences
                              ._envelopesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetPeriodsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).envelopesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'period_id',
                          typedResults: items,
                        ),
                      if (transactionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          BudgetPeriodsTableData,
                          $BudgetPeriodsTableTable,
                          TransactionsTableData,
                          $TransactionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetPeriodsTableTableReferences
                              ._transactionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetPeriodsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'period_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BudgetPeriodsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetPeriodsTableTable,
      BudgetPeriodsTableData,
      $$BudgetPeriodsTableTableFilterComposer,
      $$BudgetPeriodsTableTableOrderingComposer,
      $$BudgetPeriodsTableTableAnnotationComposer,
      $$BudgetPeriodsTableTableCreateCompanionBuilder,
      $$BudgetPeriodsTableTableUpdateCompanionBuilder,
      (BudgetPeriodsTableData, $$BudgetPeriodsTableTableReferences),
      BudgetPeriodsTableData,
      PrefetchHooks Function({
        bool envelopesTableRefs,
        bool transactionsTableRefs,
      })
    >;
typedef $$EnvelopesTableTableCreateCompanionBuilder =
    EnvelopesTableCompanion Function({
      required String id,
      required String periodId,
      required String name,
      Value<String> envelopeType,
      required String iconKey,
      required String colorToken,
      Value<int> allocatedAmount,
      Value<int> rolloverInAmount,
      Value<int> includeInSafeToSpend,
      Value<int> sortOrder,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$EnvelopesTableTableUpdateCompanionBuilder =
    EnvelopesTableCompanion Function({
      Value<String> id,
      Value<String> periodId,
      Value<String> name,
      Value<String> envelopeType,
      Value<String> iconKey,
      Value<String> colorToken,
      Value<int> allocatedAmount,
      Value<int> rolloverInAmount,
      Value<int> includeInSafeToSpend,
      Value<int> sortOrder,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$EnvelopesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EnvelopesTableTable,
          EnvelopesTableData
        > {
  $$EnvelopesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BudgetPeriodsTableTable _periodIdTable(_$AppDatabase db) => db
      .budgetPeriodsTable
      .createAlias('envelopes__period_id__budget_periods__id');

  $$BudgetPeriodsTableTableProcessedTableManager get periodId {
    final $_column = $_itemColumn<String>('period_id')!;

    final manager = $$BudgetPeriodsTableTableTableManager(
      $_db,
      $_db.budgetPeriodsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $TransactionSplitsTableTable,
    List<TransactionSplitsTableData>
  >
  _transactionSplitsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionSplitsTable,
        aliasName: 'envelopes__id__transaction_splits__envelope_id',
      );

  $$TransactionSplitsTableTableProcessedTableManager
  get transactionSplitsTableRefs {
    final manager = $$TransactionSplitsTableTableTableManager(
      $_db,
      $_db.transactionSplitsTable,
    ).filter((f) => f.envelopeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionSplitsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EnvelopesTableTableFilterComposer
    extends Composer<_$AppDatabase, $EnvelopesTableTable> {
  $$EnvelopesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeType => $composableBuilder(
    column: $table.envelopeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorToken => $composableBuilder(
    column: $table.colorToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allocatedAmount => $composableBuilder(
    column: $table.allocatedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rolloverInAmount => $composableBuilder(
    column: $table.rolloverInAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get includeInSafeToSpend => $composableBuilder(
    column: $table.includeInSafeToSpend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetPeriodsTableTableFilterComposer get periodId {
    final $$BudgetPeriodsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.budgetPeriodsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetPeriodsTableTableFilterComposer(
            $db: $db,
            $table: $db.budgetPeriodsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transactionSplitsTableRefs(
    Expression<bool> Function($$TransactionSplitsTableTableFilterComposer f) f,
  ) {
    final $$TransactionSplitsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionSplitsTable,
          getReferencedColumn: (t) => t.envelopeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionSplitsTableTableFilterComposer(
                $db: $db,
                $table: $db.transactionSplitsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EnvelopesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $EnvelopesTableTable> {
  $$EnvelopesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeType => $composableBuilder(
    column: $table.envelopeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorToken => $composableBuilder(
    column: $table.colorToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allocatedAmount => $composableBuilder(
    column: $table.allocatedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rolloverInAmount => $composableBuilder(
    column: $table.rolloverInAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get includeInSafeToSpend => $composableBuilder(
    column: $table.includeInSafeToSpend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetPeriodsTableTableOrderingComposer get periodId {
    final $$BudgetPeriodsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.budgetPeriodsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetPeriodsTableTableOrderingComposer(
            $db: $db,
            $table: $db.budgetPeriodsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnvelopesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $EnvelopesTableTable> {
  $$EnvelopesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get envelopeType => $composableBuilder(
    column: $table.envelopeType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get colorToken => $composableBuilder(
    column: $table.colorToken,
    builder: (column) => column,
  );

  GeneratedColumn<int> get allocatedAmount => $composableBuilder(
    column: $table.allocatedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rolloverInAmount => $composableBuilder(
    column: $table.rolloverInAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get includeInSafeToSpend => $composableBuilder(
    column: $table.includeInSafeToSpend,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$BudgetPeriodsTableTableAnnotationComposer get periodId {
    final $$BudgetPeriodsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.periodId,
          referencedTable: $db.budgetPeriodsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BudgetPeriodsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.budgetPeriodsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> transactionSplitsTableRefs<T extends Object>(
    Expression<T> Function($$TransactionSplitsTableTableAnnotationComposer a) f,
  ) {
    final $$TransactionSplitsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionSplitsTable,
          getReferencedColumn: (t) => t.envelopeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionSplitsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionSplitsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EnvelopesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnvelopesTableTable,
          EnvelopesTableData,
          $$EnvelopesTableTableFilterComposer,
          $$EnvelopesTableTableOrderingComposer,
          $$EnvelopesTableTableAnnotationComposer,
          $$EnvelopesTableTableCreateCompanionBuilder,
          $$EnvelopesTableTableUpdateCompanionBuilder,
          (EnvelopesTableData, $$EnvelopesTableTableReferences),
          EnvelopesTableData,
          PrefetchHooks Function({
            bool periodId,
            bool transactionSplitsTableRefs,
          })
        > {
  $$EnvelopesTableTableTableManager(
    _$AppDatabase db,
    $EnvelopesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnvelopesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnvelopesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnvelopesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> periodId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> envelopeType = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> colorToken = const Value.absent(),
                Value<int> allocatedAmount = const Value.absent(),
                Value<int> rolloverInAmount = const Value.absent(),
                Value<int> includeInSafeToSpend = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesTableCompanion(
                id: id,
                periodId: periodId,
                name: name,
                envelopeType: envelopeType,
                iconKey: iconKey,
                colorToken: colorToken,
                allocatedAmount: allocatedAmount,
                rolloverInAmount: rolloverInAmount,
                includeInSafeToSpend: includeInSafeToSpend,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String periodId,
                required String name,
                Value<String> envelopeType = const Value.absent(),
                required String iconKey,
                required String colorToken,
                Value<int> allocatedAmount = const Value.absent(),
                Value<int> rolloverInAmount = const Value.absent(),
                Value<int> includeInSafeToSpend = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesTableCompanion.insert(
                id: id,
                periodId: periodId,
                name: name,
                envelopeType: envelopeType,
                iconKey: iconKey,
                colorToken: colorToken,
                allocatedAmount: allocatedAmount,
                rolloverInAmount: rolloverInAmount,
                includeInSafeToSpend: includeInSafeToSpend,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnvelopesTableTable, EnvelopesTableData>(table),
                  $$EnvelopesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({periodId = false, transactionSplitsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionSplitsTableRefs) db.transactionSplitsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (periodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.periodId,
                            referencedTable: $$EnvelopesTableTableReferences
                                ._periodIdTable(db),
                            referencedColumn: $$EnvelopesTableTableReferences
                                ._periodIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionSplitsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          EnvelopesTableData,
                          $EnvelopesTableTable,
                          TransactionSplitsTableData,
                          $TransactionSplitsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$EnvelopesTableTableReferences
                              ._transactionSplitsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EnvelopesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionSplitsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'envelope_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EnvelopesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnvelopesTableTable,
      EnvelopesTableData,
      $$EnvelopesTableTableFilterComposer,
      $$EnvelopesTableTableOrderingComposer,
      $$EnvelopesTableTableAnnotationComposer,
      $$EnvelopesTableTableCreateCompanionBuilder,
      $$EnvelopesTableTableUpdateCompanionBuilder,
      (EnvelopesTableData, $$EnvelopesTableTableReferences),
      EnvelopesTableData,
      PrefetchHooks Function({bool periodId, bool transactionSplitsTableRefs})
    >;
typedef $$TransactionsTableTableCreateCompanionBuilder =
    TransactionsTableCompanion Function({
      required String id,
      required String periodId,
      Value<String> txType,
      required String merchantName,
      required int totalAmount,
      Value<String?> paymentMethod,
      required String inputSource,
      Value<double?> ocrConfidence,
      Value<String?> note,
      required int occurredAt,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableTableUpdateCompanionBuilder =
    TransactionsTableCompanion Function({
      Value<String> id,
      Value<String> periodId,
      Value<String> txType,
      Value<String> merchantName,
      Value<int> totalAmount,
      Value<String?> paymentMethod,
      Value<String> inputSource,
      Value<double?> ocrConfidence,
      Value<String?> note,
      Value<int> occurredAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$TransactionsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TransactionsTableTable,
          TransactionsTableData
        > {
  $$TransactionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BudgetPeriodsTableTable _periodIdTable(_$AppDatabase db) => db
      .budgetPeriodsTable
      .createAlias('transactions__period_id__budget_periods__id');

  $$BudgetPeriodsTableTableProcessedTableManager get periodId {
    final $_column = $_itemColumn<String>('period_id')!;

    final manager = $$BudgetPeriodsTableTableTableManager(
      $_db,
      $_db.budgetPeriodsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $TransactionSplitsTableTable,
    List<TransactionSplitsTableData>
  >
  _transactionSplitsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionSplitsTable,
        aliasName: 'transactions__id__transaction_splits__transaction_id',
      );

  $$TransactionSplitsTableTableProcessedTableManager
  get transactionSplitsTableRefs {
    final manager = $$TransactionSplitsTableTableTableManager(
      $_db,
      $_db.transactionSplitsTable,
    ).filter((f) => f.transactionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionSplitsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TransactionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get txType => $composableBuilder(
    column: $table.txType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchantName => $composableBuilder(
    column: $table.merchantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputSource => $composableBuilder(
    column: $table.inputSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ocrConfidence => $composableBuilder(
    column: $table.ocrConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetPeriodsTableTableFilterComposer get periodId {
    final $$BudgetPeriodsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.budgetPeriodsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetPeriodsTableTableFilterComposer(
            $db: $db,
            $table: $db.budgetPeriodsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transactionSplitsTableRefs(
    Expression<bool> Function($$TransactionSplitsTableTableFilterComposer f) f,
  ) {
    final $$TransactionSplitsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionSplitsTable,
          getReferencedColumn: (t) => t.transactionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionSplitsTableTableFilterComposer(
                $db: $db,
                $table: $db.transactionSplitsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TransactionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get txType => $composableBuilder(
    column: $table.txType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchantName => $composableBuilder(
    column: $table.merchantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputSource => $composableBuilder(
    column: $table.inputSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ocrConfidence => $composableBuilder(
    column: $table.ocrConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetPeriodsTableTableOrderingComposer get periodId {
    final $$BudgetPeriodsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.budgetPeriodsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetPeriodsTableTableOrderingComposer(
            $db: $db,
            $table: $db.budgetPeriodsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get txType =>
      $composableBuilder(column: $table.txType, builder: (column) => column);

  GeneratedColumn<String> get merchantName => $composableBuilder(
    column: $table.merchantName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inputSource => $composableBuilder(
    column: $table.inputSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ocrConfidence => $composableBuilder(
    column: $table.ocrConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$BudgetPeriodsTableTableAnnotationComposer get periodId {
    final $$BudgetPeriodsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.periodId,
          referencedTable: $db.budgetPeriodsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BudgetPeriodsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.budgetPeriodsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> transactionSplitsTableRefs<T extends Object>(
    Expression<T> Function($$TransactionSplitsTableTableAnnotationComposer a) f,
  ) {
    final $$TransactionSplitsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionSplitsTable,
          getReferencedColumn: (t) => t.transactionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionSplitsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionSplitsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TransactionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTableTable,
          TransactionsTableData,
          $$TransactionsTableTableFilterComposer,
          $$TransactionsTableTableOrderingComposer,
          $$TransactionsTableTableAnnotationComposer,
          $$TransactionsTableTableCreateCompanionBuilder,
          $$TransactionsTableTableUpdateCompanionBuilder,
          (TransactionsTableData, $$TransactionsTableTableReferences),
          TransactionsTableData,
          PrefetchHooks Function({
            bool periodId,
            bool transactionSplitsTableRefs,
          })
        > {
  $$TransactionsTableTableTableManager(
    _$AppDatabase db,
    $TransactionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> periodId = const Value.absent(),
                Value<String> txType = const Value.absent(),
                Value<String> merchantName = const Value.absent(),
                Value<int> totalAmount = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<String> inputSource = const Value.absent(),
                Value<double?> ocrConfidence = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsTableCompanion(
                id: id,
                periodId: periodId,
                txType: txType,
                merchantName: merchantName,
                totalAmount: totalAmount,
                paymentMethod: paymentMethod,
                inputSource: inputSource,
                ocrConfidence: ocrConfidence,
                note: note,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String periodId,
                Value<String> txType = const Value.absent(),
                required String merchantName,
                required int totalAmount,
                Value<String?> paymentMethod = const Value.absent(),
                required String inputSource,
                Value<double?> ocrConfidence = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int occurredAt,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsTableCompanion.insert(
                id: id,
                periodId: periodId,
                txType: txType,
                merchantName: merchantName,
                totalAmount: totalAmount,
                paymentMethod: paymentMethod,
                inputSource: inputSource,
                ocrConfidence: ocrConfidence,
                note: note,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTableTable, TransactionsTableData>(
                    table,
                  ),
                  $$TransactionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({periodId = false, transactionSplitsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionSplitsTableRefs) db.transactionSplitsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (periodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.periodId,
                            referencedTable: $$TransactionsTableTableReferences
                                ._periodIdTable(db),
                            referencedColumn: $$TransactionsTableTableReferences
                                ._periodIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionSplitsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          TransactionsTableData,
                          $TransactionsTableTable,
                          TransactionSplitsTableData,
                          $TransactionSplitsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableTableReferences
                              ._transactionSplitsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionSplitsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'transaction_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TransactionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTableTable,
      TransactionsTableData,
      $$TransactionsTableTableFilterComposer,
      $$TransactionsTableTableOrderingComposer,
      $$TransactionsTableTableAnnotationComposer,
      $$TransactionsTableTableCreateCompanionBuilder,
      $$TransactionsTableTableUpdateCompanionBuilder,
      (TransactionsTableData, $$TransactionsTableTableReferences),
      TransactionsTableData,
      PrefetchHooks Function({bool periodId, bool transactionSplitsTableRefs})
    >;
typedef $$TransactionSplitsTableTableCreateCompanionBuilder =
    TransactionSplitsTableCompanion Function({
      required String id,
      required String transactionId,
      required String envelopeId,
      required int amount,
      Value<String?> itemSummary,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$TransactionSplitsTableTableUpdateCompanionBuilder =
    TransactionSplitsTableCompanion Function({
      Value<String> id,
      Value<String> transactionId,
      Value<String> envelopeId,
      Value<int> amount,
      Value<String?> itemSummary,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$TransactionSplitsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TransactionSplitsTableTable,
          TransactionSplitsTableData
        > {
  $$TransactionSplitsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TransactionsTableTable _transactionIdTable(_$AppDatabase db) => db
      .transactionsTable
      .createAlias('transaction_splits__transaction_id__transactions__id');

  $$TransactionsTableTableProcessedTableManager get transactionId {
    final $_column = $_itemColumn<String>('transaction_id')!;

    final manager = $$TransactionsTableTableTableManager(
      $_db,
      $_db.transactionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EnvelopesTableTable _envelopeIdTable(_$AppDatabase db) => db
      .envelopesTable
      .createAlias('transaction_splits__envelope_id__envelopes__id');

  $$EnvelopesTableTableProcessedTableManager get envelopeId {
    final $_column = $_itemColumn<String>('envelope_id')!;

    final manager = $$EnvelopesTableTableTableManager(
      $_db,
      $_db.envelopesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_envelopeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransactionSplitsTableTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTableTable> {
  $$TransactionSplitsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemSummary => $composableBuilder(
    column: $table.itemSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableTableFilterComposer get transactionId {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactionsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableTableFilterComposer(
            $db: $db,
            $table: $db.transactionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableTableFilterComposer get envelopeId {
    final $$EnvelopesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvelopesTableTableFilterComposer(
            $db: $db,
            $table: $db.envelopesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionSplitsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTableTable> {
  $$TransactionSplitsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemSummary => $composableBuilder(
    column: $table.itemSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableTableOrderingComposer get transactionId {
    final $$TransactionsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionId,
      referencedTable: $db.transactionsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableTableOrderingComposer(
            $db: $db,
            $table: $db.transactionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableTableOrderingComposer get envelopeId {
    final $$EnvelopesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvelopesTableTableOrderingComposer(
            $db: $db,
            $table: $db.envelopesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionSplitsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTableTable> {
  $$TransactionSplitsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get itemSummary => $composableBuilder(
    column: $table.itemSummary,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$TransactionsTableTableAnnotationComposer get transactionId {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.transactionId,
          referencedTable: $db.transactionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$EnvelopesTableTableAnnotationComposer get envelopeId {
    final $$EnvelopesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvelopesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionSplitsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionSplitsTableTable,
          TransactionSplitsTableData,
          $$TransactionSplitsTableTableFilterComposer,
          $$TransactionSplitsTableTableOrderingComposer,
          $$TransactionSplitsTableTableAnnotationComposer,
          $$TransactionSplitsTableTableCreateCompanionBuilder,
          $$TransactionSplitsTableTableUpdateCompanionBuilder,
          (TransactionSplitsTableData, $$TransactionSplitsTableTableReferences),
          TransactionSplitsTableData,
          PrefetchHooks Function({bool transactionId, bool envelopeId})
        > {
  $$TransactionSplitsTableTableTableManager(
    _$AppDatabase db,
    $TransactionSplitsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionSplitsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$TransactionSplitsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TransactionSplitsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> envelopeId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> itemSummary = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionSplitsTableCompanion(
                id: id,
                transactionId: transactionId,
                envelopeId: envelopeId,
                amount: amount,
                itemSummary: itemSummary,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String transactionId,
                required String envelopeId,
                required int amount,
                Value<String?> itemSummary = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionSplitsTableCompanion.insert(
                id: id,
                transactionId: transactionId,
                envelopeId: envelopeId,
                amount: amount,
                itemSummary: itemSummary,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $TransactionSplitsTableTable,
                    TransactionSplitsTableData
                  >(table),
                  $$TransactionSplitsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionId = false, envelopeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transactionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.transactionId,
                        referencedTable: $$TransactionSplitsTableTableReferences
                            ._transactionIdTable(db),
                        referencedColumn:
                            $$TransactionSplitsTableTableReferences
                                ._transactionIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (envelopeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.envelopeId,
                        referencedTable: $$TransactionSplitsTableTableReferences
                            ._envelopeIdTable(db),
                        referencedColumn:
                            $$TransactionSplitsTableTableReferences
                                ._envelopeIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TransactionSplitsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionSplitsTableTable,
      TransactionSplitsTableData,
      $$TransactionSplitsTableTableFilterComposer,
      $$TransactionSplitsTableTableOrderingComposer,
      $$TransactionSplitsTableTableAnnotationComposer,
      $$TransactionSplitsTableTableCreateCompanionBuilder,
      $$TransactionSplitsTableTableUpdateCompanionBuilder,
      (TransactionSplitsTableData, $$TransactionSplitsTableTableReferences),
      TransactionSplitsTableData,
      PrefetchHooks Function({bool transactionId, bool envelopeId})
    >;
typedef $$MerchantCategoryRulesTableTableCreateCompanionBuilder =
    MerchantCategoryRulesTableCompanion Function({
      required String id,
      required String normalizedMerchant,
      required String preferredEnvelopeName,
      Value<int> matchCount,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$MerchantCategoryRulesTableTableUpdateCompanionBuilder =
    MerchantCategoryRulesTableCompanion Function({
      Value<String> id,
      Value<String> normalizedMerchant,
      Value<String> preferredEnvelopeName,
      Value<int> matchCount,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$MerchantCategoryRulesTableTableFilterComposer
    extends Composer<_$AppDatabase, $MerchantCategoryRulesTableTable> {
  $$MerchantCategoryRulesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedMerchant => $composableBuilder(
    column: $table.normalizedMerchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredEnvelopeName => $composableBuilder(
    column: $table.preferredEnvelopeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchCount => $composableBuilder(
    column: $table.matchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MerchantCategoryRulesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MerchantCategoryRulesTableTable> {
  $$MerchantCategoryRulesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedMerchant => $composableBuilder(
    column: $table.normalizedMerchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredEnvelopeName => $composableBuilder(
    column: $table.preferredEnvelopeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchCount => $composableBuilder(
    column: $table.matchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MerchantCategoryRulesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MerchantCategoryRulesTableTable> {
  $$MerchantCategoryRulesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get normalizedMerchant => $composableBuilder(
    column: $table.normalizedMerchant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredEnvelopeName => $composableBuilder(
    column: $table.preferredEnvelopeName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchCount => $composableBuilder(
    column: $table.matchCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MerchantCategoryRulesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MerchantCategoryRulesTableTable,
          MerchantCategoryRulesTableData,
          $$MerchantCategoryRulesTableTableFilterComposer,
          $$MerchantCategoryRulesTableTableOrderingComposer,
          $$MerchantCategoryRulesTableTableAnnotationComposer,
          $$MerchantCategoryRulesTableTableCreateCompanionBuilder,
          $$MerchantCategoryRulesTableTableUpdateCompanionBuilder,
          (
            MerchantCategoryRulesTableData,
            BaseReferences<
              _$AppDatabase,
              $MerchantCategoryRulesTableTable,
              MerchantCategoryRulesTableData
            >,
          ),
          MerchantCategoryRulesTableData,
          PrefetchHooks Function()
        > {
  $$MerchantCategoryRulesTableTableTableManager(
    _$AppDatabase db,
    $MerchantCategoryRulesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantCategoryRulesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MerchantCategoryRulesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MerchantCategoryRulesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> normalizedMerchant = const Value.absent(),
                Value<String> preferredEnvelopeName = const Value.absent(),
                Value<int> matchCount = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoryRulesTableCompanion(
                id: id,
                normalizedMerchant: normalizedMerchant,
                preferredEnvelopeName: preferredEnvelopeName,
                matchCount: matchCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String normalizedMerchant,
                required String preferredEnvelopeName,
                Value<int> matchCount = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoryRulesTableCompanion.insert(
                id: id,
                normalizedMerchant: normalizedMerchant,
                preferredEnvelopeName: preferredEnvelopeName,
                matchCount: matchCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MerchantCategoryRulesTableTable,
                    MerchantCategoryRulesTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MerchantCategoryRulesTableTable,
                    MerchantCategoryRulesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantCategoryRulesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MerchantCategoryRulesTableTable,
      MerchantCategoryRulesTableData,
      $$MerchantCategoryRulesTableTableFilterComposer,
      $$MerchantCategoryRulesTableTableOrderingComposer,
      $$MerchantCategoryRulesTableTableAnnotationComposer,
      $$MerchantCategoryRulesTableTableCreateCompanionBuilder,
      $$MerchantCategoryRulesTableTableUpdateCompanionBuilder,
      (
        MerchantCategoryRulesTableData,
        BaseReferences<
          _$AppDatabase,
          $MerchantCategoryRulesTableTable,
          MerchantCategoryRulesTableData
        >,
      ),
      MerchantCategoryRulesTableData,
      PrefetchHooks Function()
    >;
typedef $$RewardGoalsTableTableCreateCompanionBuilder =
    RewardGoalsTableCompanion Function({
      required String id,
      required String title,
      required String iconKey,
      required int targetAmount,
      Value<int> savedAmount,
      Value<int> isAchieved,
      Value<int?> achievedAt,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$RewardGoalsTableTableUpdateCompanionBuilder =
    RewardGoalsTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> iconKey,
      Value<int> targetAmount,
      Value<int> savedAmount,
      Value<int> isAchieved,
      Value<int?> achievedAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$RewardGoalsTableTableFilterComposer
    extends Composer<_$AppDatabase, $RewardGoalsTableTable> {
  $$RewardGoalsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isAchieved => $composableBuilder(
    column: $table.isAchieved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardGoalsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RewardGoalsTableTable> {
  $$RewardGoalsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isAchieved => $composableBuilder(
    column: $table.isAchieved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardGoalsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RewardGoalsTableTable> {
  $$RewardGoalsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isAchieved => $composableBuilder(
    column: $table.isAchieved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$RewardGoalsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RewardGoalsTableTable,
          RewardGoalsTableData,
          $$RewardGoalsTableTableFilterComposer,
          $$RewardGoalsTableTableOrderingComposer,
          $$RewardGoalsTableTableAnnotationComposer,
          $$RewardGoalsTableTableCreateCompanionBuilder,
          $$RewardGoalsTableTableUpdateCompanionBuilder,
          (
            RewardGoalsTableData,
            BaseReferences<
              _$AppDatabase,
              $RewardGoalsTableTable,
              RewardGoalsTableData
            >,
          ),
          RewardGoalsTableData,
          PrefetchHooks Function()
        > {
  $$RewardGoalsTableTableTableManager(
    _$AppDatabase db,
    $RewardGoalsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardGoalsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardGoalsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardGoalsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> targetAmount = const Value.absent(),
                Value<int> savedAmount = const Value.absent(),
                Value<int> isAchieved = const Value.absent(),
                Value<int?> achievedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RewardGoalsTableCompanion(
                id: id,
                title: title,
                iconKey: iconKey,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                isAchieved: isAchieved,
                achievedAt: achievedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String iconKey,
                required int targetAmount,
                Value<int> savedAmount = const Value.absent(),
                Value<int> isAchieved = const Value.absent(),
                Value<int?> achievedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RewardGoalsTableCompanion.insert(
                id: id,
                title: title,
                iconKey: iconKey,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                isAchieved: isAchieved,
                achievedAt: achievedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RewardGoalsTableTable, RewardGoalsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RewardGoalsTableTable,
                    RewardGoalsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RewardGoalsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RewardGoalsTableTable,
      RewardGoalsTableData,
      $$RewardGoalsTableTableFilterComposer,
      $$RewardGoalsTableTableOrderingComposer,
      $$RewardGoalsTableTableAnnotationComposer,
      $$RewardGoalsTableTableCreateCompanionBuilder,
      $$RewardGoalsTableTableUpdateCompanionBuilder,
      (
        RewardGoalsTableData,
        BaseReferences<
          _$AppDatabase,
          $RewardGoalsTableTable,
          RewardGoalsTableData
        >,
      ),
      RewardGoalsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$BudgetPeriodsTableTableTableManager get budgetPeriodsTable =>
      $$BudgetPeriodsTableTableTableManager(_db, _db.budgetPeriodsTable);
  $$EnvelopesTableTableTableManager get envelopesTable =>
      $$EnvelopesTableTableTableManager(_db, _db.envelopesTable);
  $$TransactionsTableTableTableManager get transactionsTable =>
      $$TransactionsTableTableTableManager(_db, _db.transactionsTable);
  $$TransactionSplitsTableTableTableManager get transactionSplitsTable =>
      $$TransactionSplitsTableTableTableManager(
        _db,
        _db.transactionSplitsTable,
      );
  $$MerchantCategoryRulesTableTableTableManager
  get merchantCategoryRulesTable =>
      $$MerchantCategoryRulesTableTableTableManager(
        _db,
        _db.merchantCategoryRulesTable,
      );
  $$RewardGoalsTableTableTableManager get rewardGoalsTable =>
      $$RewardGoalsTableTableTableManager(_db, _db.rewardGoalsTable);
}
