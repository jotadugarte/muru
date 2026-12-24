// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, email, passwordHash, writtenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {email},
  ];
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String id;
  final String email;
  final String passwordHash;
  final DateTime writtenAt;
  const User({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['password_hash'] = Variable<String>(passwordHash);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      email: Value(email),
      passwordHash: Value(passwordHash),
      writtenAt: Value(writtenAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? passwordHash,
    DateTime? writtenAt,
  }) => User(
    id: id ?? this.id,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, email, passwordHash, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.email == this.email &&
          other.passwordHash == this.passwordHash &&
          other.writtenAt == this.writtenAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> passwordHash;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String email,
    this.passwordHash = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       email = Value(email),
       writtenAt = Value(writtenAt);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? passwordHash,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? email,
    Value<String>? passwordHash,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PasswordResetRowsTable extends PasswordResetRows
    with TableInfo<$PasswordResetRowsTable, PasswordResetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PasswordResetRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [token, userId, expiresAt, writtenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'password_reset_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PasswordResetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {token};
  @override
  PasswordResetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PasswordResetRow(
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $PasswordResetRowsTable createAlias(String alias) {
    return $PasswordResetRowsTable(attachedDatabase, alias);
  }
}

class PasswordResetRow extends DataClass
    implements Insertable<PasswordResetRow> {
  final String token;
  final String userId;
  final DateTime expiresAt;
  final DateTime writtenAt;
  const PasswordResetRow({
    required this.token,
    required this.userId,
    required this.expiresAt,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['token'] = Variable<String>(token);
    map['user_id'] = Variable<String>(userId);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  PasswordResetRowsCompanion toCompanion(bool nullToAbsent) {
    return PasswordResetRowsCompanion(
      token: Value(token),
      userId: Value(userId),
      expiresAt: Value(expiresAt),
      writtenAt: Value(writtenAt),
    );
  }

  factory PasswordResetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PasswordResetRow(
      token: serializer.fromJson<String>(json['token']),
      userId: serializer.fromJson<String>(json['userId']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'token': serializer.toJson<String>(token),
      'userId': serializer.toJson<String>(userId),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  PasswordResetRow copyWith({
    String? token,
    String? userId,
    DateTime? expiresAt,
    DateTime? writtenAt,
  }) => PasswordResetRow(
    token: token ?? this.token,
    userId: userId ?? this.userId,
    expiresAt: expiresAt ?? this.expiresAt,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  PasswordResetRow copyWithCompanion(PasswordResetRowsCompanion data) {
    return PasswordResetRow(
      token: data.token.present ? data.token.value : this.token,
      userId: data.userId.present ? data.userId.value : this.userId,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PasswordResetRow(')
          ..write('token: $token, ')
          ..write('userId: $userId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(token, userId, expiresAt, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PasswordResetRow &&
          other.token == this.token &&
          other.userId == this.userId &&
          other.expiresAt == this.expiresAt &&
          other.writtenAt == this.writtenAt);
}

class PasswordResetRowsCompanion extends UpdateCompanion<PasswordResetRow> {
  final Value<String> token;
  final Value<String> userId;
  final Value<DateTime> expiresAt;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const PasswordResetRowsCompanion({
    this.token = const Value.absent(),
    this.userId = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PasswordResetRowsCompanion.insert({
    required String token,
    required String userId,
    required DateTime expiresAt,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : token = Value(token),
       userId = Value(userId),
       expiresAt = Value(expiresAt),
       writtenAt = Value(writtenAt);
  static Insertable<PasswordResetRow> custom({
    Expression<String>? token,
    Expression<String>? userId,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (token != null) 'token': token,
      if (userId != null) 'user_id': userId,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PasswordResetRowsCompanion copyWith({
    Value<String>? token,
    Value<String>? userId,
    Value<DateTime>? expiresAt,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return PasswordResetRowsCompanion(
      token: token ?? this.token,
      userId: userId ?? this.userId,
      expiresAt: expiresAt ?? this.expiresAt,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PasswordResetRowsCompanion(')
          ..write('token: $token, ')
          ..write('userId: $userId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HouseholdsTable extends Households
    with TableInfo<$HouseholdsTable, Household> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HouseholdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ownerUserId, writtenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'households';
  @override
  VerificationContext validateIntegrity(
    Insertable<Household> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Household map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Household(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $HouseholdsTable createAlias(String alias) {
    return $HouseholdsTable(attachedDatabase, alias);
  }
}

class Household extends DataClass implements Insertable<Household> {
  final String id;
  final String ownerUserId;
  final DateTime writtenAt;
  const Household({
    required this.id,
    required this.ownerUserId,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  HouseholdsCompanion toCompanion(bool nullToAbsent) {
    return HouseholdsCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      writtenAt: Value(writtenAt),
    );
  }

  factory Household.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Household(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  Household copyWith({String? id, String? ownerUserId, DateTime? writtenAt}) =>
      Household(
        id: id ?? this.id,
        ownerUserId: ownerUserId ?? this.ownerUserId,
        writtenAt: writtenAt ?? this.writtenAt,
      );
  Household copyWithCompanion(HouseholdsCompanion data) {
    return Household(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Household(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerUserId, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Household &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.writtenAt == this.writtenAt);
}

class HouseholdsCompanion extends UpdateCompanion<Household> {
  final Value<String> id;
  final Value<String> ownerUserId;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const HouseholdsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HouseholdsCompanion.insert({
    required String id,
    required String ownerUserId,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerUserId = Value(ownerUserId),
       writtenAt = Value(writtenAt);
  static Insertable<Household> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HouseholdsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerUserId,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return HouseholdsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HouseholdsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParticipantesTable extends Participantes
    with TableInfo<$ParticipantesTable, Participante> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParticipantesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    userId,
    role,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'participantes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Participante> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userId},
  ];
  @override
  Participante map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Participante(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $ParticipantesTable createAlias(String alias) {
    return $ParticipantesTable(attachedDatabase, alias);
  }
}

class Participante extends DataClass implements Insertable<Participante> {
  final String id;
  final String householdId;
  final String userId;
  final String role;
  final DateTime writtenAt;
  const Participante({
    required this.id,
    required this.householdId,
    required this.userId,
    required this.role,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  ParticipantesCompanion toCompanion(bool nullToAbsent) {
    return ParticipantesCompanion(
      id: Value(id),
      householdId: Value(householdId),
      userId: Value(userId),
      role: Value(role),
      writtenAt: Value(writtenAt),
    );
  }

  factory Participante.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Participante(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  Participante copyWith({
    String? id,
    String? householdId,
    String? userId,
    String? role,
    DateTime? writtenAt,
  }) => Participante(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    userId: userId ?? this.userId,
    role: role ?? this.role,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  Participante copyWithCompanion(ParticipantesCompanion data) {
    return Participante(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Participante(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, householdId, userId, role, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Participante &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.writtenAt == this.writtenAt);
}

class ParticipantesCompanion extends UpdateCompanion<Participante> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> userId;
  final Value<String> role;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const ParticipantesCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParticipantesCompanion.insert({
    required String id,
    required String householdId,
    required String userId,
    required String role,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       userId = Value(userId),
       role = Value(role),
       writtenAt = Value(writtenAt);
  static Insertable<Participante> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParticipantesCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? userId,
    Value<String>? role,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return ParticipantesCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParticipantesCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PetsTable extends Pets with TableInfo<$PetsTable, Pet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _physiqueMeta = const VerificationMeta(
    'physique',
  );
  @override
  late final GeneratedColumn<String> physique = GeneratedColumn<String>(
    'physique',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ageLabelMeta = const VerificationMeta(
    'ageLabel',
  );
  @override
  late final GeneratedColumn<String> ageLabel = GeneratedColumn<String>(
    'age_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _personalityMeta = const VerificationMeta(
    'personality',
  );
  @override
  late final GeneratedColumn<String> personality = GeneratedColumn<String>(
    'personality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _likesMeta = const VerificationMeta('likes');
  @override
  late final GeneratedColumn<String> likes = GeneratedColumn<String>(
    'likes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fearsMeta = const VerificationMeta('fears');
  @override
  late final GeneratedColumn<String> fears = GeneratedColumn<String>(
    'fears',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _treatsToysFoodMeta = const VerificationMeta(
    'treatsToysFood',
  );
  @override
  late final GeneratedColumn<String> treatsToysFood = GeneratedColumn<String>(
    'treats_toys_food',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _careInstructionsMeta = const VerificationMeta(
    'careInstructions',
  );
  @override
  late final GeneratedColumn<String> careInstructions = GeneratedColumn<String>(
    'care_instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _medicalNotesMeta = const VerificationMeta(
    'medicalNotes',
  );
  @override
  late final GeneratedColumn<String> medicalNotes = GeneratedColumn<String>(
    'medical_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _preferredWeightUnitMeta =
      const VerificationMeta('preferredWeightUnit');
  @override
  late final GeneratedColumn<String> preferredWeightUnit =
      GeneratedColumn<String>(
        'preferred_weight_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('kg'),
      );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    species,
    name,
    physique,
    ageLabel,
    personality,
    likes,
    fears,
    treatsToysFood,
    careInstructions,
    medicalNotes,
    photoPath,
    archived,
    preferredWeightUnit,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('physique')) {
      context.handle(
        _physiqueMeta,
        physique.isAcceptableOrUnknown(data['physique']!, _physiqueMeta),
      );
    }
    if (data.containsKey('age_label')) {
      context.handle(
        _ageLabelMeta,
        ageLabel.isAcceptableOrUnknown(data['age_label']!, _ageLabelMeta),
      );
    }
    if (data.containsKey('personality')) {
      context.handle(
        _personalityMeta,
        personality.isAcceptableOrUnknown(
          data['personality']!,
          _personalityMeta,
        ),
      );
    }
    if (data.containsKey('likes')) {
      context.handle(
        _likesMeta,
        likes.isAcceptableOrUnknown(data['likes']!, _likesMeta),
      );
    }
    if (data.containsKey('fears')) {
      context.handle(
        _fearsMeta,
        fears.isAcceptableOrUnknown(data['fears']!, _fearsMeta),
      );
    }
    if (data.containsKey('treats_toys_food')) {
      context.handle(
        _treatsToysFoodMeta,
        treatsToysFood.isAcceptableOrUnknown(
          data['treats_toys_food']!,
          _treatsToysFoodMeta,
        ),
      );
    }
    if (data.containsKey('care_instructions')) {
      context.handle(
        _careInstructionsMeta,
        careInstructions.isAcceptableOrUnknown(
          data['care_instructions']!,
          _careInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('medical_notes')) {
      context.handle(
        _medicalNotesMeta,
        medicalNotes.isAcceptableOrUnknown(
          data['medical_notes']!,
          _medicalNotesMeta,
        ),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('preferred_weight_unit')) {
      context.handle(
        _preferredWeightUnitMeta,
        preferredWeightUnit.isAcceptableOrUnknown(
          data['preferred_weight_unit']!,
          _preferredWeightUnitMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      physique: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}physique'],
      )!,
      ageLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_label'],
      )!,
      personality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personality'],
      )!,
      likes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}likes'],
      )!,
      fears: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fears'],
      )!,
      treatsToysFood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}treats_toys_food'],
      )!,
      careInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}care_instructions'],
      )!,
      medicalNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medical_notes'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      preferredWeightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_weight_unit'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $PetsTable createAlias(String alias) {
    return $PetsTable(attachedDatabase, alias);
  }
}

class Pet extends DataClass implements Insertable<Pet> {
  final String id;
  final String householdId;
  final String species;
  final String name;
  final String physique;
  final String ageLabel;
  final String personality;
  final String likes;
  final String fears;
  final String treatsToysFood;
  final String careInstructions;
  final String medicalNotes;
  final String photoPath;
  final bool archived;
  final String preferredWeightUnit;
  final DateTime writtenAt;
  const Pet({
    required this.id,
    required this.householdId,
    required this.species,
    required this.name,
    required this.physique,
    required this.ageLabel,
    required this.personality,
    required this.likes,
    required this.fears,
    required this.treatsToysFood,
    required this.careInstructions,
    required this.medicalNotes,
    required this.photoPath,
    required this.archived,
    required this.preferredWeightUnit,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['species'] = Variable<String>(species);
    map['name'] = Variable<String>(name);
    map['physique'] = Variable<String>(physique);
    map['age_label'] = Variable<String>(ageLabel);
    map['personality'] = Variable<String>(personality);
    map['likes'] = Variable<String>(likes);
    map['fears'] = Variable<String>(fears);
    map['treats_toys_food'] = Variable<String>(treatsToysFood);
    map['care_instructions'] = Variable<String>(careInstructions);
    map['medical_notes'] = Variable<String>(medicalNotes);
    map['photo_path'] = Variable<String>(photoPath);
    map['archived'] = Variable<bool>(archived);
    map['preferred_weight_unit'] = Variable<String>(preferredWeightUnit);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  PetsCompanion toCompanion(bool nullToAbsent) {
    return PetsCompanion(
      id: Value(id),
      householdId: Value(householdId),
      species: Value(species),
      name: Value(name),
      physique: Value(physique),
      ageLabel: Value(ageLabel),
      personality: Value(personality),
      likes: Value(likes),
      fears: Value(fears),
      treatsToysFood: Value(treatsToysFood),
      careInstructions: Value(careInstructions),
      medicalNotes: Value(medicalNotes),
      photoPath: Value(photoPath),
      archived: Value(archived),
      preferredWeightUnit: Value(preferredWeightUnit),
      writtenAt: Value(writtenAt),
    );
  }

  factory Pet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pet(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      species: serializer.fromJson<String>(json['species']),
      name: serializer.fromJson<String>(json['name']),
      physique: serializer.fromJson<String>(json['physique']),
      ageLabel: serializer.fromJson<String>(json['ageLabel']),
      personality: serializer.fromJson<String>(json['personality']),
      likes: serializer.fromJson<String>(json['likes']),
      fears: serializer.fromJson<String>(json['fears']),
      treatsToysFood: serializer.fromJson<String>(json['treatsToysFood']),
      careInstructions: serializer.fromJson<String>(json['careInstructions']),
      medicalNotes: serializer.fromJson<String>(json['medicalNotes']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      archived: serializer.fromJson<bool>(json['archived']),
      preferredWeightUnit: serializer.fromJson<String>(
        json['preferredWeightUnit'],
      ),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'species': serializer.toJson<String>(species),
      'name': serializer.toJson<String>(name),
      'physique': serializer.toJson<String>(physique),
      'ageLabel': serializer.toJson<String>(ageLabel),
      'personality': serializer.toJson<String>(personality),
      'likes': serializer.toJson<String>(likes),
      'fears': serializer.toJson<String>(fears),
      'treatsToysFood': serializer.toJson<String>(treatsToysFood),
      'careInstructions': serializer.toJson<String>(careInstructions),
      'medicalNotes': serializer.toJson<String>(medicalNotes),
      'photoPath': serializer.toJson<String>(photoPath),
      'archived': serializer.toJson<bool>(archived),
      'preferredWeightUnit': serializer.toJson<String>(preferredWeightUnit),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  Pet copyWith({
    String? id,
    String? householdId,
    String? species,
    String? name,
    String? physique,
    String? ageLabel,
    String? personality,
    String? likes,
    String? fears,
    String? treatsToysFood,
    String? careInstructions,
    String? medicalNotes,
    String? photoPath,
    bool? archived,
    String? preferredWeightUnit,
    DateTime? writtenAt,
  }) => Pet(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    species: species ?? this.species,
    name: name ?? this.name,
    physique: physique ?? this.physique,
    ageLabel: ageLabel ?? this.ageLabel,
    personality: personality ?? this.personality,
    likes: likes ?? this.likes,
    fears: fears ?? this.fears,
    treatsToysFood: treatsToysFood ?? this.treatsToysFood,
    careInstructions: careInstructions ?? this.careInstructions,
    medicalNotes: medicalNotes ?? this.medicalNotes,
    photoPath: photoPath ?? this.photoPath,
    archived: archived ?? this.archived,
    preferredWeightUnit: preferredWeightUnit ?? this.preferredWeightUnit,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  Pet copyWithCompanion(PetsCompanion data) {
    return Pet(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      species: data.species.present ? data.species.value : this.species,
      name: data.name.present ? data.name.value : this.name,
      physique: data.physique.present ? data.physique.value : this.physique,
      ageLabel: data.ageLabel.present ? data.ageLabel.value : this.ageLabel,
      personality: data.personality.present
          ? data.personality.value
          : this.personality,
      likes: data.likes.present ? data.likes.value : this.likes,
      fears: data.fears.present ? data.fears.value : this.fears,
      treatsToysFood: data.treatsToysFood.present
          ? data.treatsToysFood.value
          : this.treatsToysFood,
      careInstructions: data.careInstructions.present
          ? data.careInstructions.value
          : this.careInstructions,
      medicalNotes: data.medicalNotes.present
          ? data.medicalNotes.value
          : this.medicalNotes,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      archived: data.archived.present ? data.archived.value : this.archived,
      preferredWeightUnit: data.preferredWeightUnit.present
          ? data.preferredWeightUnit.value
          : this.preferredWeightUnit,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pet(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('species: $species, ')
          ..write('name: $name, ')
          ..write('physique: $physique, ')
          ..write('ageLabel: $ageLabel, ')
          ..write('personality: $personality, ')
          ..write('likes: $likes, ')
          ..write('fears: $fears, ')
          ..write('treatsToysFood: $treatsToysFood, ')
          ..write('careInstructions: $careInstructions, ')
          ..write('medicalNotes: $medicalNotes, ')
          ..write('photoPath: $photoPath, ')
          ..write('archived: $archived, ')
          ..write('preferredWeightUnit: $preferredWeightUnit, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    species,
    name,
    physique,
    ageLabel,
    personality,
    likes,
    fears,
    treatsToysFood,
    careInstructions,
    medicalNotes,
    photoPath,
    archived,
    preferredWeightUnit,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pet &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.species == this.species &&
          other.name == this.name &&
          other.physique == this.physique &&
          other.ageLabel == this.ageLabel &&
          other.personality == this.personality &&
          other.likes == this.likes &&
          other.fears == this.fears &&
          other.treatsToysFood == this.treatsToysFood &&
          other.careInstructions == this.careInstructions &&
          other.medicalNotes == this.medicalNotes &&
          other.photoPath == this.photoPath &&
          other.archived == this.archived &&
          other.preferredWeightUnit == this.preferredWeightUnit &&
          other.writtenAt == this.writtenAt);
}

class PetsCompanion extends UpdateCompanion<Pet> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> species;
  final Value<String> name;
  final Value<String> physique;
  final Value<String> ageLabel;
  final Value<String> personality;
  final Value<String> likes;
  final Value<String> fears;
  final Value<String> treatsToysFood;
  final Value<String> careInstructions;
  final Value<String> medicalNotes;
  final Value<String> photoPath;
  final Value<bool> archived;
  final Value<String> preferredWeightUnit;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const PetsCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.species = const Value.absent(),
    this.name = const Value.absent(),
    this.physique = const Value.absent(),
    this.ageLabel = const Value.absent(),
    this.personality = const Value.absent(),
    this.likes = const Value.absent(),
    this.fears = const Value.absent(),
    this.treatsToysFood = const Value.absent(),
    this.careInstructions = const Value.absent(),
    this.medicalNotes = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.archived = const Value.absent(),
    this.preferredWeightUnit = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PetsCompanion.insert({
    required String id,
    required String householdId,
    required String species,
    required String name,
    this.physique = const Value.absent(),
    this.ageLabel = const Value.absent(),
    this.personality = const Value.absent(),
    this.likes = const Value.absent(),
    this.fears = const Value.absent(),
    this.treatsToysFood = const Value.absent(),
    this.careInstructions = const Value.absent(),
    this.medicalNotes = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.archived = const Value.absent(),
    this.preferredWeightUnit = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       species = Value(species),
       name = Value(name),
       writtenAt = Value(writtenAt);
  static Insertable<Pet> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? species,
    Expression<String>? name,
    Expression<String>? physique,
    Expression<String>? ageLabel,
    Expression<String>? personality,
    Expression<String>? likes,
    Expression<String>? fears,
    Expression<String>? treatsToysFood,
    Expression<String>? careInstructions,
    Expression<String>? medicalNotes,
    Expression<String>? photoPath,
    Expression<bool>? archived,
    Expression<String>? preferredWeightUnit,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (species != null) 'species': species,
      if (name != null) 'name': name,
      if (physique != null) 'physique': physique,
      if (ageLabel != null) 'age_label': ageLabel,
      if (personality != null) 'personality': personality,
      if (likes != null) 'likes': likes,
      if (fears != null) 'fears': fears,
      if (treatsToysFood != null) 'treats_toys_food': treatsToysFood,
      if (careInstructions != null) 'care_instructions': careInstructions,
      if (medicalNotes != null) 'medical_notes': medicalNotes,
      if (photoPath != null) 'photo_path': photoPath,
      if (archived != null) 'archived': archived,
      if (preferredWeightUnit != null)
        'preferred_weight_unit': preferredWeightUnit,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PetsCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? species,
    Value<String>? name,
    Value<String>? physique,
    Value<String>? ageLabel,
    Value<String>? personality,
    Value<String>? likes,
    Value<String>? fears,
    Value<String>? treatsToysFood,
    Value<String>? careInstructions,
    Value<String>? medicalNotes,
    Value<String>? photoPath,
    Value<bool>? archived,
    Value<String>? preferredWeightUnit,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return PetsCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      species: species ?? this.species,
      name: name ?? this.name,
      physique: physique ?? this.physique,
      ageLabel: ageLabel ?? this.ageLabel,
      personality: personality ?? this.personality,
      likes: likes ?? this.likes,
      fears: fears ?? this.fears,
      treatsToysFood: treatsToysFood ?? this.treatsToysFood,
      careInstructions: careInstructions ?? this.careInstructions,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      photoPath: photoPath ?? this.photoPath,
      archived: archived ?? this.archived,
      preferredWeightUnit: preferredWeightUnit ?? this.preferredWeightUnit,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (physique.present) {
      map['physique'] = Variable<String>(physique.value);
    }
    if (ageLabel.present) {
      map['age_label'] = Variable<String>(ageLabel.value);
    }
    if (personality.present) {
      map['personality'] = Variable<String>(personality.value);
    }
    if (likes.present) {
      map['likes'] = Variable<String>(likes.value);
    }
    if (fears.present) {
      map['fears'] = Variable<String>(fears.value);
    }
    if (treatsToysFood.present) {
      map['treats_toys_food'] = Variable<String>(treatsToysFood.value);
    }
    if (careInstructions.present) {
      map['care_instructions'] = Variable<String>(careInstructions.value);
    }
    if (medicalNotes.present) {
      map['medical_notes'] = Variable<String>(medicalNotes.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (preferredWeightUnit.present) {
      map['preferred_weight_unit'] = Variable<String>(
        preferredWeightUnit.value,
      );
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetsCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('species: $species, ')
          ..write('name: $name, ')
          ..write('physique: $physique, ')
          ..write('ageLabel: $ageLabel, ')
          ..write('personality: $personality, ')
          ..write('likes: $likes, ')
          ..write('fears: $fears, ')
          ..write('treatsToysFood: $treatsToysFood, ')
          ..write('careInstructions: $careInstructions, ')
          ..write('medicalNotes: $medicalNotes, ')
          ..write('photoPath: $photoPath, ')
          ..write('archived: $archived, ')
          ..write('preferredWeightUnit: $preferredWeightUnit, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InviteRowsTable extends InviteRows
    with TableInfo<$InviteRowsTable, InviteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InviteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, householdId, code, writtenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invite_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<InviteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InviteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InviteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $InviteRowsTable createAlias(String alias) {
    return $InviteRowsTable(attachedDatabase, alias);
  }
}

class InviteRow extends DataClass implements Insertable<InviteRow> {
  final String id;
  final String householdId;
  final String code;
  final DateTime writtenAt;
  const InviteRow({
    required this.id,
    required this.householdId,
    required this.code,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['code'] = Variable<String>(code);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  InviteRowsCompanion toCompanion(bool nullToAbsent) {
    return InviteRowsCompanion(
      id: Value(id),
      householdId: Value(householdId),
      code: Value(code),
      writtenAt: Value(writtenAt),
    );
  }

  factory InviteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InviteRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      code: serializer.fromJson<String>(json['code']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'code': serializer.toJson<String>(code),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  InviteRow copyWith({
    String? id,
    String? householdId,
    String? code,
    DateTime? writtenAt,
  }) => InviteRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    code: code ?? this.code,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  InviteRow copyWithCompanion(InviteRowsCompanion data) {
    return InviteRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      code: data.code.present ? data.code.value : this.code,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InviteRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('code: $code, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, householdId, code, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InviteRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.code == this.code &&
          other.writtenAt == this.writtenAt);
}

class InviteRowsCompanion extends UpdateCompanion<InviteRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> code;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const InviteRowsCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.code = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InviteRowsCompanion.insert({
    required String id,
    required String householdId,
    required String code,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       code = Value(code),
       writtenAt = Value(writtenAt);
  static Insertable<InviteRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? code,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (code != null) 'code': code,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InviteRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? code,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return InviteRowsCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      code: code ?? this.code,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InviteRowsCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('code: $code, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanCatalogCacheTable extends PlanCatalogCache
    with TableInfo<$PlanCatalogCacheTable, PlanCatalogCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanCatalogCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<String> tier = GeneratedColumn<String>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxSeatsMeta = const VerificationMeta(
    'maxSeats',
  );
  @override
  late final GeneratedColumn<int> maxSeats = GeneratedColumn<int>(
    'max_seats',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxLocalDocumentBytesMeta =
      const VerificationMeta('maxLocalDocumentBytes');
  @override
  late final GeneratedColumn<int> maxLocalDocumentBytes = GeneratedColumn<int>(
    'max_local_document_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5242880),
  );
  static const VerificationMeta _maxPetsMeta = const VerificationMeta(
    'maxPets',
  );
  @override
  late final GeneratedColumn<int> maxPets = GeneratedColumn<int>(
    'max_pets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _featuresJsonMeta = const VerificationMeta(
    'featuresJson',
  );
  @override
  late final GeneratedColumn<String> featuresJson = GeneratedColumn<String>(
    'features_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _maxFileSizeBytesMeta = const VerificationMeta(
    'maxFileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> maxFileSizeBytes = GeneratedColumn<int>(
    'max_file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10485760),
  );
  static const VerificationMeta _uploadPaceFilesMeta = const VerificationMeta(
    'uploadPaceFiles',
  );
  @override
  late final GeneratedColumn<int> uploadPaceFiles = GeneratedColumn<int>(
    'upload_pace_files',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _uploadPaceWindowMinutesMeta =
      const VerificationMeta('uploadPaceWindowMinutes');
  @override
  late final GeneratedColumn<int> uploadPaceWindowMinutes =
      GeneratedColumn<int>(
        'upload_pace_window_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(10),
      );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tier,
    maxSeats,
    maxLocalDocumentBytes,
    maxPets,
    featuresJson,
    maxFileSizeBytes,
    uploadPaceFiles,
    uploadPaceWindowMinutes,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_catalog_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanCatalogCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    } else if (isInserting) {
      context.missing(_tierMeta);
    }
    if (data.containsKey('max_seats')) {
      context.handle(
        _maxSeatsMeta,
        maxSeats.isAcceptableOrUnknown(data['max_seats']!, _maxSeatsMeta),
      );
    } else if (isInserting) {
      context.missing(_maxSeatsMeta);
    }
    if (data.containsKey('max_local_document_bytes')) {
      context.handle(
        _maxLocalDocumentBytesMeta,
        maxLocalDocumentBytes.isAcceptableOrUnknown(
          data['max_local_document_bytes']!,
          _maxLocalDocumentBytesMeta,
        ),
      );
    }
    if (data.containsKey('max_pets')) {
      context.handle(
        _maxPetsMeta,
        maxPets.isAcceptableOrUnknown(data['max_pets']!, _maxPetsMeta),
      );
    }
    if (data.containsKey('features_json')) {
      context.handle(
        _featuresJsonMeta,
        featuresJson.isAcceptableOrUnknown(
          data['features_json']!,
          _featuresJsonMeta,
        ),
      );
    }
    if (data.containsKey('max_file_size_bytes')) {
      context.handle(
        _maxFileSizeBytesMeta,
        maxFileSizeBytes.isAcceptableOrUnknown(
          data['max_file_size_bytes']!,
          _maxFileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('upload_pace_files')) {
      context.handle(
        _uploadPaceFilesMeta,
        uploadPaceFiles.isAcceptableOrUnknown(
          data['upload_pace_files']!,
          _uploadPaceFilesMeta,
        ),
      );
    }
    if (data.containsKey('upload_pace_window_minutes')) {
      context.handle(
        _uploadPaceWindowMinutesMeta,
        uploadPaceWindowMinutes.isAcceptableOrUnknown(
          data['upload_pace_window_minutes']!,
          _uploadPaceWindowMinutesMeta,
        ),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tier};
  @override
  PlanCatalogCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanCatalogCacheData(
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tier'],
      )!,
      maxSeats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_seats'],
      )!,
      maxLocalDocumentBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_local_document_bytes'],
      )!,
      maxPets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_pets'],
      )!,
      featuresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}features_json'],
      )!,
      maxFileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_file_size_bytes'],
      )!,
      uploadPaceFiles: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upload_pace_files'],
      )!,
      uploadPaceWindowMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upload_pace_window_minutes'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $PlanCatalogCacheTable createAlias(String alias) {
    return $PlanCatalogCacheTable(attachedDatabase, alias);
  }
}

class PlanCatalogCacheData extends DataClass
    implements Insertable<PlanCatalogCacheData> {
  final String tier;
  final int maxSeats;
  final int maxLocalDocumentBytes;
  final int maxPets;
  final String featuresJson;
  final int maxFileSizeBytes;
  final int uploadPaceFiles;
  final int uploadPaceWindowMinutes;
  final DateTime cachedAt;
  const PlanCatalogCacheData({
    required this.tier,
    required this.maxSeats,
    required this.maxLocalDocumentBytes,
    required this.maxPets,
    required this.featuresJson,
    required this.maxFileSizeBytes,
    required this.uploadPaceFiles,
    required this.uploadPaceWindowMinutes,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tier'] = Variable<String>(tier);
    map['max_seats'] = Variable<int>(maxSeats);
    map['max_local_document_bytes'] = Variable<int>(maxLocalDocumentBytes);
    map['max_pets'] = Variable<int>(maxPets);
    map['features_json'] = Variable<String>(featuresJson);
    map['max_file_size_bytes'] = Variable<int>(maxFileSizeBytes);
    map['upload_pace_files'] = Variable<int>(uploadPaceFiles);
    map['upload_pace_window_minutes'] = Variable<int>(uploadPaceWindowMinutes);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  PlanCatalogCacheCompanion toCompanion(bool nullToAbsent) {
    return PlanCatalogCacheCompanion(
      tier: Value(tier),
      maxSeats: Value(maxSeats),
      maxLocalDocumentBytes: Value(maxLocalDocumentBytes),
      maxPets: Value(maxPets),
      featuresJson: Value(featuresJson),
      maxFileSizeBytes: Value(maxFileSizeBytes),
      uploadPaceFiles: Value(uploadPaceFiles),
      uploadPaceWindowMinutes: Value(uploadPaceWindowMinutes),
      cachedAt: Value(cachedAt),
    );
  }

  factory PlanCatalogCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanCatalogCacheData(
      tier: serializer.fromJson<String>(json['tier']),
      maxSeats: serializer.fromJson<int>(json['maxSeats']),
      maxLocalDocumentBytes: serializer.fromJson<int>(
        json['maxLocalDocumentBytes'],
      ),
      maxPets: serializer.fromJson<int>(json['maxPets']),
      featuresJson: serializer.fromJson<String>(json['featuresJson']),
      maxFileSizeBytes: serializer.fromJson<int>(json['maxFileSizeBytes']),
      uploadPaceFiles: serializer.fromJson<int>(json['uploadPaceFiles']),
      uploadPaceWindowMinutes: serializer.fromJson<int>(
        json['uploadPaceWindowMinutes'],
      ),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tier': serializer.toJson<String>(tier),
      'maxSeats': serializer.toJson<int>(maxSeats),
      'maxLocalDocumentBytes': serializer.toJson<int>(maxLocalDocumentBytes),
      'maxPets': serializer.toJson<int>(maxPets),
      'featuresJson': serializer.toJson<String>(featuresJson),
      'maxFileSizeBytes': serializer.toJson<int>(maxFileSizeBytes),
      'uploadPaceFiles': serializer.toJson<int>(uploadPaceFiles),
      'uploadPaceWindowMinutes': serializer.toJson<int>(
        uploadPaceWindowMinutes,
      ),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  PlanCatalogCacheData copyWith({
    String? tier,
    int? maxSeats,
    int? maxLocalDocumentBytes,
    int? maxPets,
    String? featuresJson,
    int? maxFileSizeBytes,
    int? uploadPaceFiles,
    int? uploadPaceWindowMinutes,
    DateTime? cachedAt,
  }) => PlanCatalogCacheData(
    tier: tier ?? this.tier,
    maxSeats: maxSeats ?? this.maxSeats,
    maxLocalDocumentBytes: maxLocalDocumentBytes ?? this.maxLocalDocumentBytes,
    maxPets: maxPets ?? this.maxPets,
    featuresJson: featuresJson ?? this.featuresJson,
    maxFileSizeBytes: maxFileSizeBytes ?? this.maxFileSizeBytes,
    uploadPaceFiles: uploadPaceFiles ?? this.uploadPaceFiles,
    uploadPaceWindowMinutes:
        uploadPaceWindowMinutes ?? this.uploadPaceWindowMinutes,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  PlanCatalogCacheData copyWithCompanion(PlanCatalogCacheCompanion data) {
    return PlanCatalogCacheData(
      tier: data.tier.present ? data.tier.value : this.tier,
      maxSeats: data.maxSeats.present ? data.maxSeats.value : this.maxSeats,
      maxLocalDocumentBytes: data.maxLocalDocumentBytes.present
          ? data.maxLocalDocumentBytes.value
          : this.maxLocalDocumentBytes,
      maxPets: data.maxPets.present ? data.maxPets.value : this.maxPets,
      featuresJson: data.featuresJson.present
          ? data.featuresJson.value
          : this.featuresJson,
      maxFileSizeBytes: data.maxFileSizeBytes.present
          ? data.maxFileSizeBytes.value
          : this.maxFileSizeBytes,
      uploadPaceFiles: data.uploadPaceFiles.present
          ? data.uploadPaceFiles.value
          : this.uploadPaceFiles,
      uploadPaceWindowMinutes: data.uploadPaceWindowMinutes.present
          ? data.uploadPaceWindowMinutes.value
          : this.uploadPaceWindowMinutes,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanCatalogCacheData(')
          ..write('tier: $tier, ')
          ..write('maxSeats: $maxSeats, ')
          ..write('maxLocalDocumentBytes: $maxLocalDocumentBytes, ')
          ..write('maxPets: $maxPets, ')
          ..write('featuresJson: $featuresJson, ')
          ..write('maxFileSizeBytes: $maxFileSizeBytes, ')
          ..write('uploadPaceFiles: $uploadPaceFiles, ')
          ..write('uploadPaceWindowMinutes: $uploadPaceWindowMinutes, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tier,
    maxSeats,
    maxLocalDocumentBytes,
    maxPets,
    featuresJson,
    maxFileSizeBytes,
    uploadPaceFiles,
    uploadPaceWindowMinutes,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanCatalogCacheData &&
          other.tier == this.tier &&
          other.maxSeats == this.maxSeats &&
          other.maxLocalDocumentBytes == this.maxLocalDocumentBytes &&
          other.maxPets == this.maxPets &&
          other.featuresJson == this.featuresJson &&
          other.maxFileSizeBytes == this.maxFileSizeBytes &&
          other.uploadPaceFiles == this.uploadPaceFiles &&
          other.uploadPaceWindowMinutes == this.uploadPaceWindowMinutes &&
          other.cachedAt == this.cachedAt);
}

class PlanCatalogCacheCompanion extends UpdateCompanion<PlanCatalogCacheData> {
  final Value<String> tier;
  final Value<int> maxSeats;
  final Value<int> maxLocalDocumentBytes;
  final Value<int> maxPets;
  final Value<String> featuresJson;
  final Value<int> maxFileSizeBytes;
  final Value<int> uploadPaceFiles;
  final Value<int> uploadPaceWindowMinutes;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const PlanCatalogCacheCompanion({
    this.tier = const Value.absent(),
    this.maxSeats = const Value.absent(),
    this.maxLocalDocumentBytes = const Value.absent(),
    this.maxPets = const Value.absent(),
    this.featuresJson = const Value.absent(),
    this.maxFileSizeBytes = const Value.absent(),
    this.uploadPaceFiles = const Value.absent(),
    this.uploadPaceWindowMinutes = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanCatalogCacheCompanion.insert({
    required String tier,
    required int maxSeats,
    this.maxLocalDocumentBytes = const Value.absent(),
    this.maxPets = const Value.absent(),
    this.featuresJson = const Value.absent(),
    this.maxFileSizeBytes = const Value.absent(),
    this.uploadPaceFiles = const Value.absent(),
    this.uploadPaceWindowMinutes = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : tier = Value(tier),
       maxSeats = Value(maxSeats),
       cachedAt = Value(cachedAt);
  static Insertable<PlanCatalogCacheData> custom({
    Expression<String>? tier,
    Expression<int>? maxSeats,
    Expression<int>? maxLocalDocumentBytes,
    Expression<int>? maxPets,
    Expression<String>? featuresJson,
    Expression<int>? maxFileSizeBytes,
    Expression<int>? uploadPaceFiles,
    Expression<int>? uploadPaceWindowMinutes,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tier != null) 'tier': tier,
      if (maxSeats != null) 'max_seats': maxSeats,
      if (maxLocalDocumentBytes != null)
        'max_local_document_bytes': maxLocalDocumentBytes,
      if (maxPets != null) 'max_pets': maxPets,
      if (featuresJson != null) 'features_json': featuresJson,
      if (maxFileSizeBytes != null) 'max_file_size_bytes': maxFileSizeBytes,
      if (uploadPaceFiles != null) 'upload_pace_files': uploadPaceFiles,
      if (uploadPaceWindowMinutes != null)
        'upload_pace_window_minutes': uploadPaceWindowMinutes,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanCatalogCacheCompanion copyWith({
    Value<String>? tier,
    Value<int>? maxSeats,
    Value<int>? maxLocalDocumentBytes,
    Value<int>? maxPets,
    Value<String>? featuresJson,
    Value<int>? maxFileSizeBytes,
    Value<int>? uploadPaceFiles,
    Value<int>? uploadPaceWindowMinutes,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return PlanCatalogCacheCompanion(
      tier: tier ?? this.tier,
      maxSeats: maxSeats ?? this.maxSeats,
      maxLocalDocumentBytes:
          maxLocalDocumentBytes ?? this.maxLocalDocumentBytes,
      maxPets: maxPets ?? this.maxPets,
      featuresJson: featuresJson ?? this.featuresJson,
      maxFileSizeBytes: maxFileSizeBytes ?? this.maxFileSizeBytes,
      uploadPaceFiles: uploadPaceFiles ?? this.uploadPaceFiles,
      uploadPaceWindowMinutes:
          uploadPaceWindowMinutes ?? this.uploadPaceWindowMinutes,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tier.present) {
      map['tier'] = Variable<String>(tier.value);
    }
    if (maxSeats.present) {
      map['max_seats'] = Variable<int>(maxSeats.value);
    }
    if (maxLocalDocumentBytes.present) {
      map['max_local_document_bytes'] = Variable<int>(
        maxLocalDocumentBytes.value,
      );
    }
    if (maxPets.present) {
      map['max_pets'] = Variable<int>(maxPets.value);
    }
    if (featuresJson.present) {
      map['features_json'] = Variable<String>(featuresJson.value);
    }
    if (maxFileSizeBytes.present) {
      map['max_file_size_bytes'] = Variable<int>(maxFileSizeBytes.value);
    }
    if (uploadPaceFiles.present) {
      map['upload_pace_files'] = Variable<int>(uploadPaceFiles.value);
    }
    if (uploadPaceWindowMinutes.present) {
      map['upload_pace_window_minutes'] = Variable<int>(
        uploadPaceWindowMinutes.value,
      );
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanCatalogCacheCompanion(')
          ..write('tier: $tier, ')
          ..write('maxSeats: $maxSeats, ')
          ..write('maxLocalDocumentBytes: $maxLocalDocumentBytes, ')
          ..write('maxPets: $maxPets, ')
          ..write('featuresJson: $featuresJson, ')
          ..write('maxFileSizeBytes: $maxFileSizeBytes, ')
          ..write('uploadPaceFiles: $uploadPaceFiles, ')
          ..write('uploadPaceWindowMinutes: $uploadPaceWindowMinutes, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedingScheduleRowsTable extends FeedingScheduleRows
    with TableInfo<$FeedingScheduleRowsTable, FeedingScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedingScheduleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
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
  static const VerificationMeta _portionValueMeta = const VerificationMeta(
    'portionValue',
  );
  @override
  late final GeneratedColumn<double> portionValue = GeneratedColumn<double>(
    'portion_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portionUnitMeta = const VerificationMeta(
    'portionUnit',
  );
  @override
  late final GeneratedColumn<String> portionUnit = GeneratedColumn<String>(
    'portion_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    label,
    portionValue,
    portionUnit,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feeding_schedule_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedingScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('portion_value')) {
      context.handle(
        _portionValueMeta,
        portionValue.isAcceptableOrUnknown(
          data['portion_value']!,
          _portionValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_portionValueMeta);
    }
    if (data.containsKey('portion_unit')) {
      context.handle(
        _portionUnitMeta,
        portionUnit.isAcceptableOrUnknown(
          data['portion_unit']!,
          _portionUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_portionUnitMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedingScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedingScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      portionValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}portion_value'],
      )!,
      portionUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portion_unit'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $FeedingScheduleRowsTable createAlias(String alias) {
    return $FeedingScheduleRowsTable(attachedDatabase, alias);
  }
}

class FeedingScheduleRow extends DataClass
    implements Insertable<FeedingScheduleRow> {
  final String id;
  final String petId;
  final String label;
  final double portionValue;
  final String portionUnit;
  final DateTime writtenAt;
  const FeedingScheduleRow({
    required this.id,
    required this.petId,
    required this.label,
    required this.portionValue,
    required this.portionUnit,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['label'] = Variable<String>(label);
    map['portion_value'] = Variable<double>(portionValue);
    map['portion_unit'] = Variable<String>(portionUnit);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  FeedingScheduleRowsCompanion toCompanion(bool nullToAbsent) {
    return FeedingScheduleRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      label: Value(label),
      portionValue: Value(portionValue),
      portionUnit: Value(portionUnit),
      writtenAt: Value(writtenAt),
    );
  }

  factory FeedingScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedingScheduleRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      label: serializer.fromJson<String>(json['label']),
      portionValue: serializer.fromJson<double>(json['portionValue']),
      portionUnit: serializer.fromJson<String>(json['portionUnit']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'label': serializer.toJson<String>(label),
      'portionValue': serializer.toJson<double>(portionValue),
      'portionUnit': serializer.toJson<String>(portionUnit),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  FeedingScheduleRow copyWith({
    String? id,
    String? petId,
    String? label,
    double? portionValue,
    String? portionUnit,
    DateTime? writtenAt,
  }) => FeedingScheduleRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    label: label ?? this.label,
    portionValue: portionValue ?? this.portionValue,
    portionUnit: portionUnit ?? this.portionUnit,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  FeedingScheduleRow copyWithCompanion(FeedingScheduleRowsCompanion data) {
    return FeedingScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      label: data.label.present ? data.label.value : this.label,
      portionValue: data.portionValue.present
          ? data.portionValue.value
          : this.portionValue,
      portionUnit: data.portionUnit.present
          ? data.portionUnit.value
          : this.portionUnit,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedingScheduleRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('label: $label, ')
          ..write('portionValue: $portionValue, ')
          ..write('portionUnit: $portionUnit, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, label, portionValue, portionUnit, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedingScheduleRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.label == this.label &&
          other.portionValue == this.portionValue &&
          other.portionUnit == this.portionUnit &&
          other.writtenAt == this.writtenAt);
}

class FeedingScheduleRowsCompanion extends UpdateCompanion<FeedingScheduleRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> label;
  final Value<double> portionValue;
  final Value<String> portionUnit;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const FeedingScheduleRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.label = const Value.absent(),
    this.portionValue = const Value.absent(),
    this.portionUnit = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeedingScheduleRowsCompanion.insert({
    required String id,
    required String petId,
    required String label,
    required double portionValue,
    required String portionUnit,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       label = Value(label),
       portionValue = Value(portionValue),
       portionUnit = Value(portionUnit),
       writtenAt = Value(writtenAt);
  static Insertable<FeedingScheduleRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? label,
    Expression<double>? portionValue,
    Expression<String>? portionUnit,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (label != null) 'label': label,
      if (portionValue != null) 'portion_value': portionValue,
      if (portionUnit != null) 'portion_unit': portionUnit,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeedingScheduleRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? label,
    Value<double>? portionValue,
    Value<String>? portionUnit,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return FeedingScheduleRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      label: label ?? this.label,
      portionValue: portionValue ?? this.portionValue,
      portionUnit: portionUnit ?? this.portionUnit,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (portionValue.present) {
      map['portion_value'] = Variable<double>(portionValue.value);
    }
    if (portionUnit.present) {
      map['portion_unit'] = Variable<String>(portionUnit.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedingScheduleRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('label: $label, ')
          ..write('portionValue: $portionValue, ')
          ..write('portionUnit: $portionUnit, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedingLogRowsTable extends FeedingLogRows
    with TableInfo<$FeedingLogRowsTable, FeedingLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedingLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedByMeta = const VerificationMeta(
    'completedBy',
  );
  @override
  late final GeneratedColumn<String> completedBy = GeneratedColumn<String>(
    'completed_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scheduleId,
    petId,
    outcome,
    completedBy,
    note,
    at,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feeding_log_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedingLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('completed_by')) {
      context.handle(
        _completedByMeta,
        completedBy.isAcceptableOrUnknown(
          data['completed_by']!,
          _completedByMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedByMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedingLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedingLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      completedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_by'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $FeedingLogRowsTable createAlias(String alias) {
    return $FeedingLogRowsTable(attachedDatabase, alias);
  }
}

class FeedingLogRow extends DataClass implements Insertable<FeedingLogRow> {
  final String id;
  final String scheduleId;
  final String petId;
  final String outcome;
  final String completedBy;
  final String? note;
  final DateTime at;
  final DateTime writtenAt;
  const FeedingLogRow({
    required this.id,
    required this.scheduleId,
    required this.petId,
    required this.outcome,
    required this.completedBy,
    this.note,
    required this.at,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['schedule_id'] = Variable<String>(scheduleId);
    map['pet_id'] = Variable<String>(petId);
    map['outcome'] = Variable<String>(outcome);
    map['completed_by'] = Variable<String>(completedBy);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['at'] = Variable<DateTime>(at);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  FeedingLogRowsCompanion toCompanion(bool nullToAbsent) {
    return FeedingLogRowsCompanion(
      id: Value(id),
      scheduleId: Value(scheduleId),
      petId: Value(petId),
      outcome: Value(outcome),
      completedBy: Value(completedBy),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      at: Value(at),
      writtenAt: Value(writtenAt),
    );
  }

  factory FeedingLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedingLogRow(
      id: serializer.fromJson<String>(json['id']),
      scheduleId: serializer.fromJson<String>(json['scheduleId']),
      petId: serializer.fromJson<String>(json['petId']),
      outcome: serializer.fromJson<String>(json['outcome']),
      completedBy: serializer.fromJson<String>(json['completedBy']),
      note: serializer.fromJson<String?>(json['note']),
      at: serializer.fromJson<DateTime>(json['at']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scheduleId': serializer.toJson<String>(scheduleId),
      'petId': serializer.toJson<String>(petId),
      'outcome': serializer.toJson<String>(outcome),
      'completedBy': serializer.toJson<String>(completedBy),
      'note': serializer.toJson<String?>(note),
      'at': serializer.toJson<DateTime>(at),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  FeedingLogRow copyWith({
    String? id,
    String? scheduleId,
    String? petId,
    String? outcome,
    String? completedBy,
    Value<String?> note = const Value.absent(),
    DateTime? at,
    DateTime? writtenAt,
  }) => FeedingLogRow(
    id: id ?? this.id,
    scheduleId: scheduleId ?? this.scheduleId,
    petId: petId ?? this.petId,
    outcome: outcome ?? this.outcome,
    completedBy: completedBy ?? this.completedBy,
    note: note.present ? note.value : this.note,
    at: at ?? this.at,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  FeedingLogRow copyWithCompanion(FeedingLogRowsCompanion data) {
    return FeedingLogRow(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      petId: data.petId.present ? data.petId.value : this.petId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      completedBy: data.completedBy.present
          ? data.completedBy.value
          : this.completedBy,
      note: data.note.present ? data.note.value : this.note,
      at: data.at.present ? data.at.value : this.at,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedingLogRow(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('petId: $petId, ')
          ..write('outcome: $outcome, ')
          ..write('completedBy: $completedBy, ')
          ..write('note: $note, ')
          ..write('at: $at, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scheduleId,
    petId,
    outcome,
    completedBy,
    note,
    at,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedingLogRow &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.petId == this.petId &&
          other.outcome == this.outcome &&
          other.completedBy == this.completedBy &&
          other.note == this.note &&
          other.at == this.at &&
          other.writtenAt == this.writtenAt);
}

class FeedingLogRowsCompanion extends UpdateCompanion<FeedingLogRow> {
  final Value<String> id;
  final Value<String> scheduleId;
  final Value<String> petId;
  final Value<String> outcome;
  final Value<String> completedBy;
  final Value<String?> note;
  final Value<DateTime> at;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const FeedingLogRowsCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.petId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.completedBy = const Value.absent(),
    this.note = const Value.absent(),
    this.at = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeedingLogRowsCompanion.insert({
    required String id,
    required String scheduleId,
    required String petId,
    required String outcome,
    required String completedBy,
    this.note = const Value.absent(),
    required DateTime at,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scheduleId = Value(scheduleId),
       petId = Value(petId),
       outcome = Value(outcome),
       completedBy = Value(completedBy),
       at = Value(at),
       writtenAt = Value(writtenAt);
  static Insertable<FeedingLogRow> custom({
    Expression<String>? id,
    Expression<String>? scheduleId,
    Expression<String>? petId,
    Expression<String>? outcome,
    Expression<String>? completedBy,
    Expression<String>? note,
    Expression<DateTime>? at,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (petId != null) 'pet_id': petId,
      if (outcome != null) 'outcome': outcome,
      if (completedBy != null) 'completed_by': completedBy,
      if (note != null) 'note': note,
      if (at != null) 'at': at,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeedingLogRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? scheduleId,
    Value<String>? petId,
    Value<String>? outcome,
    Value<String>? completedBy,
    Value<String?>? note,
    Value<DateTime>? at,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return FeedingLogRowsCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      petId: petId ?? this.petId,
      outcome: outcome ?? this.outcome,
      completedBy: completedBy ?? this.completedBy,
      note: note ?? this.note,
      at: at ?? this.at,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (completedBy.present) {
      map['completed_by'] = Variable<String>(completedBy.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedingLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('petId: $petId, ')
          ..write('outcome: $outcome, ')
          ..write('completedBy: $completedBy, ')
          ..write('note: $note, ')
          ..write('at: $at, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarEventRowsTable extends CalendarEventRows
    with TableInfo<$CalendarEventRowsTable, CalendarEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarEventRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedMedicationIdMeta =
      const VerificationMeta('linkedMedicationId');
  @override
  late final GeneratedColumn<String> linkedMedicationId =
      GeneratedColumn<String>(
        'linked_medication_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _linkedTreatmentPlanIdMeta =
      const VerificationMeta('linkedTreatmentPlanId');
  @override
  late final GeneratedColumn<String> linkedTreatmentPlanId =
      GeneratedColumn<String>(
        'linked_treatment_plan_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _externalGoogleIdMeta = const VerificationMeta(
    'externalGoogleId',
  );
  @override
  late final GeneratedColumn<String> externalGoogleId = GeneratedColumn<String>(
    'external_google_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _externalAppleIdMeta = const VerificationMeta(
    'externalAppleId',
  );
  @override
  late final GeneratedColumn<String> externalAppleId = GeneratedColumn<String>(
    'external_apple_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    petId,
    kind,
    title,
    startsAt,
    status,
    linkedMedicationId,
    linkedTreatmentPlanId,
    externalGoogleId,
    externalAppleId,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_event_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('linked_medication_id')) {
      context.handle(
        _linkedMedicationIdMeta,
        linkedMedicationId.isAcceptableOrUnknown(
          data['linked_medication_id']!,
          _linkedMedicationIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_treatment_plan_id')) {
      context.handle(
        _linkedTreatmentPlanIdMeta,
        linkedTreatmentPlanId.isAcceptableOrUnknown(
          data['linked_treatment_plan_id']!,
          _linkedTreatmentPlanIdMeta,
        ),
      );
    }
    if (data.containsKey('external_google_id')) {
      context.handle(
        _externalGoogleIdMeta,
        externalGoogleId.isAcceptableOrUnknown(
          data['external_google_id']!,
          _externalGoogleIdMeta,
        ),
      );
    }
    if (data.containsKey('external_apple_id')) {
      context.handle(
        _externalAppleIdMeta,
        externalAppleId.isAcceptableOrUnknown(
          data['external_apple_id']!,
          _externalAppleIdMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalendarEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      linkedMedicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_medication_id'],
      ),
      linkedTreatmentPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_treatment_plan_id'],
      ),
      externalGoogleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_google_id'],
      ),
      externalAppleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_apple_id'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $CalendarEventRowsTable createAlias(String alias) {
    return $CalendarEventRowsTable(attachedDatabase, alias);
  }
}

class CalendarEventRow extends DataClass
    implements Insertable<CalendarEventRow> {
  final String id;
  final String householdId;
  final String? petId;
  final String kind;
  final String title;
  final DateTime startsAt;
  final String status;
  final String? linkedMedicationId;
  final String? linkedTreatmentPlanId;
  final String? externalGoogleId;
  final String? externalAppleId;
  final DateTime writtenAt;
  const CalendarEventRow({
    required this.id,
    required this.householdId,
    this.petId,
    required this.kind,
    required this.title,
    required this.startsAt,
    required this.status,
    this.linkedMedicationId,
    this.linkedTreatmentPlanId,
    this.externalGoogleId,
    this.externalAppleId,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    if (!nullToAbsent || petId != null) {
      map['pet_id'] = Variable<String>(petId);
    }
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || linkedMedicationId != null) {
      map['linked_medication_id'] = Variable<String>(linkedMedicationId);
    }
    if (!nullToAbsent || linkedTreatmentPlanId != null) {
      map['linked_treatment_plan_id'] = Variable<String>(linkedTreatmentPlanId);
    }
    if (!nullToAbsent || externalGoogleId != null) {
      map['external_google_id'] = Variable<String>(externalGoogleId);
    }
    if (!nullToAbsent || externalAppleId != null) {
      map['external_apple_id'] = Variable<String>(externalAppleId);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  CalendarEventRowsCompanion toCompanion(bool nullToAbsent) {
    return CalendarEventRowsCompanion(
      id: Value(id),
      householdId: Value(householdId),
      petId: petId == null && nullToAbsent
          ? const Value.absent()
          : Value(petId),
      kind: Value(kind),
      title: Value(title),
      startsAt: Value(startsAt),
      status: Value(status),
      linkedMedicationId: linkedMedicationId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedMedicationId),
      linkedTreatmentPlanId: linkedTreatmentPlanId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedTreatmentPlanId),
      externalGoogleId: externalGoogleId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalGoogleId),
      externalAppleId: externalAppleId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalAppleId),
      writtenAt: Value(writtenAt),
    );
  }

  factory CalendarEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarEventRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      petId: serializer.fromJson<String?>(json['petId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      status: serializer.fromJson<String>(json['status']),
      linkedMedicationId: serializer.fromJson<String?>(
        json['linkedMedicationId'],
      ),
      linkedTreatmentPlanId: serializer.fromJson<String?>(
        json['linkedTreatmentPlanId'],
      ),
      externalGoogleId: serializer.fromJson<String?>(json['externalGoogleId']),
      externalAppleId: serializer.fromJson<String?>(json['externalAppleId']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'petId': serializer.toJson<String?>(petId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'status': serializer.toJson<String>(status),
      'linkedMedicationId': serializer.toJson<String?>(linkedMedicationId),
      'linkedTreatmentPlanId': serializer.toJson<String?>(
        linkedTreatmentPlanId,
      ),
      'externalGoogleId': serializer.toJson<String?>(externalGoogleId),
      'externalAppleId': serializer.toJson<String?>(externalAppleId),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  CalendarEventRow copyWith({
    String? id,
    String? householdId,
    Value<String?> petId = const Value.absent(),
    String? kind,
    String? title,
    DateTime? startsAt,
    String? status,
    Value<String?> linkedMedicationId = const Value.absent(),
    Value<String?> linkedTreatmentPlanId = const Value.absent(),
    Value<String?> externalGoogleId = const Value.absent(),
    Value<String?> externalAppleId = const Value.absent(),
    DateTime? writtenAt,
  }) => CalendarEventRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    petId: petId.present ? petId.value : this.petId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    startsAt: startsAt ?? this.startsAt,
    status: status ?? this.status,
    linkedMedicationId: linkedMedicationId.present
        ? linkedMedicationId.value
        : this.linkedMedicationId,
    linkedTreatmentPlanId: linkedTreatmentPlanId.present
        ? linkedTreatmentPlanId.value
        : this.linkedTreatmentPlanId,
    externalGoogleId: externalGoogleId.present
        ? externalGoogleId.value
        : this.externalGoogleId,
    externalAppleId: externalAppleId.present
        ? externalAppleId.value
        : this.externalAppleId,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  CalendarEventRow copyWithCompanion(CalendarEventRowsCompanion data) {
    return CalendarEventRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      petId: data.petId.present ? data.petId.value : this.petId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      status: data.status.present ? data.status.value : this.status,
      linkedMedicationId: data.linkedMedicationId.present
          ? data.linkedMedicationId.value
          : this.linkedMedicationId,
      linkedTreatmentPlanId: data.linkedTreatmentPlanId.present
          ? data.linkedTreatmentPlanId.value
          : this.linkedTreatmentPlanId,
      externalGoogleId: data.externalGoogleId.present
          ? data.externalGoogleId.value
          : this.externalGoogleId,
      externalAppleId: data.externalAppleId.present
          ? data.externalAppleId.value
          : this.externalAppleId,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('startsAt: $startsAt, ')
          ..write('status: $status, ')
          ..write('linkedMedicationId: $linkedMedicationId, ')
          ..write('linkedTreatmentPlanId: $linkedTreatmentPlanId, ')
          ..write('externalGoogleId: $externalGoogleId, ')
          ..write('externalAppleId: $externalAppleId, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    petId,
    kind,
    title,
    startsAt,
    status,
    linkedMedicationId,
    linkedTreatmentPlanId,
    externalGoogleId,
    externalAppleId,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarEventRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.petId == this.petId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.startsAt == this.startsAt &&
          other.status == this.status &&
          other.linkedMedicationId == this.linkedMedicationId &&
          other.linkedTreatmentPlanId == this.linkedTreatmentPlanId &&
          other.externalGoogleId == this.externalGoogleId &&
          other.externalAppleId == this.externalAppleId &&
          other.writtenAt == this.writtenAt);
}

class CalendarEventRowsCompanion extends UpdateCompanion<CalendarEventRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String?> petId;
  final Value<String> kind;
  final Value<String> title;
  final Value<DateTime> startsAt;
  final Value<String> status;
  final Value<String?> linkedMedicationId;
  final Value<String?> linkedTreatmentPlanId;
  final Value<String?> externalGoogleId;
  final Value<String?> externalAppleId;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const CalendarEventRowsCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.petId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.status = const Value.absent(),
    this.linkedMedicationId = const Value.absent(),
    this.linkedTreatmentPlanId = const Value.absent(),
    this.externalGoogleId = const Value.absent(),
    this.externalAppleId = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarEventRowsCompanion.insert({
    required String id,
    required String householdId,
    this.petId = const Value.absent(),
    required String kind,
    required String title,
    required DateTime startsAt,
    required String status,
    this.linkedMedicationId = const Value.absent(),
    this.linkedTreatmentPlanId = const Value.absent(),
    this.externalGoogleId = const Value.absent(),
    this.externalAppleId = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       kind = Value(kind),
       title = Value(title),
       startsAt = Value(startsAt),
       status = Value(status),
       writtenAt = Value(writtenAt);
  static Insertable<CalendarEventRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? petId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<DateTime>? startsAt,
    Expression<String>? status,
    Expression<String>? linkedMedicationId,
    Expression<String>? linkedTreatmentPlanId,
    Expression<String>? externalGoogleId,
    Expression<String>? externalAppleId,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (petId != null) 'pet_id': petId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (startsAt != null) 'starts_at': startsAt,
      if (status != null) 'status': status,
      if (linkedMedicationId != null)
        'linked_medication_id': linkedMedicationId,
      if (linkedTreatmentPlanId != null)
        'linked_treatment_plan_id': linkedTreatmentPlanId,
      if (externalGoogleId != null) 'external_google_id': externalGoogleId,
      if (externalAppleId != null) 'external_apple_id': externalAppleId,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarEventRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String?>? petId,
    Value<String>? kind,
    Value<String>? title,
    Value<DateTime>? startsAt,
    Value<String>? status,
    Value<String?>? linkedMedicationId,
    Value<String?>? linkedTreatmentPlanId,
    Value<String?>? externalGoogleId,
    Value<String?>? externalAppleId,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return CalendarEventRowsCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      petId: petId ?? this.petId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      startsAt: startsAt ?? this.startsAt,
      status: status ?? this.status,
      linkedMedicationId: linkedMedicationId ?? this.linkedMedicationId,
      linkedTreatmentPlanId:
          linkedTreatmentPlanId ?? this.linkedTreatmentPlanId,
      externalGoogleId: externalGoogleId ?? this.externalGoogleId,
      externalAppleId: externalAppleId ?? this.externalAppleId,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (linkedMedicationId.present) {
      map['linked_medication_id'] = Variable<String>(linkedMedicationId.value);
    }
    if (linkedTreatmentPlanId.present) {
      map['linked_treatment_plan_id'] = Variable<String>(
        linkedTreatmentPlanId.value,
      );
    }
    if (externalGoogleId.present) {
      map['external_google_id'] = Variable<String>(externalGoogleId.value);
    }
    if (externalAppleId.present) {
      map['external_apple_id'] = Variable<String>(externalAppleId.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventRowsCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('startsAt: $startsAt, ')
          ..write('status: $status, ')
          ..write('linkedMedicationId: $linkedMedicationId, ')
          ..write('linkedTreatmentPlanId: $linkedTreatmentPlanId, ')
          ..write('externalGoogleId: $externalGoogleId, ')
          ..write('externalAppleId: $externalAppleId, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationsTable extends Medications
    with TableInfo<$MedicationsTable, Medication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _doseTextMeta = const VerificationMeta(
    'doseText',
  );
  @override
  late final GeneratedColumn<String> doseText = GeneratedColumn<String>(
    'dose_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    name,
    doseText,
    status,
    startedAt,
    endedAt,
    note,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dose_text')) {
      context.handle(
        _doseTextMeta,
        doseText.isAcceptableOrUnknown(data['dose_text']!, _doseTextMeta),
      );
    } else if (isInserting) {
      context.missing(_doseTextMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medication(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      doseText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_text'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $MedicationsTable createAlias(String alias) {
    return $MedicationsTable(attachedDatabase, alias);
  }
}

class Medication extends DataClass implements Insertable<Medication> {
  final String id;
  final String petId;
  final String name;
  final String doseText;
  final String status;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? note;
  final DateTime writtenAt;
  const Medication({
    required this.id,
    required this.petId,
    required this.name,
    required this.doseText,
    required this.status,
    this.startedAt,
    this.endedAt,
    this.note,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['name'] = Variable<String>(name);
    map['dose_text'] = Variable<String>(doseText);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  MedicationsCompanion toCompanion(bool nullToAbsent) {
    return MedicationsCompanion(
      id: Value(id),
      petId: Value(petId),
      name: Value(name),
      doseText: Value(doseText),
      status: Value(status),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      writtenAt: Value(writtenAt),
    );
  }

  factory Medication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medication(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      name: serializer.fromJson<String>(json['name']),
      doseText: serializer.fromJson<String>(json['doseText']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      note: serializer.fromJson<String?>(json['note']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'name': serializer.toJson<String>(name),
      'doseText': serializer.toJson<String>(doseText),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'note': serializer.toJson<String?>(note),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  Medication copyWith({
    String? id,
    String? petId,
    String? name,
    String? doseText,
    String? status,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> endedAt = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? writtenAt,
  }) => Medication(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    name: name ?? this.name,
    doseText: doseText ?? this.doseText,
    status: status ?? this.status,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    note: note.present ? note.value : this.note,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  Medication copyWithCompanion(MedicationsCompanion data) {
    return Medication(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      name: data.name.present ? data.name.value : this.name,
      doseText: data.doseText.present ? data.doseText.value : this.doseText,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      note: data.note.present ? data.note.value : this.note,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medication(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('doseText: $doseText, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('note: $note, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    name,
    doseText,
    status,
    startedAt,
    endedAt,
    note,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medication &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.name == this.name &&
          other.doseText == this.doseText &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.note == this.note &&
          other.writtenAt == this.writtenAt);
}

class MedicationsCompanion extends UpdateCompanion<Medication> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> name;
  final Value<String> doseText;
  final Value<String> status;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String?> note;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const MedicationsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.name = const Value.absent(),
    this.doseText = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationsCompanion.insert({
    required String id,
    required String petId,
    required String name,
    required String doseText,
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       name = Value(name),
       doseText = Value(doseText),
       writtenAt = Value(writtenAt);
  static Insertable<Medication> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? name,
    Expression<String>? doseText,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? note,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (name != null) 'name': name,
      if (doseText != null) 'dose_text': doseText,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (note != null) 'note': note,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? name,
    Value<String>? doseText,
    Value<String>? status,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String?>? note,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return MedicationsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      name: name ?? this.name,
      doseText: doseText ?? this.doseText,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      note: note ?? this.note,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (doseText.present) {
      map['dose_text'] = Variable<String>(doseText.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('doseText: $doseText, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('note: $note, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaccinesTable extends Vaccines with TableInfo<$VaccinesTable, Vaccine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaccinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
  );
  static const VerificationMeta _appliedAtMeta = const VerificationMeta(
    'appliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> appliedAt = GeneratedColumn<DateTime>(
    'applied_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    name,
    dueAt,
    status,
    appliedAt,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vaccines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vaccine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('applied_at')) {
      context.handle(
        _appliedAtMeta,
        appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vaccine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vaccine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      appliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}applied_at'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $VaccinesTable createAlias(String alias) {
    return $VaccinesTable(attachedDatabase, alias);
  }
}

class Vaccine extends DataClass implements Insertable<Vaccine> {
  final String id;
  final String petId;
  final String name;
  final DateTime dueAt;
  final String status;
  final DateTime? appliedAt;
  final DateTime writtenAt;
  const Vaccine({
    required this.id,
    required this.petId,
    required this.name,
    required this.dueAt,
    required this.status,
    this.appliedAt,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['name'] = Variable<String>(name);
    map['due_at'] = Variable<DateTime>(dueAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || appliedAt != null) {
      map['applied_at'] = Variable<DateTime>(appliedAt);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  VaccinesCompanion toCompanion(bool nullToAbsent) {
    return VaccinesCompanion(
      id: Value(id),
      petId: Value(petId),
      name: Value(name),
      dueAt: Value(dueAt),
      status: Value(status),
      appliedAt: appliedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(appliedAt),
      writtenAt: Value(writtenAt),
    );
  }

  factory Vaccine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vaccine(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      name: serializer.fromJson<String>(json['name']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      status: serializer.fromJson<String>(json['status']),
      appliedAt: serializer.fromJson<DateTime?>(json['appliedAt']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'name': serializer.toJson<String>(name),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'status': serializer.toJson<String>(status),
      'appliedAt': serializer.toJson<DateTime?>(appliedAt),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  Vaccine copyWith({
    String? id,
    String? petId,
    String? name,
    DateTime? dueAt,
    String? status,
    Value<DateTime?> appliedAt = const Value.absent(),
    DateTime? writtenAt,
  }) => Vaccine(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    name: name ?? this.name,
    dueAt: dueAt ?? this.dueAt,
    status: status ?? this.status,
    appliedAt: appliedAt.present ? appliedAt.value : this.appliedAt,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  Vaccine copyWithCompanion(VaccinesCompanion data) {
    return Vaccine(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      name: data.name.present ? data.name.value : this.name,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      status: data.status.present ? data.status.value : this.status,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vaccine(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('dueAt: $dueAt, ')
          ..write('status: $status, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, name, dueAt, status, appliedAt, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vaccine &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.name == this.name &&
          other.dueAt == this.dueAt &&
          other.status == this.status &&
          other.appliedAt == this.appliedAt &&
          other.writtenAt == this.writtenAt);
}

class VaccinesCompanion extends UpdateCompanion<Vaccine> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> name;
  final Value<DateTime> dueAt;
  final Value<String> status;
  final Value<DateTime?> appliedAt;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const VaccinesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.name = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.status = const Value.absent(),
    this.appliedAt = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaccinesCompanion.insert({
    required String id,
    required String petId,
    required String name,
    required DateTime dueAt,
    this.status = const Value.absent(),
    this.appliedAt = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       name = Value(name),
       dueAt = Value(dueAt),
       writtenAt = Value(writtenAt);
  static Insertable<Vaccine> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? name,
    Expression<DateTime>? dueAt,
    Expression<String>? status,
    Expression<DateTime>? appliedAt,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (name != null) 'name': name,
      if (dueAt != null) 'due_at': dueAt,
      if (status != null) 'status': status,
      if (appliedAt != null) 'applied_at': appliedAt,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaccinesCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? name,
    Value<DateTime>? dueAt,
    Value<String>? status,
    Value<DateTime?>? appliedAt,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return VaccinesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      name: name ?? this.name,
      dueAt: dueAt ?? this.dueAt,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<DateTime>(appliedAt.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaccinesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('dueAt: $dueAt, ')
          ..write('status: $status, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDocumentRowsTable extends LocalDocumentRows
    with TableInfo<$LocalDocumentRowsTable, LocalDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDocumentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    mimeType,
    path,
    sizeBytes,
    kind,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_document_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDocumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $LocalDocumentRowsTable createAlias(String alias) {
    return $LocalDocumentRowsTable(attachedDatabase, alias);
  }
}

class LocalDocumentRow extends DataClass
    implements Insertable<LocalDocumentRow> {
  final String id;
  final String petId;
  final String mimeType;
  final String path;
  final int sizeBytes;
  final String kind;
  final DateTime writtenAt;
  const LocalDocumentRow({
    required this.id,
    required this.petId,
    required this.mimeType,
    required this.path,
    required this.sizeBytes,
    required this.kind,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['mime_type'] = Variable<String>(mimeType);
    map['path'] = Variable<String>(path);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['kind'] = Variable<String>(kind);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  LocalDocumentRowsCompanion toCompanion(bool nullToAbsent) {
    return LocalDocumentRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      mimeType: Value(mimeType),
      path: Value(path),
      sizeBytes: Value(sizeBytes),
      kind: Value(kind),
      writtenAt: Value(writtenAt),
    );
  }

  factory LocalDocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDocumentRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      path: serializer.fromJson<String>(json['path']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      kind: serializer.fromJson<String>(json['kind']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'mimeType': serializer.toJson<String>(mimeType),
      'path': serializer.toJson<String>(path),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'kind': serializer.toJson<String>(kind),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  LocalDocumentRow copyWith({
    String? id,
    String? petId,
    String? mimeType,
    String? path,
    int? sizeBytes,
    String? kind,
    DateTime? writtenAt,
  }) => LocalDocumentRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    mimeType: mimeType ?? this.mimeType,
    path: path ?? this.path,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    kind: kind ?? this.kind,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  LocalDocumentRow copyWithCompanion(LocalDocumentRowsCompanion data) {
    return LocalDocumentRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      path: data.path.present ? data.path.value : this.path,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      kind: data.kind.present ? data.kind.value : this.kind,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDocumentRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('mimeType: $mimeType, ')
          ..write('path: $path, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('kind: $kind, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, mimeType, path, sizeBytes, kind, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDocumentRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.mimeType == this.mimeType &&
          other.path == this.path &&
          other.sizeBytes == this.sizeBytes &&
          other.kind == this.kind &&
          other.writtenAt == this.writtenAt);
}

class LocalDocumentRowsCompanion extends UpdateCompanion<LocalDocumentRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> mimeType;
  final Value<String> path;
  final Value<int> sizeBytes;
  final Value<String> kind;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const LocalDocumentRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.path = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.kind = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDocumentRowsCompanion.insert({
    required String id,
    required String petId,
    required String mimeType,
    required String path,
    required int sizeBytes,
    required String kind,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       mimeType = Value(mimeType),
       path = Value(path),
       sizeBytes = Value(sizeBytes),
       kind = Value(kind),
       writtenAt = Value(writtenAt);
  static Insertable<LocalDocumentRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? mimeType,
    Expression<String>? path,
    Expression<int>? sizeBytes,
    Expression<String>? kind,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (mimeType != null) 'mime_type': mimeType,
      if (path != null) 'path': path,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (kind != null) 'kind': kind,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDocumentRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? mimeType,
    Value<String>? path,
    Value<int>? sizeBytes,
    Value<String>? kind,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return LocalDocumentRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      mimeType: mimeType ?? this.mimeType,
      path: path ?? this.path,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      kind: kind ?? this.kind,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDocumentRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('mimeType: $mimeType, ')
          ..write('path: $path, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('kind: $kind, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentMetaDeleteRowsTable extends DocumentMetaDeleteRows
    with TableInfo<$DocumentMetaDeleteRowsTable, DocumentMetaDeleteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentMetaDeleteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, writtenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_meta_delete_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentMetaDeleteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentMetaDeleteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentMetaDeleteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $DocumentMetaDeleteRowsTable createAlias(String alias) {
    return $DocumentMetaDeleteRowsTable(attachedDatabase, alias);
  }
}

class DocumentMetaDeleteRow extends DataClass
    implements Insertable<DocumentMetaDeleteRow> {
  final String id;
  final DateTime writtenAt;
  const DocumentMetaDeleteRow({required this.id, required this.writtenAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  DocumentMetaDeleteRowsCompanion toCompanion(bool nullToAbsent) {
    return DocumentMetaDeleteRowsCompanion(
      id: Value(id),
      writtenAt: Value(writtenAt),
    );
  }

  factory DocumentMetaDeleteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentMetaDeleteRow(
      id: serializer.fromJson<String>(json['id']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  DocumentMetaDeleteRow copyWith({String? id, DateTime? writtenAt}) =>
      DocumentMetaDeleteRow(
        id: id ?? this.id,
        writtenAt: writtenAt ?? this.writtenAt,
      );
  DocumentMetaDeleteRow copyWithCompanion(
    DocumentMetaDeleteRowsCompanion data,
  ) {
    return DocumentMetaDeleteRow(
      id: data.id.present ? data.id.value : this.id,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentMetaDeleteRow(')
          ..write('id: $id, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentMetaDeleteRow &&
          other.id == this.id &&
          other.writtenAt == this.writtenAt);
}

class DocumentMetaDeleteRowsCompanion
    extends UpdateCompanion<DocumentMetaDeleteRow> {
  final Value<String> id;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const DocumentMetaDeleteRowsCompanion({
    this.id = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentMetaDeleteRowsCompanion.insert({
    required String id,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       writtenAt = Value(writtenAt);
  static Insertable<DocumentMetaDeleteRow> custom({
    Expression<String>? id,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentMetaDeleteRowsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return DocumentMetaDeleteRowsCompanion(
      id: id ?? this.id,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentMetaDeleteRowsCompanion(')
          ..write('id: $id, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeightEntryRowsTable extends WeightEntryRows
    with TableInfo<$WeightEntryRowsTable, WeightEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightEntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    value,
    unit,
    recordedAt,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_entry_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $WeightEntryRowsTable createAlias(String alias) {
    return $WeightEntryRowsTable(attachedDatabase, alias);
  }
}

class WeightEntryRow extends DataClass implements Insertable<WeightEntryRow> {
  final String id;
  final String petId;
  final double value;
  final String unit;
  final DateTime recordedAt;
  final DateTime writtenAt;
  const WeightEntryRow({
    required this.id,
    required this.petId,
    required this.value,
    required this.unit,
    required this.recordedAt,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  WeightEntryRowsCompanion toCompanion(bool nullToAbsent) {
    return WeightEntryRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      value: Value(value),
      unit: Value(unit),
      recordedAt: Value(recordedAt),
      writtenAt: Value(writtenAt),
    );
  }

  factory WeightEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightEntryRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  WeightEntryRow copyWith({
    String? id,
    String? petId,
    double? value,
    String? unit,
    DateTime? recordedAt,
    DateTime? writtenAt,
  }) => WeightEntryRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    value: value ?? this.value,
    unit: unit ?? this.unit,
    recordedAt: recordedAt ?? this.recordedAt,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  WeightEntryRow copyWithCompanion(WeightEntryRowsCompanion data) {
    return WeightEntryRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntryRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, value, unit, recordedAt, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightEntryRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.value == this.value &&
          other.unit == this.unit &&
          other.recordedAt == this.recordedAt &&
          other.writtenAt == this.writtenAt);
}

class WeightEntryRowsCompanion extends UpdateCompanion<WeightEntryRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<double> value;
  final Value<String> unit;
  final Value<DateTime> recordedAt;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const WeightEntryRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeightEntryRowsCompanion.insert({
    required String id,
    required String petId,
    required double value,
    required String unit,
    required DateTime recordedAt,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       value = Value(value),
       unit = Value(unit),
       recordedAt = Value(recordedAt),
       writtenAt = Value(writtenAt);
  static Insertable<WeightEntryRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeightEntryRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<double>? value,
    Value<String>? unit,
    Value<DateTime>? recordedAt,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return WeightEntryRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      recordedAt: recordedAt ?? this.recordedAt,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntryRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClinicalNoteRowsTable extends ClinicalNoteRows
    with TableInfo<$ClinicalNoteRowsTable, ClinicalNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClinicalNoteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedEventIdMeta = const VerificationMeta(
    'linkedEventId',
  );
  @override
  late final GeneratedColumn<String> linkedEventId = GeneratedColumn<String>(
    'linked_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedLabResultIdMeta = const VerificationMeta(
    'linkedLabResultId',
  );
  @override
  late final GeneratedColumn<String> linkedLabResultId =
      GeneratedColumn<String>(
        'linked_lab_result_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    authorId,
    label,
    title,
    body,
    recordedAt,
    linkedEventId,
    linkedLabResultId,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clinical_note_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClinicalNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('linked_event_id')) {
      context.handle(
        _linkedEventIdMeta,
        linkedEventId.isAcceptableOrUnknown(
          data['linked_event_id']!,
          _linkedEventIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_lab_result_id')) {
      context.handle(
        _linkedLabResultIdMeta,
        linkedLabResultId.isAcceptableOrUnknown(
          data['linked_lab_result_id']!,
          _linkedLabResultIdMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClinicalNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClinicalNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      linkedEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_event_id'],
      ),
      linkedLabResultId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_lab_result_id'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $ClinicalNoteRowsTable createAlias(String alias) {
    return $ClinicalNoteRowsTable(attachedDatabase, alias);
  }
}

class ClinicalNoteRow extends DataClass implements Insertable<ClinicalNoteRow> {
  final String id;
  final String petId;
  final String authorId;
  final String label;
  final String? title;
  final String body;
  final DateTime recordedAt;
  final String? linkedEventId;
  final String? linkedLabResultId;
  final DateTime writtenAt;
  const ClinicalNoteRow({
    required this.id,
    required this.petId,
    required this.authorId,
    required this.label,
    this.title,
    required this.body,
    required this.recordedAt,
    this.linkedEventId,
    this.linkedLabResultId,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['author_id'] = Variable<String>(authorId);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['body'] = Variable<String>(body);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    if (!nullToAbsent || linkedEventId != null) {
      map['linked_event_id'] = Variable<String>(linkedEventId);
    }
    if (!nullToAbsent || linkedLabResultId != null) {
      map['linked_lab_result_id'] = Variable<String>(linkedLabResultId);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  ClinicalNoteRowsCompanion toCompanion(bool nullToAbsent) {
    return ClinicalNoteRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      authorId: Value(authorId),
      label: Value(label),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      body: Value(body),
      recordedAt: Value(recordedAt),
      linkedEventId: linkedEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedEventId),
      linkedLabResultId: linkedLabResultId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedLabResultId),
      writtenAt: Value(writtenAt),
    );
  }

  factory ClinicalNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClinicalNoteRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      authorId: serializer.fromJson<String>(json['authorId']),
      label: serializer.fromJson<String>(json['label']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      linkedEventId: serializer.fromJson<String?>(json['linkedEventId']),
      linkedLabResultId: serializer.fromJson<String?>(
        json['linkedLabResultId'],
      ),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'authorId': serializer.toJson<String>(authorId),
      'label': serializer.toJson<String>(label),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String>(body),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'linkedEventId': serializer.toJson<String?>(linkedEventId),
      'linkedLabResultId': serializer.toJson<String?>(linkedLabResultId),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  ClinicalNoteRow copyWith({
    String? id,
    String? petId,
    String? authorId,
    String? label,
    Value<String?> title = const Value.absent(),
    String? body,
    DateTime? recordedAt,
    Value<String?> linkedEventId = const Value.absent(),
    Value<String?> linkedLabResultId = const Value.absent(),
    DateTime? writtenAt,
  }) => ClinicalNoteRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    authorId: authorId ?? this.authorId,
    label: label ?? this.label,
    title: title.present ? title.value : this.title,
    body: body ?? this.body,
    recordedAt: recordedAt ?? this.recordedAt,
    linkedEventId: linkedEventId.present
        ? linkedEventId.value
        : this.linkedEventId,
    linkedLabResultId: linkedLabResultId.present
        ? linkedLabResultId.value
        : this.linkedLabResultId,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  ClinicalNoteRow copyWithCompanion(ClinicalNoteRowsCompanion data) {
    return ClinicalNoteRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      label: data.label.present ? data.label.value : this.label,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      linkedEventId: data.linkedEventId.present
          ? data.linkedEventId.value
          : this.linkedEventId,
      linkedLabResultId: data.linkedLabResultId.present
          ? data.linkedLabResultId.value
          : this.linkedLabResultId,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClinicalNoteRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('authorId: $authorId, ')
          ..write('label: $label, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('linkedEventId: $linkedEventId, ')
          ..write('linkedLabResultId: $linkedLabResultId, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    authorId,
    label,
    title,
    body,
    recordedAt,
    linkedEventId,
    linkedLabResultId,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClinicalNoteRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.authorId == this.authorId &&
          other.label == this.label &&
          other.title == this.title &&
          other.body == this.body &&
          other.recordedAt == this.recordedAt &&
          other.linkedEventId == this.linkedEventId &&
          other.linkedLabResultId == this.linkedLabResultId &&
          other.writtenAt == this.writtenAt);
}

class ClinicalNoteRowsCompanion extends UpdateCompanion<ClinicalNoteRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> authorId;
  final Value<String> label;
  final Value<String?> title;
  final Value<String> body;
  final Value<DateTime> recordedAt;
  final Value<String?> linkedEventId;
  final Value<String?> linkedLabResultId;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const ClinicalNoteRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.label = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.linkedEventId = const Value.absent(),
    this.linkedLabResultId = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClinicalNoteRowsCompanion.insert({
    required String id,
    required String petId,
    required String authorId,
    required String label,
    this.title = const Value.absent(),
    required String body,
    required DateTime recordedAt,
    this.linkedEventId = const Value.absent(),
    this.linkedLabResultId = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       authorId = Value(authorId),
       label = Value(label),
       body = Value(body),
       recordedAt = Value(recordedAt),
       writtenAt = Value(writtenAt);
  static Insertable<ClinicalNoteRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? authorId,
    Expression<String>? label,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? recordedAt,
    Expression<String>? linkedEventId,
    Expression<String>? linkedLabResultId,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (authorId != null) 'author_id': authorId,
      if (label != null) 'label': label,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (linkedEventId != null) 'linked_event_id': linkedEventId,
      if (linkedLabResultId != null) 'linked_lab_result_id': linkedLabResultId,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClinicalNoteRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? authorId,
    Value<String>? label,
    Value<String?>? title,
    Value<String>? body,
    Value<DateTime>? recordedAt,
    Value<String?>? linkedEventId,
    Value<String?>? linkedLabResultId,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return ClinicalNoteRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      authorId: authorId ?? this.authorId,
      label: label ?? this.label,
      title: title ?? this.title,
      body: body ?? this.body,
      recordedAt: recordedAt ?? this.recordedAt,
      linkedEventId: linkedEventId ?? this.linkedEventId,
      linkedLabResultId: linkedLabResultId ?? this.linkedLabResultId,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (linkedEventId.present) {
      map['linked_event_id'] = Variable<String>(linkedEventId.value);
    }
    if (linkedLabResultId.present) {
      map['linked_lab_result_id'] = Variable<String>(linkedLabResultId.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClinicalNoteRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('authorId: $authorId, ')
          ..write('label: $label, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('linkedEventId: $linkedEventId, ')
          ..write('linkedLabResultId: $linkedLabResultId, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LabResultRowsTable extends LabResultRows
    with TableInfo<$LabResultRowsTable, LabResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LabResultRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clinicMeta = const VerificationMeta('clinic');
  @override
  late final GeneratedColumn<String> clinic = GeneratedColumn<String>(
    'clinic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _analytesJsonMeta = const VerificationMeta(
    'analytesJson',
  );
  @override
  late final GeneratedColumn<String> analytesJson = GeneratedColumn<String>(
    'analytes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attachmentIdMeta = const VerificationMeta(
    'attachmentId',
  );
  @override
  late final GeneratedColumn<String> attachmentId = GeneratedColumn<String>(
    'attachment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attachmentMissingMeta = const VerificationMeta(
    'attachmentMissing',
  );
  @override
  late final GeneratedColumn<bool> attachmentMissing = GeneratedColumn<bool>(
    'attachment_missing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("attachment_missing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    title,
    recordedAt,
    clinic,
    analytesJson,
    attachmentId,
    attachmentMissing,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lab_result_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<LabResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('clinic')) {
      context.handle(
        _clinicMeta,
        clinic.isAcceptableOrUnknown(data['clinic']!, _clinicMeta),
      );
    }
    if (data.containsKey('analytes_json')) {
      context.handle(
        _analytesJsonMeta,
        analytesJson.isAcceptableOrUnknown(
          data['analytes_json']!,
          _analytesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_analytesJsonMeta);
    }
    if (data.containsKey('attachment_id')) {
      context.handle(
        _attachmentIdMeta,
        attachmentId.isAcceptableOrUnknown(
          data['attachment_id']!,
          _attachmentIdMeta,
        ),
      );
    }
    if (data.containsKey('attachment_missing')) {
      context.handle(
        _attachmentMissingMeta,
        attachmentMissing.isAcceptableOrUnknown(
          data['attachment_missing']!,
          _attachmentMissingMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LabResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LabResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      clinic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinic'],
      ),
      analytesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}analytes_json'],
      )!,
      attachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_id'],
      ),
      attachmentMissing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}attachment_missing'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $LabResultRowsTable createAlias(String alias) {
    return $LabResultRowsTable(attachedDatabase, alias);
  }
}

class LabResultRow extends DataClass implements Insertable<LabResultRow> {
  final String id;
  final String petId;
  final String title;
  final DateTime recordedAt;
  final String? clinic;
  final String analytesJson;
  final String? attachmentId;
  final bool attachmentMissing;
  final DateTime writtenAt;
  const LabResultRow({
    required this.id,
    required this.petId,
    required this.title,
    required this.recordedAt,
    this.clinic,
    required this.analytesJson,
    this.attachmentId,
    required this.attachmentMissing,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['title'] = Variable<String>(title);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    if (!nullToAbsent || clinic != null) {
      map['clinic'] = Variable<String>(clinic);
    }
    map['analytes_json'] = Variable<String>(analytesJson);
    if (!nullToAbsent || attachmentId != null) {
      map['attachment_id'] = Variable<String>(attachmentId);
    }
    map['attachment_missing'] = Variable<bool>(attachmentMissing);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  LabResultRowsCompanion toCompanion(bool nullToAbsent) {
    return LabResultRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      title: Value(title),
      recordedAt: Value(recordedAt),
      clinic: clinic == null && nullToAbsent
          ? const Value.absent()
          : Value(clinic),
      analytesJson: Value(analytesJson),
      attachmentId: attachmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(attachmentId),
      attachmentMissing: Value(attachmentMissing),
      writtenAt: Value(writtenAt),
    );
  }

  factory LabResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LabResultRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      title: serializer.fromJson<String>(json['title']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      clinic: serializer.fromJson<String?>(json['clinic']),
      analytesJson: serializer.fromJson<String>(json['analytesJson']),
      attachmentId: serializer.fromJson<String?>(json['attachmentId']),
      attachmentMissing: serializer.fromJson<bool>(json['attachmentMissing']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'title': serializer.toJson<String>(title),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'clinic': serializer.toJson<String?>(clinic),
      'analytesJson': serializer.toJson<String>(analytesJson),
      'attachmentId': serializer.toJson<String?>(attachmentId),
      'attachmentMissing': serializer.toJson<bool>(attachmentMissing),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  LabResultRow copyWith({
    String? id,
    String? petId,
    String? title,
    DateTime? recordedAt,
    Value<String?> clinic = const Value.absent(),
    String? analytesJson,
    Value<String?> attachmentId = const Value.absent(),
    bool? attachmentMissing,
    DateTime? writtenAt,
  }) => LabResultRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    title: title ?? this.title,
    recordedAt: recordedAt ?? this.recordedAt,
    clinic: clinic.present ? clinic.value : this.clinic,
    analytesJson: analytesJson ?? this.analytesJson,
    attachmentId: attachmentId.present ? attachmentId.value : this.attachmentId,
    attachmentMissing: attachmentMissing ?? this.attachmentMissing,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  LabResultRow copyWithCompanion(LabResultRowsCompanion data) {
    return LabResultRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      title: data.title.present ? data.title.value : this.title,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      clinic: data.clinic.present ? data.clinic.value : this.clinic,
      analytesJson: data.analytesJson.present
          ? data.analytesJson.value
          : this.analytesJson,
      attachmentId: data.attachmentId.present
          ? data.attachmentId.value
          : this.attachmentId,
      attachmentMissing: data.attachmentMissing.present
          ? data.attachmentMissing.value
          : this.attachmentMissing,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LabResultRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('clinic: $clinic, ')
          ..write('analytesJson: $analytesJson, ')
          ..write('attachmentId: $attachmentId, ')
          ..write('attachmentMissing: $attachmentMissing, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    title,
    recordedAt,
    clinic,
    analytesJson,
    attachmentId,
    attachmentMissing,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LabResultRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.title == this.title &&
          other.recordedAt == this.recordedAt &&
          other.clinic == this.clinic &&
          other.analytesJson == this.analytesJson &&
          other.attachmentId == this.attachmentId &&
          other.attachmentMissing == this.attachmentMissing &&
          other.writtenAt == this.writtenAt);
}

class LabResultRowsCompanion extends UpdateCompanion<LabResultRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> title;
  final Value<DateTime> recordedAt;
  final Value<String?> clinic;
  final Value<String> analytesJson;
  final Value<String?> attachmentId;
  final Value<bool> attachmentMissing;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const LabResultRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.title = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.clinic = const Value.absent(),
    this.analytesJson = const Value.absent(),
    this.attachmentId = const Value.absent(),
    this.attachmentMissing = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LabResultRowsCompanion.insert({
    required String id,
    required String petId,
    required String title,
    required DateTime recordedAt,
    this.clinic = const Value.absent(),
    required String analytesJson,
    this.attachmentId = const Value.absent(),
    this.attachmentMissing = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       title = Value(title),
       recordedAt = Value(recordedAt),
       analytesJson = Value(analytesJson),
       writtenAt = Value(writtenAt);
  static Insertable<LabResultRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? title,
    Expression<DateTime>? recordedAt,
    Expression<String>? clinic,
    Expression<String>? analytesJson,
    Expression<String>? attachmentId,
    Expression<bool>? attachmentMissing,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (title != null) 'title': title,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (clinic != null) 'clinic': clinic,
      if (analytesJson != null) 'analytes_json': analytesJson,
      if (attachmentId != null) 'attachment_id': attachmentId,
      if (attachmentMissing != null) 'attachment_missing': attachmentMissing,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LabResultRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? title,
    Value<DateTime>? recordedAt,
    Value<String?>? clinic,
    Value<String>? analytesJson,
    Value<String?>? attachmentId,
    Value<bool>? attachmentMissing,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return LabResultRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      recordedAt: recordedAt ?? this.recordedAt,
      clinic: clinic ?? this.clinic,
      analytesJson: analytesJson ?? this.analytesJson,
      attachmentId: attachmentId ?? this.attachmentId,
      attachmentMissing: attachmentMissing ?? this.attachmentMissing,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (clinic.present) {
      map['clinic'] = Variable<String>(clinic.value);
    }
    if (analytesJson.present) {
      map['analytes_json'] = Variable<String>(analytesJson.value);
    }
    if (attachmentId.present) {
      map['attachment_id'] = Variable<String>(attachmentId.value);
    }
    if (attachmentMissing.present) {
      map['attachment_missing'] = Variable<bool>(attachmentMissing.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabResultRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('clinic: $clinic, ')
          ..write('analytesJson: $analytesJson, ')
          ..write('attachmentId: $attachmentId, ')
          ..write('attachmentMissing: $attachmentMissing, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TreatmentPlanRowsTable extends TreatmentPlanRows
    with TableInfo<$TreatmentPlanRowsTable, TreatmentPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TreatmentPlanRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedEventIdsJsonMeta =
      const VerificationMeta('linkedEventIdsJson');
  @override
  late final GeneratedColumn<String> linkedEventIdsJson =
      GeneratedColumn<String>(
        'linked_event_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    name,
    instructions,
    startsAt,
    endsAt,
    status,
    linkedEventIdsJson,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'treatment_plan_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TreatmentPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instructionsMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('linked_event_ids_json')) {
      context.handle(
        _linkedEventIdsJsonMeta,
        linkedEventIdsJson.isAcceptableOrUnknown(
          data['linked_event_ids_json']!,
          _linkedEventIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TreatmentPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TreatmentPlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      linkedEventIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_event_ids_json'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $TreatmentPlanRowsTable createAlias(String alias) {
    return $TreatmentPlanRowsTable(attachedDatabase, alias);
  }
}

class TreatmentPlanRow extends DataClass
    implements Insertable<TreatmentPlanRow> {
  final String id;
  final String petId;
  final String name;
  final String instructions;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String status;
  final String linkedEventIdsJson;
  final DateTime writtenAt;
  const TreatmentPlanRow({
    required this.id,
    required this.petId,
    required this.name,
    required this.instructions,
    required this.startsAt,
    this.endsAt,
    required this.status,
    required this.linkedEventIdsJson,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['name'] = Variable<String>(name);
    map['instructions'] = Variable<String>(instructions);
    map['starts_at'] = Variable<DateTime>(startsAt);
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<DateTime>(endsAt);
    }
    map['status'] = Variable<String>(status);
    map['linked_event_ids_json'] = Variable<String>(linkedEventIdsJson);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  TreatmentPlanRowsCompanion toCompanion(bool nullToAbsent) {
    return TreatmentPlanRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      name: Value(name),
      instructions: Value(instructions),
      startsAt: Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      status: Value(status),
      linkedEventIdsJson: Value(linkedEventIdsJson),
      writtenAt: Value(writtenAt),
    );
  }

  factory TreatmentPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TreatmentPlanRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      name: serializer.fromJson<String>(json['name']),
      instructions: serializer.fromJson<String>(json['instructions']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime?>(json['endsAt']),
      status: serializer.fromJson<String>(json['status']),
      linkedEventIdsJson: serializer.fromJson<String>(
        json['linkedEventIdsJson'],
      ),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'name': serializer.toJson<String>(name),
      'instructions': serializer.toJson<String>(instructions),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'endsAt': serializer.toJson<DateTime?>(endsAt),
      'status': serializer.toJson<String>(status),
      'linkedEventIdsJson': serializer.toJson<String>(linkedEventIdsJson),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  TreatmentPlanRow copyWith({
    String? id,
    String? petId,
    String? name,
    String? instructions,
    DateTime? startsAt,
    Value<DateTime?> endsAt = const Value.absent(),
    String? status,
    String? linkedEventIdsJson,
    DateTime? writtenAt,
  }) => TreatmentPlanRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    name: name ?? this.name,
    instructions: instructions ?? this.instructions,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    status: status ?? this.status,
    linkedEventIdsJson: linkedEventIdsJson ?? this.linkedEventIdsJson,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  TreatmentPlanRow copyWithCompanion(TreatmentPlanRowsCompanion data) {
    return TreatmentPlanRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      name: data.name.present ? data.name.value : this.name,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      status: data.status.present ? data.status.value : this.status,
      linkedEventIdsJson: data.linkedEventIdsJson.present
          ? data.linkedEventIdsJson.value
          : this.linkedEventIdsJson,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TreatmentPlanRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('instructions: $instructions, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('status: $status, ')
          ..write('linkedEventIdsJson: $linkedEventIdsJson, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    name,
    instructions,
    startsAt,
    endsAt,
    status,
    linkedEventIdsJson,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TreatmentPlanRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.name == this.name &&
          other.instructions == this.instructions &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.status == this.status &&
          other.linkedEventIdsJson == this.linkedEventIdsJson &&
          other.writtenAt == this.writtenAt);
}

class TreatmentPlanRowsCompanion extends UpdateCompanion<TreatmentPlanRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> name;
  final Value<String> instructions;
  final Value<DateTime> startsAt;
  final Value<DateTime?> endsAt;
  final Value<String> status;
  final Value<String> linkedEventIdsJson;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const TreatmentPlanRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.name = const Value.absent(),
    this.instructions = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.status = const Value.absent(),
    this.linkedEventIdsJson = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TreatmentPlanRowsCompanion.insert({
    required String id,
    required String petId,
    required String name,
    required String instructions,
    required DateTime startsAt,
    this.endsAt = const Value.absent(),
    required String status,
    this.linkedEventIdsJson = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       name = Value(name),
       instructions = Value(instructions),
       startsAt = Value(startsAt),
       status = Value(status),
       writtenAt = Value(writtenAt);
  static Insertable<TreatmentPlanRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? name,
    Expression<String>? instructions,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? status,
    Expression<String>? linkedEventIdsJson,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (name != null) 'name': name,
      if (instructions != null) 'instructions': instructions,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (status != null) 'status': status,
      if (linkedEventIdsJson != null)
        'linked_event_ids_json': linkedEventIdsJson,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TreatmentPlanRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? name,
    Value<String>? instructions,
    Value<DateTime>? startsAt,
    Value<DateTime?>? endsAt,
    Value<String>? status,
    Value<String>? linkedEventIdsJson,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return TreatmentPlanRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      name: name ?? this.name,
      instructions: instructions ?? this.instructions,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      status: status ?? this.status,
      linkedEventIdsJson: linkedEventIdsJson ?? this.linkedEventIdsJson,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (linkedEventIdsJson.present) {
      map['linked_event_ids_json'] = Variable<String>(linkedEventIdsJson.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TreatmentPlanRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('instructions: $instructions, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('status: $status, ')
          ..write('linkedEventIdsJson: $linkedEventIdsJson, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncidentRowsTable extends IncidentRows
    with TableInfo<$IncidentRowsTable, IncidentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncidentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationTextMeta = const VerificationMeta(
    'durationText',
  );
  @override
  late final GeneratedColumn<String> durationText = GeneratedColumn<String>(
    'duration_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoDocumentIdMeta = const VerificationMeta(
    'photoDocumentId',
  );
  @override
  late final GeneratedColumn<String> photoDocumentId = GeneratedColumn<String>(
    'photo_document_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clinicalNoteIdMeta = const VerificationMeta(
    'clinicalNoteId',
  );
  @override
  late final GeneratedColumn<String> clinicalNoteId = GeneratedColumn<String>(
    'clinical_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    authorId,
    kind,
    occurredAt,
    note,
    severity,
    durationMinutes,
    durationText,
    photoDocumentId,
    clinicalNoteId,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incident_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncidentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('duration_text')) {
      context.handle(
        _durationTextMeta,
        durationText.isAcceptableOrUnknown(
          data['duration_text']!,
          _durationTextMeta,
        ),
      );
    }
    if (data.containsKey('photo_document_id')) {
      context.handle(
        _photoDocumentIdMeta,
        photoDocumentId.isAcceptableOrUnknown(
          data['photo_document_id']!,
          _photoDocumentIdMeta,
        ),
      );
    }
    if (data.containsKey('clinical_note_id')) {
      context.handle(
        _clinicalNoteIdMeta,
        clinicalNoteId.isAcceptableOrUnknown(
          data['clinical_note_id']!,
          _clinicalNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncidentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncidentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      ),
      durationText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration_text'],
      ),
      photoDocumentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_document_id'],
      ),
      clinicalNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinical_note_id'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $IncidentRowsTable createAlias(String alias) {
    return $IncidentRowsTable(attachedDatabase, alias);
  }
}

class IncidentRow extends DataClass implements Insertable<IncidentRow> {
  final String id;
  final String petId;
  final String authorId;
  final String kind;
  final DateTime occurredAt;
  final String? note;
  final String? severity;
  final int? durationMinutes;
  final String? durationText;
  final String? photoDocumentId;
  final String? clinicalNoteId;
  final DateTime writtenAt;
  const IncidentRow({
    required this.id,
    required this.petId,
    required this.authorId,
    required this.kind,
    required this.occurredAt,
    this.note,
    this.severity,
    this.durationMinutes,
    this.durationText,
    this.photoDocumentId,
    this.clinicalNoteId,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['author_id'] = Variable<String>(authorId);
    map['kind'] = Variable<String>(kind);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || severity != null) {
      map['severity'] = Variable<String>(severity);
    }
    if (!nullToAbsent || durationMinutes != null) {
      map['duration_minutes'] = Variable<int>(durationMinutes);
    }
    if (!nullToAbsent || durationText != null) {
      map['duration_text'] = Variable<String>(durationText);
    }
    if (!nullToAbsent || photoDocumentId != null) {
      map['photo_document_id'] = Variable<String>(photoDocumentId);
    }
    if (!nullToAbsent || clinicalNoteId != null) {
      map['clinical_note_id'] = Variable<String>(clinicalNoteId);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  IncidentRowsCompanion toCompanion(bool nullToAbsent) {
    return IncidentRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      authorId: Value(authorId),
      kind: Value(kind),
      occurredAt: Value(occurredAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      severity: severity == null && nullToAbsent
          ? const Value.absent()
          : Value(severity),
      durationMinutes: durationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMinutes),
      durationText: durationText == null && nullToAbsent
          ? const Value.absent()
          : Value(durationText),
      photoDocumentId: photoDocumentId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoDocumentId),
      clinicalNoteId: clinicalNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(clinicalNoteId),
      writtenAt: Value(writtenAt),
    );
  }

  factory IncidentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncidentRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      authorId: serializer.fromJson<String>(json['authorId']),
      kind: serializer.fromJson<String>(json['kind']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      note: serializer.fromJson<String?>(json['note']),
      severity: serializer.fromJson<String?>(json['severity']),
      durationMinutes: serializer.fromJson<int?>(json['durationMinutes']),
      durationText: serializer.fromJson<String?>(json['durationText']),
      photoDocumentId: serializer.fromJson<String?>(json['photoDocumentId']),
      clinicalNoteId: serializer.fromJson<String?>(json['clinicalNoteId']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'authorId': serializer.toJson<String>(authorId),
      'kind': serializer.toJson<String>(kind),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'note': serializer.toJson<String?>(note),
      'severity': serializer.toJson<String?>(severity),
      'durationMinutes': serializer.toJson<int?>(durationMinutes),
      'durationText': serializer.toJson<String?>(durationText),
      'photoDocumentId': serializer.toJson<String?>(photoDocumentId),
      'clinicalNoteId': serializer.toJson<String?>(clinicalNoteId),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  IncidentRow copyWith({
    String? id,
    String? petId,
    String? authorId,
    String? kind,
    DateTime? occurredAt,
    Value<String?> note = const Value.absent(),
    Value<String?> severity = const Value.absent(),
    Value<int?> durationMinutes = const Value.absent(),
    Value<String?> durationText = const Value.absent(),
    Value<String?> photoDocumentId = const Value.absent(),
    Value<String?> clinicalNoteId = const Value.absent(),
    DateTime? writtenAt,
  }) => IncidentRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    authorId: authorId ?? this.authorId,
    kind: kind ?? this.kind,
    occurredAt: occurredAt ?? this.occurredAt,
    note: note.present ? note.value : this.note,
    severity: severity.present ? severity.value : this.severity,
    durationMinutes: durationMinutes.present
        ? durationMinutes.value
        : this.durationMinutes,
    durationText: durationText.present ? durationText.value : this.durationText,
    photoDocumentId: photoDocumentId.present
        ? photoDocumentId.value
        : this.photoDocumentId,
    clinicalNoteId: clinicalNoteId.present
        ? clinicalNoteId.value
        : this.clinicalNoteId,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  IncidentRow copyWithCompanion(IncidentRowsCompanion data) {
    return IncidentRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      kind: data.kind.present ? data.kind.value : this.kind,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      note: data.note.present ? data.note.value : this.note,
      severity: data.severity.present ? data.severity.value : this.severity,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      durationText: data.durationText.present
          ? data.durationText.value
          : this.durationText,
      photoDocumentId: data.photoDocumentId.present
          ? data.photoDocumentId.value
          : this.photoDocumentId,
      clinicalNoteId: data.clinicalNoteId.present
          ? data.clinicalNoteId.value
          : this.clinicalNoteId,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncidentRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('authorId: $authorId, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('note: $note, ')
          ..write('severity: $severity, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('durationText: $durationText, ')
          ..write('photoDocumentId: $photoDocumentId, ')
          ..write('clinicalNoteId: $clinicalNoteId, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    authorId,
    kind,
    occurredAt,
    note,
    severity,
    durationMinutes,
    durationText,
    photoDocumentId,
    clinicalNoteId,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncidentRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.authorId == this.authorId &&
          other.kind == this.kind &&
          other.occurredAt == this.occurredAt &&
          other.note == this.note &&
          other.severity == this.severity &&
          other.durationMinutes == this.durationMinutes &&
          other.durationText == this.durationText &&
          other.photoDocumentId == this.photoDocumentId &&
          other.clinicalNoteId == this.clinicalNoteId &&
          other.writtenAt == this.writtenAt);
}

class IncidentRowsCompanion extends UpdateCompanion<IncidentRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> authorId;
  final Value<String> kind;
  final Value<DateTime> occurredAt;
  final Value<String?> note;
  final Value<String?> severity;
  final Value<int?> durationMinutes;
  final Value<String?> durationText;
  final Value<String?> photoDocumentId;
  final Value<String?> clinicalNoteId;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const IncidentRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.kind = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.note = const Value.absent(),
    this.severity = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.durationText = const Value.absent(),
    this.photoDocumentId = const Value.absent(),
    this.clinicalNoteId = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncidentRowsCompanion.insert({
    required String id,
    required String petId,
    required String authorId,
    required String kind,
    required DateTime occurredAt,
    this.note = const Value.absent(),
    this.severity = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.durationText = const Value.absent(),
    this.photoDocumentId = const Value.absent(),
    this.clinicalNoteId = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       authorId = Value(authorId),
       kind = Value(kind),
       occurredAt = Value(occurredAt),
       writtenAt = Value(writtenAt);
  static Insertable<IncidentRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? authorId,
    Expression<String>? kind,
    Expression<DateTime>? occurredAt,
    Expression<String>? note,
    Expression<String>? severity,
    Expression<int>? durationMinutes,
    Expression<String>? durationText,
    Expression<String>? photoDocumentId,
    Expression<String>? clinicalNoteId,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (authorId != null) 'author_id': authorId,
      if (kind != null) 'kind': kind,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (note != null) 'note': note,
      if (severity != null) 'severity': severity,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (durationText != null) 'duration_text': durationText,
      if (photoDocumentId != null) 'photo_document_id': photoDocumentId,
      if (clinicalNoteId != null) 'clinical_note_id': clinicalNoteId,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncidentRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? authorId,
    Value<String>? kind,
    Value<DateTime>? occurredAt,
    Value<String?>? note,
    Value<String?>? severity,
    Value<int?>? durationMinutes,
    Value<String?>? durationText,
    Value<String?>? photoDocumentId,
    Value<String?>? clinicalNoteId,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return IncidentRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      authorId: authorId ?? this.authorId,
      kind: kind ?? this.kind,
      occurredAt: occurredAt ?? this.occurredAt,
      note: note ?? this.note,
      severity: severity ?? this.severity,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      durationText: durationText ?? this.durationText,
      photoDocumentId: photoDocumentId ?? this.photoDocumentId,
      clinicalNoteId: clinicalNoteId ?? this.clinicalNoteId,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (durationText.present) {
      map['duration_text'] = Variable<String>(durationText.value);
    }
    if (photoDocumentId.present) {
      map['photo_document_id'] = Variable<String>(photoDocumentId.value);
    }
    if (clinicalNoteId.present) {
      map['clinical_note_id'] = Variable<String>(clinicalNoteId.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncidentRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('authorId: $authorId, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('note: $note, ')
          ..write('severity: $severity, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('durationText: $durationText, ')
          ..write('photoDocumentId: $photoDocumentId, ')
          ..write('clinicalNoteId: $clinicalNoteId, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareTaskRowsTable extends CareTaskRows
    with TableInfo<$CareTaskRowsTable, CareTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareTaskRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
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
  static const VerificationMeta _scheduleHintMeta = const VerificationMeta(
    'scheduleHint',
  );
  @override
  late final GeneratedColumn<String> scheduleHint = GeneratedColumn<String>(
    'schedule_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    title,
    scheduleHint,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_task_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('schedule_hint')) {
      context.handle(
        _scheduleHintMeta,
        scheduleHint.isAcceptableOrUnknown(
          data['schedule_hint']!,
          _scheduleHintMeta,
        ),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      scheduleHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_hint'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $CareTaskRowsTable createAlias(String alias) {
    return $CareTaskRowsTable(attachedDatabase, alias);
  }
}

class CareTaskRow extends DataClass implements Insertable<CareTaskRow> {
  final String id;
  final String petId;
  final String title;
  final String? scheduleHint;
  final DateTime writtenAt;
  const CareTaskRow({
    required this.id,
    required this.petId,
    required this.title,
    this.scheduleHint,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || scheduleHint != null) {
      map['schedule_hint'] = Variable<String>(scheduleHint);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  CareTaskRowsCompanion toCompanion(bool nullToAbsent) {
    return CareTaskRowsCompanion(
      id: Value(id),
      petId: Value(petId),
      title: Value(title),
      scheduleHint: scheduleHint == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleHint),
      writtenAt: Value(writtenAt),
    );
  }

  factory CareTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareTaskRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      title: serializer.fromJson<String>(json['title']),
      scheduleHint: serializer.fromJson<String?>(json['scheduleHint']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'title': serializer.toJson<String>(title),
      'scheduleHint': serializer.toJson<String?>(scheduleHint),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  CareTaskRow copyWith({
    String? id,
    String? petId,
    String? title,
    Value<String?> scheduleHint = const Value.absent(),
    DateTime? writtenAt,
  }) => CareTaskRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    title: title ?? this.title,
    scheduleHint: scheduleHint.present ? scheduleHint.value : this.scheduleHint,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  CareTaskRow copyWithCompanion(CareTaskRowsCompanion data) {
    return CareTaskRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      title: data.title.present ? data.title.value : this.title,
      scheduleHint: data.scheduleHint.present
          ? data.scheduleHint.value
          : this.scheduleHint,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareTaskRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('scheduleHint: $scheduleHint, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, petId, title, scheduleHint, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareTaskRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.title == this.title &&
          other.scheduleHint == this.scheduleHint &&
          other.writtenAt == this.writtenAt);
}

class CareTaskRowsCompanion extends UpdateCompanion<CareTaskRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> title;
  final Value<String?> scheduleHint;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const CareTaskRowsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.title = const Value.absent(),
    this.scheduleHint = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareTaskRowsCompanion.insert({
    required String id,
    required String petId,
    required String title,
    this.scheduleHint = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       title = Value(title),
       writtenAt = Value(writtenAt);
  static Insertable<CareTaskRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? title,
    Expression<String>? scheduleHint,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (title != null) 'title': title,
      if (scheduleHint != null) 'schedule_hint': scheduleHint,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareTaskRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? title,
    Value<String?>? scheduleHint,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return CareTaskRowsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      scheduleHint: scheduleHint ?? this.scheduleHint,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scheduleHint.present) {
      map['schedule_hint'] = Variable<String>(scheduleHint.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareTaskRowsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('scheduleHint: $scheduleHint, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareTaskCompletionRowsTable extends CareTaskCompletionRows
    with TableInfo<$CareTaskCompletionRowsTable, CareTaskCompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareTaskCompletionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedByMeta = const VerificationMeta(
    'completedBy',
  );
  @override
  late final GeneratedColumn<String> completedBy = GeneratedColumn<String>(
    'completed_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    petId,
    completedBy,
    at,
    note,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_task_completion_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareTaskCompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('completed_by')) {
      context.handle(
        _completedByMeta,
        completedBy.isAcceptableOrUnknown(
          data['completed_by']!,
          _completedByMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedByMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareTaskCompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareTaskCompletionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      completedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_by'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $CareTaskCompletionRowsTable createAlias(String alias) {
    return $CareTaskCompletionRowsTable(attachedDatabase, alias);
  }
}

class CareTaskCompletionRow extends DataClass
    implements Insertable<CareTaskCompletionRow> {
  final String id;
  final String taskId;
  final String petId;
  final String completedBy;
  final DateTime at;
  final String? note;
  final DateTime writtenAt;
  const CareTaskCompletionRow({
    required this.id,
    required this.taskId,
    required this.petId,
    required this.completedBy,
    required this.at,
    this.note,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['pet_id'] = Variable<String>(petId);
    map['completed_by'] = Variable<String>(completedBy);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  CareTaskCompletionRowsCompanion toCompanion(bool nullToAbsent) {
    return CareTaskCompletionRowsCompanion(
      id: Value(id),
      taskId: Value(taskId),
      petId: Value(petId),
      completedBy: Value(completedBy),
      at: Value(at),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      writtenAt: Value(writtenAt),
    );
  }

  factory CareTaskCompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareTaskCompletionRow(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      petId: serializer.fromJson<String>(json['petId']),
      completedBy: serializer.fromJson<String>(json['completedBy']),
      at: serializer.fromJson<DateTime>(json['at']),
      note: serializer.fromJson<String?>(json['note']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'petId': serializer.toJson<String>(petId),
      'completedBy': serializer.toJson<String>(completedBy),
      'at': serializer.toJson<DateTime>(at),
      'note': serializer.toJson<String?>(note),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  CareTaskCompletionRow copyWith({
    String? id,
    String? taskId,
    String? petId,
    String? completedBy,
    DateTime? at,
    Value<String?> note = const Value.absent(),
    DateTime? writtenAt,
  }) => CareTaskCompletionRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    petId: petId ?? this.petId,
    completedBy: completedBy ?? this.completedBy,
    at: at ?? this.at,
    note: note.present ? note.value : this.note,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  CareTaskCompletionRow copyWithCompanion(
    CareTaskCompletionRowsCompanion data,
  ) {
    return CareTaskCompletionRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      petId: data.petId.present ? data.petId.value : this.petId,
      completedBy: data.completedBy.present
          ? data.completedBy.value
          : this.completedBy,
      at: data.at.present ? data.at.value : this.at,
      note: data.note.present ? data.note.value : this.note,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareTaskCompletionRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('petId: $petId, ')
          ..write('completedBy: $completedBy, ')
          ..write('at: $at, ')
          ..write('note: $note, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, taskId, petId, completedBy, at, note, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareTaskCompletionRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.petId == this.petId &&
          other.completedBy == this.completedBy &&
          other.at == this.at &&
          other.note == this.note &&
          other.writtenAt == this.writtenAt);
}

class CareTaskCompletionRowsCompanion
    extends UpdateCompanion<CareTaskCompletionRow> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<String> petId;
  final Value<String> completedBy;
  final Value<DateTime> at;
  final Value<String?> note;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const CareTaskCompletionRowsCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.petId = const Value.absent(),
    this.completedBy = const Value.absent(),
    this.at = const Value.absent(),
    this.note = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareTaskCompletionRowsCompanion.insert({
    required String id,
    required String taskId,
    required String petId,
    required String completedBy,
    required DateTime at,
    this.note = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       taskId = Value(taskId),
       petId = Value(petId),
       completedBy = Value(completedBy),
       at = Value(at),
       writtenAt = Value(writtenAt);
  static Insertable<CareTaskCompletionRow> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<String>? petId,
    Expression<String>? completedBy,
    Expression<DateTime>? at,
    Expression<String>? note,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (petId != null) 'pet_id': petId,
      if (completedBy != null) 'completed_by': completedBy,
      if (at != null) 'at': at,
      if (note != null) 'note': note,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareTaskCompletionRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? taskId,
    Value<String>? petId,
    Value<String>? completedBy,
    Value<DateTime>? at,
    Value<String?>? note,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return CareTaskCompletionRowsCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      petId: petId ?? this.petId,
      completedBy: completedBy ?? this.completedBy,
      at: at ?? this.at,
      note: note ?? this.note,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (completedBy.present) {
      map['completed_by'] = Variable<String>(completedBy.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareTaskCompletionRowsCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('petId: $petId, ')
          ..write('completedBy: $completedBy, ')
          ..write('at: $at, ')
          ..write('note: $note, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HouseholdCurrencyRowsTable extends HouseholdCurrencyRows
    with TableInfo<$HouseholdCurrencyRowsTable, HouseholdCurrencyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HouseholdCurrencyRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [householdId, currency, writtenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'household_currency_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<HouseholdCurrencyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {householdId};
  @override
  HouseholdCurrencyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HouseholdCurrencyRow(
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $HouseholdCurrencyRowsTable createAlias(String alias) {
    return $HouseholdCurrencyRowsTable(attachedDatabase, alias);
  }
}

class HouseholdCurrencyRow extends DataClass
    implements Insertable<HouseholdCurrencyRow> {
  final String householdId;
  final String currency;
  final DateTime writtenAt;
  const HouseholdCurrencyRow({
    required this.householdId,
    required this.currency,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household_id'] = Variable<String>(householdId);
    map['currency'] = Variable<String>(currency);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  HouseholdCurrencyRowsCompanion toCompanion(bool nullToAbsent) {
    return HouseholdCurrencyRowsCompanion(
      householdId: Value(householdId),
      currency: Value(currency),
      writtenAt: Value(writtenAt),
    );
  }

  factory HouseholdCurrencyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HouseholdCurrencyRow(
      householdId: serializer.fromJson<String>(json['householdId']),
      currency: serializer.fromJson<String>(json['currency']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'householdId': serializer.toJson<String>(householdId),
      'currency': serializer.toJson<String>(currency),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  HouseholdCurrencyRow copyWith({
    String? householdId,
    String? currency,
    DateTime? writtenAt,
  }) => HouseholdCurrencyRow(
    householdId: householdId ?? this.householdId,
    currency: currency ?? this.currency,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  HouseholdCurrencyRow copyWithCompanion(HouseholdCurrencyRowsCompanion data) {
    return HouseholdCurrencyRow(
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      currency: data.currency.present ? data.currency.value : this.currency,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HouseholdCurrencyRow(')
          ..write('householdId: $householdId, ')
          ..write('currency: $currency, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(householdId, currency, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HouseholdCurrencyRow &&
          other.householdId == this.householdId &&
          other.currency == this.currency &&
          other.writtenAt == this.writtenAt);
}

class HouseholdCurrencyRowsCompanion
    extends UpdateCompanion<HouseholdCurrencyRow> {
  final Value<String> householdId;
  final Value<String> currency;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const HouseholdCurrencyRowsCompanion({
    this.householdId = const Value.absent(),
    this.currency = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HouseholdCurrencyRowsCompanion.insert({
    required String householdId,
    required String currency,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : householdId = Value(householdId),
       currency = Value(currency),
       writtenAt = Value(writtenAt);
  static Insertable<HouseholdCurrencyRow> custom({
    Expression<String>? householdId,
    Expression<String>? currency,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (householdId != null) 'household_id': householdId,
      if (currency != null) 'currency': currency,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HouseholdCurrencyRowsCompanion copyWith({
    Value<String>? householdId,
    Value<String>? currency,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return HouseholdCurrencyRowsCompanion(
      householdId: householdId ?? this.householdId,
      currency: currency ?? this.currency,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HouseholdCurrencyRowsCompanion(')
          ..write('householdId: $householdId, ')
          ..write('currency: $currency, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseRowsTable extends ExpenseRows
    with TableInfo<$ExpenseRowsTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _principalAmountMeta = const VerificationMeta(
    'principalAmount',
  );
  @override
  late final GeneratedColumn<double> principalAmount = GeneratedColumn<double>(
    'principal_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryCustomMeta = const VerificationMeta(
    'categoryCustom',
  );
  @override
  late final GeneratedColumn<bool> categoryCustom = GeneratedColumn<bool>(
    'category_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("category_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _recordedByMeta = const VerificationMeta(
    'recordedBy',
  );
  @override
  late final GeneratedColumn<String> recordedBy = GeneratedColumn<String>(
    'recorded_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    principalAmount,
    currency,
    categoryCode,
    categoryCustom,
    recordedBy,
    occurredAt,
    petId,
    note,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('principal_amount')) {
      context.handle(
        _principalAmountMeta,
        principalAmount.isAcceptableOrUnknown(
          data['principal_amount']!,
          _principalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalAmountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
    }
    if (data.containsKey('category_custom')) {
      context.handle(
        _categoryCustomMeta,
        categoryCustom.isAcceptableOrUnknown(
          data['category_custom']!,
          _categoryCustomMeta,
        ),
      );
    }
    if (data.containsKey('recorded_by')) {
      context.handle(
        _recordedByMeta,
        recordedBy.isAcceptableOrUnknown(data['recorded_by']!, _recordedByMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedByMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      principalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}principal_amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      categoryCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}category_custom'],
      )!,
      recordedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $ExpenseRowsTable createAlias(String alias) {
    return $ExpenseRowsTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final String id;
  final String householdId;
  final double principalAmount;
  final String currency;
  final String categoryCode;
  final bool categoryCustom;
  final String recordedBy;
  final DateTime occurredAt;
  final String? petId;
  final String? note;
  final DateTime writtenAt;
  const ExpenseRow({
    required this.id,
    required this.householdId,
    required this.principalAmount,
    required this.currency,
    required this.categoryCode,
    required this.categoryCustom,
    required this.recordedBy,
    required this.occurredAt,
    this.petId,
    this.note,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['principal_amount'] = Variable<double>(principalAmount);
    map['currency'] = Variable<String>(currency);
    map['category_code'] = Variable<String>(categoryCode);
    map['category_custom'] = Variable<bool>(categoryCustom);
    map['recorded_by'] = Variable<String>(recordedBy);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || petId != null) {
      map['pet_id'] = Variable<String>(petId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  ExpenseRowsCompanion toCompanion(bool nullToAbsent) {
    return ExpenseRowsCompanion(
      id: Value(id),
      householdId: Value(householdId),
      principalAmount: Value(principalAmount),
      currency: Value(currency),
      categoryCode: Value(categoryCode),
      categoryCustom: Value(categoryCustom),
      recordedBy: Value(recordedBy),
      occurredAt: Value(occurredAt),
      petId: petId == null && nullToAbsent
          ? const Value.absent()
          : Value(petId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      writtenAt: Value(writtenAt),
    );
  }

  factory ExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      principalAmount: serializer.fromJson<double>(json['principalAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      categoryCustom: serializer.fromJson<bool>(json['categoryCustom']),
      recordedBy: serializer.fromJson<String>(json['recordedBy']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      petId: serializer.fromJson<String?>(json['petId']),
      note: serializer.fromJson<String?>(json['note']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'principalAmount': serializer.toJson<double>(principalAmount),
      'currency': serializer.toJson<String>(currency),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'categoryCustom': serializer.toJson<bool>(categoryCustom),
      'recordedBy': serializer.toJson<String>(recordedBy),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'petId': serializer.toJson<String?>(petId),
      'note': serializer.toJson<String?>(note),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  ExpenseRow copyWith({
    String? id,
    String? householdId,
    double? principalAmount,
    String? currency,
    String? categoryCode,
    bool? categoryCustom,
    String? recordedBy,
    DateTime? occurredAt,
    Value<String?> petId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? writtenAt,
  }) => ExpenseRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    principalAmount: principalAmount ?? this.principalAmount,
    currency: currency ?? this.currency,
    categoryCode: categoryCode ?? this.categoryCode,
    categoryCustom: categoryCustom ?? this.categoryCustom,
    recordedBy: recordedBy ?? this.recordedBy,
    occurredAt: occurredAt ?? this.occurredAt,
    petId: petId.present ? petId.value : this.petId,
    note: note.present ? note.value : this.note,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  ExpenseRow copyWithCompanion(ExpenseRowsCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      principalAmount: data.principalAmount.present
          ? data.principalAmount.value
          : this.principalAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      categoryCustom: data.categoryCustom.present
          ? data.categoryCustom.value
          : this.categoryCustom,
      recordedBy: data.recordedBy.present
          ? data.recordedBy.value
          : this.recordedBy,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      petId: data.petId.present ? data.petId.value : this.petId,
      note: data.note.present ? data.note.value : this.note,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('principalAmount: $principalAmount, ')
          ..write('currency: $currency, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('categoryCustom: $categoryCustom, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('petId: $petId, ')
          ..write('note: $note, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    principalAmount,
    currency,
    categoryCode,
    categoryCustom,
    recordedBy,
    occurredAt,
    petId,
    note,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.principalAmount == this.principalAmount &&
          other.currency == this.currency &&
          other.categoryCode == this.categoryCode &&
          other.categoryCustom == this.categoryCustom &&
          other.recordedBy == this.recordedBy &&
          other.occurredAt == this.occurredAt &&
          other.petId == this.petId &&
          other.note == this.note &&
          other.writtenAt == this.writtenAt);
}

class ExpenseRowsCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<double> principalAmount;
  final Value<String> currency;
  final Value<String> categoryCode;
  final Value<bool> categoryCustom;
  final Value<String> recordedBy;
  final Value<DateTime> occurredAt;
  final Value<String?> petId;
  final Value<String?> note;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const ExpenseRowsCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.principalAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.categoryCustom = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.petId = const Value.absent(),
    this.note = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseRowsCompanion.insert({
    required String id,
    required String householdId,
    required double principalAmount,
    required String currency,
    required String categoryCode,
    this.categoryCustom = const Value.absent(),
    required String recordedBy,
    required DateTime occurredAt,
    this.petId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       principalAmount = Value(principalAmount),
       currency = Value(currency),
       categoryCode = Value(categoryCode),
       recordedBy = Value(recordedBy),
       occurredAt = Value(occurredAt),
       writtenAt = Value(writtenAt);
  static Insertable<ExpenseRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<double>? principalAmount,
    Expression<String>? currency,
    Expression<String>? categoryCode,
    Expression<bool>? categoryCustom,
    Expression<String>? recordedBy,
    Expression<DateTime>? occurredAt,
    Expression<String>? petId,
    Expression<String>? note,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (principalAmount != null) 'principal_amount': principalAmount,
      if (currency != null) 'currency': currency,
      if (categoryCode != null) 'category_code': categoryCode,
      if (categoryCustom != null) 'category_custom': categoryCustom,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (petId != null) 'pet_id': petId,
      if (note != null) 'note': note,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<double>? principalAmount,
    Value<String>? currency,
    Value<String>? categoryCode,
    Value<bool>? categoryCustom,
    Value<String>? recordedBy,
    Value<DateTime>? occurredAt,
    Value<String?>? petId,
    Value<String?>? note,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return ExpenseRowsCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      principalAmount: principalAmount ?? this.principalAmount,
      currency: currency ?? this.currency,
      categoryCode: categoryCode ?? this.categoryCode,
      categoryCustom: categoryCustom ?? this.categoryCustom,
      recordedBy: recordedBy ?? this.recordedBy,
      occurredAt: occurredAt ?? this.occurredAt,
      petId: petId ?? this.petId,
      note: note ?? this.note,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (principalAmount.present) {
      map['principal_amount'] = Variable<double>(principalAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (categoryCustom.present) {
      map['category_custom'] = Variable<bool>(categoryCustom.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<String>(recordedBy.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRowsCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('principalAmount: $principalAmount, ')
          ..write('currency: $currency, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('categoryCustom: $categoryCustom, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('petId: $petId, ')
          ..write('note: $note, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseShareRowsTable extends ExpenseShareRows
    with TableInfo<$ExpenseShareRowsTable, ExpenseShareRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseShareRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expenseIdMeta = const VerificationMeta(
    'expenseId',
  );
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
    'expense_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _participantIdMeta = const VerificationMeta(
    'participantId',
  );
  @override
  late final GeneratedColumn<String> participantId = GeneratedColumn<String>(
    'participant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expenseId,
    participantId,
    amount,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_share_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseShareRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(
        _expenseIdMeta,
        expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('participant_id')) {
      context.handle(
        _participantIdMeta,
        participantId.isAcceptableOrUnknown(
          data['participant_id']!,
          _participantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_participantIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseShareRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseShareRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_id'],
      )!,
      participantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}participant_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $ExpenseShareRowsTable createAlias(String alias) {
    return $ExpenseShareRowsTable(attachedDatabase, alias);
  }
}

class ExpenseShareRow extends DataClass implements Insertable<ExpenseShareRow> {
  final String id;
  final String expenseId;
  final String participantId;
  final double amount;
  final DateTime writtenAt;
  const ExpenseShareRow({
    required this.id,
    required this.expenseId,
    required this.participantId,
    required this.amount,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expense_id'] = Variable<String>(expenseId);
    map['participant_id'] = Variable<String>(participantId);
    map['amount'] = Variable<double>(amount);
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  ExpenseShareRowsCompanion toCompanion(bool nullToAbsent) {
    return ExpenseShareRowsCompanion(
      id: Value(id),
      expenseId: Value(expenseId),
      participantId: Value(participantId),
      amount: Value(amount),
      writtenAt: Value(writtenAt),
    );
  }

  factory ExpenseShareRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseShareRow(
      id: serializer.fromJson<String>(json['id']),
      expenseId: serializer.fromJson<String>(json['expenseId']),
      participantId: serializer.fromJson<String>(json['participantId']),
      amount: serializer.fromJson<double>(json['amount']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expenseId': serializer.toJson<String>(expenseId),
      'participantId': serializer.toJson<String>(participantId),
      'amount': serializer.toJson<double>(amount),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  ExpenseShareRow copyWith({
    String? id,
    String? expenseId,
    String? participantId,
    double? amount,
    DateTime? writtenAt,
  }) => ExpenseShareRow(
    id: id ?? this.id,
    expenseId: expenseId ?? this.expenseId,
    participantId: participantId ?? this.participantId,
    amount: amount ?? this.amount,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  ExpenseShareRow copyWithCompanion(ExpenseShareRowsCompanion data) {
    return ExpenseShareRow(
      id: data.id.present ? data.id.value : this.id,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      participantId: data.participantId.present
          ? data.participantId.value
          : this.participantId,
      amount: data.amount.present ? data.amount.value : this.amount,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseShareRow(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('participantId: $participantId, ')
          ..write('amount: $amount, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, expenseId, participantId, amount, writtenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseShareRow &&
          other.id == this.id &&
          other.expenseId == this.expenseId &&
          other.participantId == this.participantId &&
          other.amount == this.amount &&
          other.writtenAt == this.writtenAt);
}

class ExpenseShareRowsCompanion extends UpdateCompanion<ExpenseShareRow> {
  final Value<String> id;
  final Value<String> expenseId;
  final Value<String> participantId;
  final Value<double> amount;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const ExpenseShareRowsCompanion({
    this.id = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.participantId = const Value.absent(),
    this.amount = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseShareRowsCompanion.insert({
    required String id,
    required String expenseId,
    required String participantId,
    required double amount,
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expenseId = Value(expenseId),
       participantId = Value(participantId),
       amount = Value(amount),
       writtenAt = Value(writtenAt);
  static Insertable<ExpenseShareRow> custom({
    Expression<String>? id,
    Expression<String>? expenseId,
    Expression<String>? participantId,
    Expression<double>? amount,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expenseId != null) 'expense_id': expenseId,
      if (participantId != null) 'participant_id': participantId,
      if (amount != null) 'amount': amount,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseShareRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? expenseId,
    Value<String>? participantId,
    Value<double>? amount,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return ExpenseShareRowsCompanion(
      id: id ?? this.id,
      expenseId: expenseId ?? this.expenseId,
      participantId: participantId ?? this.participantId,
      amount: amount ?? this.amount,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (participantId.present) {
      map['participant_id'] = Variable<String>(participantId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseShareRowsCompanion(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('participantId: $participantId, ')
          ..write('amount: $amount, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceContactRowsTable extends ServiceContactRows
    with TableInfo<$ServiceContactRowsTable, ServiceContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceContactRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookingUrlMeta = const VerificationMeta(
    'bookingUrl',
  );
  @override
  late final GeneratedColumn<String> bookingUrl = GeneratedColumn<String>(
    'booking_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    householdId,
    name,
    role,
    phone,
    email,
    notes,
    bookingUrl,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_contact_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceContactRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('booking_url')) {
      context.handle(
        _bookingUrlMeta,
        bookingUrl.isAcceptableOrUnknown(data['booking_url']!, _bookingUrlMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceContactRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      bookingUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}booking_url'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $ServiceContactRowsTable createAlias(String alias) {
    return $ServiceContactRowsTable(attachedDatabase, alias);
  }
}

class ServiceContactRow extends DataClass
    implements Insertable<ServiceContactRow> {
  final String id;
  final String householdId;
  final String name;
  final String role;
  final String? phone;
  final String? email;
  final String? notes;
  final String? bookingUrl;
  final DateTime writtenAt;
  const ServiceContactRow({
    required this.id,
    required this.householdId,
    required this.name,
    required this.role,
    this.phone,
    this.email,
    this.notes,
    this.bookingUrl,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || bookingUrl != null) {
      map['booking_url'] = Variable<String>(bookingUrl);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  ServiceContactRowsCompanion toCompanion(bool nullToAbsent) {
    return ServiceContactRowsCompanion(
      id: Value(id),
      householdId: Value(householdId),
      name: Value(name),
      role: Value(role),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      bookingUrl: bookingUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(bookingUrl),
      writtenAt: Value(writtenAt),
    );
  }

  factory ServiceContactRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceContactRow(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      notes: serializer.fromJson<String?>(json['notes']),
      bookingUrl: serializer.fromJson<String?>(json['bookingUrl']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'notes': serializer.toJson<String?>(notes),
      'bookingUrl': serializer.toJson<String?>(bookingUrl),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  ServiceContactRow copyWith({
    String? id,
    String? householdId,
    String? name,
    String? role,
    Value<String?> phone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> bookingUrl = const Value.absent(),
    DateTime? writtenAt,
  }) => ServiceContactRow(
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    name: name ?? this.name,
    role: role ?? this.role,
    phone: phone.present ? phone.value : this.phone,
    email: email.present ? email.value : this.email,
    notes: notes.present ? notes.value : this.notes,
    bookingUrl: bookingUrl.present ? bookingUrl.value : this.bookingUrl,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  ServiceContactRow copyWithCompanion(ServiceContactRowsCompanion data) {
    return ServiceContactRow(
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      notes: data.notes.present ? data.notes.value : this.notes,
      bookingUrl: data.bookingUrl.present
          ? data.bookingUrl.value
          : this.bookingUrl,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceContactRow(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('notes: $notes, ')
          ..write('bookingUrl: $bookingUrl, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    householdId,
    name,
    role,
    phone,
    email,
    notes,
    bookingUrl,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceContactRow &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.name == this.name &&
          other.role == this.role &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.notes == this.notes &&
          other.bookingUrl == this.bookingUrl &&
          other.writtenAt == this.writtenAt);
}

class ServiceContactRowsCompanion extends UpdateCompanion<ServiceContactRow> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> name;
  final Value<String> role;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> notes;
  final Value<String?> bookingUrl;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const ServiceContactRowsCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.notes = const Value.absent(),
    this.bookingUrl = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceContactRowsCompanion.insert({
    required String id,
    required String householdId,
    required String name,
    required String role,
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.notes = const Value.absent(),
    this.bookingUrl = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       householdId = Value(householdId),
       name = Value(name),
       role = Value(role),
       writtenAt = Value(writtenAt);
  static Insertable<ServiceContactRow> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? notes,
    Expression<String>? bookingUrl,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (notes != null) 'notes': notes,
      if (bookingUrl != null) 'booking_url': bookingUrl,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceContactRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? name,
    Value<String>? role,
    Value<String?>? phone,
    Value<String?>? email,
    Value<String?>? notes,
    Value<String?>? bookingUrl,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return ServiceContactRowsCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      notes: notes ?? this.notes,
      bookingUrl: bookingUrl ?? this.bookingUrl,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (bookingUrl.present) {
      map['booking_url'] = Variable<String>(bookingUrl.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceContactRowsCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('notes: $notes, ')
          ..write('bookingUrl: $bookingUrl, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceAppointmentRowsTable extends ServiceAppointmentRows
    with TableInfo<$ServiceAppointmentRowsTable, ServiceAppointmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceAppointmentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactIdMeta = const VerificationMeta(
    'contactId',
  );
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
    'contact_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedByMeta = const VerificationMeta(
    'recordedBy',
  );
  @override
  late final GeneratedColumn<String> recordedBy = GeneratedColumn<String>(
    'recorded_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    contactId,
    householdId,
    at,
    recordedBy,
    petId,
    notes,
    writtenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_appointment_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceAppointmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(
        _contactIdMeta,
        contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contactIdMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('recorded_by')) {
      context.handle(
        _recordedByMeta,
        recordedBy.isAcceptableOrUnknown(data['recorded_by']!, _recordedByMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedByMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceAppointmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceAppointmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contactId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      recordedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
    );
  }

  @override
  $ServiceAppointmentRowsTable createAlias(String alias) {
    return $ServiceAppointmentRowsTable(attachedDatabase, alias);
  }
}

class ServiceAppointmentRow extends DataClass
    implements Insertable<ServiceAppointmentRow> {
  final String id;
  final String contactId;
  final String householdId;
  final DateTime at;
  final String recordedBy;
  final String? petId;
  final String? notes;
  final DateTime writtenAt;
  const ServiceAppointmentRow({
    required this.id,
    required this.contactId,
    required this.householdId,
    required this.at,
    required this.recordedBy,
    this.petId,
    this.notes,
    required this.writtenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contact_id'] = Variable<String>(contactId);
    map['household_id'] = Variable<String>(householdId);
    map['at'] = Variable<DateTime>(at);
    map['recorded_by'] = Variable<String>(recordedBy);
    if (!nullToAbsent || petId != null) {
      map['pet_id'] = Variable<String>(petId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    return map;
  }

  ServiceAppointmentRowsCompanion toCompanion(bool nullToAbsent) {
    return ServiceAppointmentRowsCompanion(
      id: Value(id),
      contactId: Value(contactId),
      householdId: Value(householdId),
      at: Value(at),
      recordedBy: Value(recordedBy),
      petId: petId == null && nullToAbsent
          ? const Value.absent()
          : Value(petId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      writtenAt: Value(writtenAt),
    );
  }

  factory ServiceAppointmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceAppointmentRow(
      id: serializer.fromJson<String>(json['id']),
      contactId: serializer.fromJson<String>(json['contactId']),
      householdId: serializer.fromJson<String>(json['householdId']),
      at: serializer.fromJson<DateTime>(json['at']),
      recordedBy: serializer.fromJson<String>(json['recordedBy']),
      petId: serializer.fromJson<String?>(json['petId']),
      notes: serializer.fromJson<String?>(json['notes']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contactId': serializer.toJson<String>(contactId),
      'householdId': serializer.toJson<String>(householdId),
      'at': serializer.toJson<DateTime>(at),
      'recordedBy': serializer.toJson<String>(recordedBy),
      'petId': serializer.toJson<String?>(petId),
      'notes': serializer.toJson<String?>(notes),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
    };
  }

  ServiceAppointmentRow copyWith({
    String? id,
    String? contactId,
    String? householdId,
    DateTime? at,
    String? recordedBy,
    Value<String?> petId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? writtenAt,
  }) => ServiceAppointmentRow(
    id: id ?? this.id,
    contactId: contactId ?? this.contactId,
    householdId: householdId ?? this.householdId,
    at: at ?? this.at,
    recordedBy: recordedBy ?? this.recordedBy,
    petId: petId.present ? petId.value : this.petId,
    notes: notes.present ? notes.value : this.notes,
    writtenAt: writtenAt ?? this.writtenAt,
  );
  ServiceAppointmentRow copyWithCompanion(
    ServiceAppointmentRowsCompanion data,
  ) {
    return ServiceAppointmentRow(
      id: data.id.present ? data.id.value : this.id,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      at: data.at.present ? data.at.value : this.at,
      recordedBy: data.recordedBy.present
          ? data.recordedBy.value
          : this.recordedBy,
      petId: data.petId.present ? data.petId.value : this.petId,
      notes: data.notes.present ? data.notes.value : this.notes,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceAppointmentRow(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('householdId: $householdId, ')
          ..write('at: $at, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('petId: $petId, ')
          ..write('notes: $notes, ')
          ..write('writtenAt: $writtenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    contactId,
    householdId,
    at,
    recordedBy,
    petId,
    notes,
    writtenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceAppointmentRow &&
          other.id == this.id &&
          other.contactId == this.contactId &&
          other.householdId == this.householdId &&
          other.at == this.at &&
          other.recordedBy == this.recordedBy &&
          other.petId == this.petId &&
          other.notes == this.notes &&
          other.writtenAt == this.writtenAt);
}

class ServiceAppointmentRowsCompanion
    extends UpdateCompanion<ServiceAppointmentRow> {
  final Value<String> id;
  final Value<String> contactId;
  final Value<String> householdId;
  final Value<DateTime> at;
  final Value<String> recordedBy;
  final Value<String?> petId;
  final Value<String?> notes;
  final Value<DateTime> writtenAt;
  final Value<int> rowid;
  const ServiceAppointmentRowsCompanion({
    this.id = const Value.absent(),
    this.contactId = const Value.absent(),
    this.householdId = const Value.absent(),
    this.at = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.petId = const Value.absent(),
    this.notes = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceAppointmentRowsCompanion.insert({
    required String id,
    required String contactId,
    required String householdId,
    required DateTime at,
    required String recordedBy,
    this.petId = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime writtenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contactId = Value(contactId),
       householdId = Value(householdId),
       at = Value(at),
       recordedBy = Value(recordedBy),
       writtenAt = Value(writtenAt);
  static Insertable<ServiceAppointmentRow> custom({
    Expression<String>? id,
    Expression<String>? contactId,
    Expression<String>? householdId,
    Expression<DateTime>? at,
    Expression<String>? recordedBy,
    Expression<String>? petId,
    Expression<String>? notes,
    Expression<DateTime>? writtenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contactId != null) 'contact_id': contactId,
      if (householdId != null) 'household_id': householdId,
      if (at != null) 'at': at,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (petId != null) 'pet_id': petId,
      if (notes != null) 'notes': notes,
      if (writtenAt != null) 'written_at': writtenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceAppointmentRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? contactId,
    Value<String>? householdId,
    Value<DateTime>? at,
    Value<String>? recordedBy,
    Value<String?>? petId,
    Value<String?>? notes,
    Value<DateTime>? writtenAt,
    Value<int>? rowid,
  }) {
    return ServiceAppointmentRowsCompanion(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      householdId: householdId ?? this.householdId,
      at: at ?? this.at,
      recordedBy: recordedBy ?? this.recordedBy,
      petId: petId ?? this.petId,
      notes: notes ?? this.notes,
      writtenAt: writtenAt ?? this.writtenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<String>(recordedBy.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceAppointmentRowsCompanion(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('householdId: $householdId, ')
          ..write('at: $at, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('petId: $petId, ')
          ..write('notes: $notes, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MuruDatabase extends GeneratedDatabase {
  _$MuruDatabase(QueryExecutor e) : super(e);
  $MuruDatabaseManager get managers => $MuruDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $PasswordResetRowsTable passwordResetRows =
      $PasswordResetRowsTable(this);
  late final $HouseholdsTable households = $HouseholdsTable(this);
  late final $ParticipantesTable participantes = $ParticipantesTable(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $InviteRowsTable inviteRows = $InviteRowsTable(this);
  late final $PlanCatalogCacheTable planCatalogCache = $PlanCatalogCacheTable(
    this,
  );
  late final $FeedingScheduleRowsTable feedingScheduleRows =
      $FeedingScheduleRowsTable(this);
  late final $FeedingLogRowsTable feedingLogRows = $FeedingLogRowsTable(this);
  late final $CalendarEventRowsTable calendarEventRows =
      $CalendarEventRowsTable(this);
  late final $MedicationsTable medications = $MedicationsTable(this);
  late final $VaccinesTable vaccines = $VaccinesTable(this);
  late final $LocalDocumentRowsTable localDocumentRows =
      $LocalDocumentRowsTable(this);
  late final $DocumentMetaDeleteRowsTable documentMetaDeleteRows =
      $DocumentMetaDeleteRowsTable(this);
  late final $WeightEntryRowsTable weightEntryRows = $WeightEntryRowsTable(
    this,
  );
  late final $ClinicalNoteRowsTable clinicalNoteRows = $ClinicalNoteRowsTable(
    this,
  );
  late final $LabResultRowsTable labResultRows = $LabResultRowsTable(this);
  late final $TreatmentPlanRowsTable treatmentPlanRows =
      $TreatmentPlanRowsTable(this);
  late final $IncidentRowsTable incidentRows = $IncidentRowsTable(this);
  late final $CareTaskRowsTable careTaskRows = $CareTaskRowsTable(this);
  late final $CareTaskCompletionRowsTable careTaskCompletionRows =
      $CareTaskCompletionRowsTable(this);
  late final $HouseholdCurrencyRowsTable householdCurrencyRows =
      $HouseholdCurrencyRowsTable(this);
  late final $ExpenseRowsTable expenseRows = $ExpenseRowsTable(this);
  late final $ExpenseShareRowsTable expenseShareRows = $ExpenseShareRowsTable(
    this,
  );
  late final $ServiceContactRowsTable serviceContactRows =
      $ServiceContactRowsTable(this);
  late final $ServiceAppointmentRowsTable serviceAppointmentRows =
      $ServiceAppointmentRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    passwordResetRows,
    households,
    participantes,
    pets,
    inviteRows,
    planCatalogCache,
    feedingScheduleRows,
    feedingLogRows,
    calendarEventRows,
    medications,
    vaccines,
    localDocumentRows,
    documentMetaDeleteRows,
    weightEntryRows,
    clinicalNoteRows,
    labResultRows,
    treatmentPlanRows,
    incidentRows,
    careTaskRows,
    careTaskCompletionRows,
    householdCurrencyRows,
    expenseRows,
    expenseShareRows,
    serviceContactRows,
    serviceAppointmentRows,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      required String id,
      required String email,
      Value<String> passwordHash,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<String> id,
      Value<String> email,
      Value<String> passwordHash,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$UsersTableFilterComposer extends Composer<_$MuruDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$MuruDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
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

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$MuruDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$MuruDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$MuruDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                email: email,
                passwordHash: passwordHash,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String email,
                Value<String> passwordHash = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                email: email,
                passwordHash: passwordHash,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$MuruDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$PasswordResetRowsTableCreateCompanionBuilder =
    PasswordResetRowsCompanion Function({
      required String token,
      required String userId,
      required DateTime expiresAt,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$PasswordResetRowsTableUpdateCompanionBuilder =
    PasswordResetRowsCompanion Function({
      Value<String> token,
      Value<String> userId,
      Value<DateTime> expiresAt,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$PasswordResetRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $PasswordResetRowsTable> {
  $$PasswordResetRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PasswordResetRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $PasswordResetRowsTable> {
  $$PasswordResetRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PasswordResetRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $PasswordResetRowsTable> {
  $$PasswordResetRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$PasswordResetRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $PasswordResetRowsTable,
          PasswordResetRow,
          $$PasswordResetRowsTableFilterComposer,
          $$PasswordResetRowsTableOrderingComposer,
          $$PasswordResetRowsTableAnnotationComposer,
          $$PasswordResetRowsTableCreateCompanionBuilder,
          $$PasswordResetRowsTableUpdateCompanionBuilder,
          (
            PasswordResetRow,
            BaseReferences<
              _$MuruDatabase,
              $PasswordResetRowsTable,
              PasswordResetRow
            >,
          ),
          PasswordResetRow,
          PrefetchHooks Function()
        > {
  $$PasswordResetRowsTableTableManager(
    _$MuruDatabase db,
    $PasswordResetRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PasswordResetRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PasswordResetRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PasswordResetRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> token = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PasswordResetRowsCompanion(
                token: token,
                userId: userId,
                expiresAt: expiresAt,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String token,
                required String userId,
                required DateTime expiresAt,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => PasswordResetRowsCompanion.insert(
                token: token,
                userId: userId,
                expiresAt: expiresAt,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PasswordResetRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $PasswordResetRowsTable,
      PasswordResetRow,
      $$PasswordResetRowsTableFilterComposer,
      $$PasswordResetRowsTableOrderingComposer,
      $$PasswordResetRowsTableAnnotationComposer,
      $$PasswordResetRowsTableCreateCompanionBuilder,
      $$PasswordResetRowsTableUpdateCompanionBuilder,
      (
        PasswordResetRow,
        BaseReferences<
          _$MuruDatabase,
          $PasswordResetRowsTable,
          PasswordResetRow
        >,
      ),
      PasswordResetRow,
      PrefetchHooks Function()
    >;
typedef $$HouseholdsTableCreateCompanionBuilder =
    HouseholdsCompanion Function({
      required String id,
      required String ownerUserId,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$HouseholdsTableUpdateCompanionBuilder =
    HouseholdsCompanion Function({
      Value<String> id,
      Value<String> ownerUserId,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$HouseholdsTableFilterComposer
    extends Composer<_$MuruDatabase, $HouseholdsTable> {
  $$HouseholdsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HouseholdsTableOrderingComposer
    extends Composer<_$MuruDatabase, $HouseholdsTable> {
  $$HouseholdsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HouseholdsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $HouseholdsTable> {
  $$HouseholdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$HouseholdsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $HouseholdsTable,
          Household,
          $$HouseholdsTableFilterComposer,
          $$HouseholdsTableOrderingComposer,
          $$HouseholdsTableAnnotationComposer,
          $$HouseholdsTableCreateCompanionBuilder,
          $$HouseholdsTableUpdateCompanionBuilder,
          (
            Household,
            BaseReferences<_$MuruDatabase, $HouseholdsTable, Household>,
          ),
          Household,
          PrefetchHooks Function()
        > {
  $$HouseholdsTableTableManager(_$MuruDatabase db, $HouseholdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HouseholdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HouseholdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HouseholdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HouseholdsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerUserId,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => HouseholdsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HouseholdsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $HouseholdsTable,
      Household,
      $$HouseholdsTableFilterComposer,
      $$HouseholdsTableOrderingComposer,
      $$HouseholdsTableAnnotationComposer,
      $$HouseholdsTableCreateCompanionBuilder,
      $$HouseholdsTableUpdateCompanionBuilder,
      (Household, BaseReferences<_$MuruDatabase, $HouseholdsTable, Household>),
      Household,
      PrefetchHooks Function()
    >;
typedef $$ParticipantesTableCreateCompanionBuilder =
    ParticipantesCompanion Function({
      required String id,
      required String householdId,
      required String userId,
      required String role,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$ParticipantesTableUpdateCompanionBuilder =
    ParticipantesCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<String> userId,
      Value<String> role,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$ParticipantesTableFilterComposer
    extends Composer<_$MuruDatabase, $ParticipantesTable> {
  $$ParticipantesTableFilterComposer({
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

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParticipantesTableOrderingComposer
    extends Composer<_$MuruDatabase, $ParticipantesTable> {
  $$ParticipantesTableOrderingComposer({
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

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParticipantesTableAnnotationComposer
    extends Composer<_$MuruDatabase, $ParticipantesTable> {
  $$ParticipantesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$ParticipantesTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $ParticipantesTable,
          Participante,
          $$ParticipantesTableFilterComposer,
          $$ParticipantesTableOrderingComposer,
          $$ParticipantesTableAnnotationComposer,
          $$ParticipantesTableCreateCompanionBuilder,
          $$ParticipantesTableUpdateCompanionBuilder,
          (
            Participante,
            BaseReferences<_$MuruDatabase, $ParticipantesTable, Participante>,
          ),
          Participante,
          PrefetchHooks Function()
        > {
  $$ParticipantesTableTableManager(_$MuruDatabase db, $ParticipantesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParticipantesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParticipantesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParticipantesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParticipantesCompanion(
                id: id,
                householdId: householdId,
                userId: userId,
                role: role,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String userId,
                required String role,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => ParticipantesCompanion.insert(
                id: id,
                householdId: householdId,
                userId: userId,
                role: role,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParticipantesTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $ParticipantesTable,
      Participante,
      $$ParticipantesTableFilterComposer,
      $$ParticipantesTableOrderingComposer,
      $$ParticipantesTableAnnotationComposer,
      $$ParticipantesTableCreateCompanionBuilder,
      $$ParticipantesTableUpdateCompanionBuilder,
      (
        Participante,
        BaseReferences<_$MuruDatabase, $ParticipantesTable, Participante>,
      ),
      Participante,
      PrefetchHooks Function()
    >;
typedef $$PetsTableCreateCompanionBuilder =
    PetsCompanion Function({
      required String id,
      required String householdId,
      required String species,
      required String name,
      Value<String> physique,
      Value<String> ageLabel,
      Value<String> personality,
      Value<String> likes,
      Value<String> fears,
      Value<String> treatsToysFood,
      Value<String> careInstructions,
      Value<String> medicalNotes,
      Value<String> photoPath,
      Value<bool> archived,
      Value<String> preferredWeightUnit,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$PetsTableUpdateCompanionBuilder =
    PetsCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<String> species,
      Value<String> name,
      Value<String> physique,
      Value<String> ageLabel,
      Value<String> personality,
      Value<String> likes,
      Value<String> fears,
      Value<String> treatsToysFood,
      Value<String> careInstructions,
      Value<String> medicalNotes,
      Value<String> photoPath,
      Value<bool> archived,
      Value<String> preferredWeightUnit,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$PetsTableFilterComposer extends Composer<_$MuruDatabase, $PetsTable> {
  $$PetsTableFilterComposer({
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

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get physique => $composableBuilder(
    column: $table.physique,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ageLabel => $composableBuilder(
    column: $table.ageLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get likes => $composableBuilder(
    column: $table.likes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fears => $composableBuilder(
    column: $table.fears,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get treatsToysFood => $composableBuilder(
    column: $table.treatsToysFood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get careInstructions => $composableBuilder(
    column: $table.careInstructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicalNotes => $composableBuilder(
    column: $table.medicalNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredWeightUnit => $composableBuilder(
    column: $table.preferredWeightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PetsTableOrderingComposer extends Composer<_$MuruDatabase, $PetsTable> {
  $$PetsTableOrderingComposer({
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

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get physique => $composableBuilder(
    column: $table.physique,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageLabel => $composableBuilder(
    column: $table.ageLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get likes => $composableBuilder(
    column: $table.likes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fears => $composableBuilder(
    column: $table.fears,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get treatsToysFood => $composableBuilder(
    column: $table.treatsToysFood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get careInstructions => $composableBuilder(
    column: $table.careInstructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicalNotes => $composableBuilder(
    column: $table.medicalNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredWeightUnit => $composableBuilder(
    column: $table.preferredWeightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PetsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $PetsTable> {
  $$PetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get physique =>
      $composableBuilder(column: $table.physique, builder: (column) => column);

  GeneratedColumn<String> get ageLabel =>
      $composableBuilder(column: $table.ageLabel, builder: (column) => column);

  GeneratedColumn<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get likes =>
      $composableBuilder(column: $table.likes, builder: (column) => column);

  GeneratedColumn<String> get fears =>
      $composableBuilder(column: $table.fears, builder: (column) => column);

  GeneratedColumn<String> get treatsToysFood => $composableBuilder(
    column: $table.treatsToysFood,
    builder: (column) => column,
  );

  GeneratedColumn<String> get careInstructions => $composableBuilder(
    column: $table.careInstructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get medicalNotes => $composableBuilder(
    column: $table.medicalNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<String> get preferredWeightUnit => $composableBuilder(
    column: $table.preferredWeightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$PetsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $PetsTable,
          Pet,
          $$PetsTableFilterComposer,
          $$PetsTableOrderingComposer,
          $$PetsTableAnnotationComposer,
          $$PetsTableCreateCompanionBuilder,
          $$PetsTableUpdateCompanionBuilder,
          (Pet, BaseReferences<_$MuruDatabase, $PetsTable, Pet>),
          Pet,
          PrefetchHooks Function()
        > {
  $$PetsTableTableManager(_$MuruDatabase db, $PetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> species = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> physique = const Value.absent(),
                Value<String> ageLabel = const Value.absent(),
                Value<String> personality = const Value.absent(),
                Value<String> likes = const Value.absent(),
                Value<String> fears = const Value.absent(),
                Value<String> treatsToysFood = const Value.absent(),
                Value<String> careInstructions = const Value.absent(),
                Value<String> medicalNotes = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String> preferredWeightUnit = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetsCompanion(
                id: id,
                householdId: householdId,
                species: species,
                name: name,
                physique: physique,
                ageLabel: ageLabel,
                personality: personality,
                likes: likes,
                fears: fears,
                treatsToysFood: treatsToysFood,
                careInstructions: careInstructions,
                medicalNotes: medicalNotes,
                photoPath: photoPath,
                archived: archived,
                preferredWeightUnit: preferredWeightUnit,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String species,
                required String name,
                Value<String> physique = const Value.absent(),
                Value<String> ageLabel = const Value.absent(),
                Value<String> personality = const Value.absent(),
                Value<String> likes = const Value.absent(),
                Value<String> fears = const Value.absent(),
                Value<String> treatsToysFood = const Value.absent(),
                Value<String> careInstructions = const Value.absent(),
                Value<String> medicalNotes = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String> preferredWeightUnit = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => PetsCompanion.insert(
                id: id,
                householdId: householdId,
                species: species,
                name: name,
                physique: physique,
                ageLabel: ageLabel,
                personality: personality,
                likes: likes,
                fears: fears,
                treatsToysFood: treatsToysFood,
                careInstructions: careInstructions,
                medicalNotes: medicalNotes,
                photoPath: photoPath,
                archived: archived,
                preferredWeightUnit: preferredWeightUnit,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PetsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $PetsTable,
      Pet,
      $$PetsTableFilterComposer,
      $$PetsTableOrderingComposer,
      $$PetsTableAnnotationComposer,
      $$PetsTableCreateCompanionBuilder,
      $$PetsTableUpdateCompanionBuilder,
      (Pet, BaseReferences<_$MuruDatabase, $PetsTable, Pet>),
      Pet,
      PrefetchHooks Function()
    >;
typedef $$InviteRowsTableCreateCompanionBuilder =
    InviteRowsCompanion Function({
      required String id,
      required String householdId,
      required String code,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$InviteRowsTableUpdateCompanionBuilder =
    InviteRowsCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<String> code,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$InviteRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $InviteRowsTable> {
  $$InviteRowsTableFilterComposer({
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

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InviteRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $InviteRowsTable> {
  $$InviteRowsTableOrderingComposer({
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

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InviteRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $InviteRowsTable> {
  $$InviteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$InviteRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $InviteRowsTable,
          InviteRow,
          $$InviteRowsTableFilterComposer,
          $$InviteRowsTableOrderingComposer,
          $$InviteRowsTableAnnotationComposer,
          $$InviteRowsTableCreateCompanionBuilder,
          $$InviteRowsTableUpdateCompanionBuilder,
          (
            InviteRow,
            BaseReferences<_$MuruDatabase, $InviteRowsTable, InviteRow>,
          ),
          InviteRow,
          PrefetchHooks Function()
        > {
  $$InviteRowsTableTableManager(_$MuruDatabase db, $InviteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InviteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InviteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InviteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InviteRowsCompanion(
                id: id,
                householdId: householdId,
                code: code,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String code,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => InviteRowsCompanion.insert(
                id: id,
                householdId: householdId,
                code: code,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InviteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $InviteRowsTable,
      InviteRow,
      $$InviteRowsTableFilterComposer,
      $$InviteRowsTableOrderingComposer,
      $$InviteRowsTableAnnotationComposer,
      $$InviteRowsTableCreateCompanionBuilder,
      $$InviteRowsTableUpdateCompanionBuilder,
      (InviteRow, BaseReferences<_$MuruDatabase, $InviteRowsTable, InviteRow>),
      InviteRow,
      PrefetchHooks Function()
    >;
typedef $$PlanCatalogCacheTableCreateCompanionBuilder =
    PlanCatalogCacheCompanion Function({
      required String tier,
      required int maxSeats,
      Value<int> maxLocalDocumentBytes,
      Value<int> maxPets,
      Value<String> featuresJson,
      Value<int> maxFileSizeBytes,
      Value<int> uploadPaceFiles,
      Value<int> uploadPaceWindowMinutes,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$PlanCatalogCacheTableUpdateCompanionBuilder =
    PlanCatalogCacheCompanion Function({
      Value<String> tier,
      Value<int> maxSeats,
      Value<int> maxLocalDocumentBytes,
      Value<int> maxPets,
      Value<String> featuresJson,
      Value<int> maxFileSizeBytes,
      Value<int> uploadPaceFiles,
      Value<int> uploadPaceWindowMinutes,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$PlanCatalogCacheTableFilterComposer
    extends Composer<_$MuruDatabase, $PlanCatalogCacheTable> {
  $$PlanCatalogCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxSeats => $composableBuilder(
    column: $table.maxSeats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxLocalDocumentBytes => $composableBuilder(
    column: $table.maxLocalDocumentBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxPets => $composableBuilder(
    column: $table.maxPets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get featuresJson => $composableBuilder(
    column: $table.featuresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxFileSizeBytes => $composableBuilder(
    column: $table.maxFileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uploadPaceFiles => $composableBuilder(
    column: $table.uploadPaceFiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uploadPaceWindowMinutes => $composableBuilder(
    column: $table.uploadPaceWindowMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanCatalogCacheTableOrderingComposer
    extends Composer<_$MuruDatabase, $PlanCatalogCacheTable> {
  $$PlanCatalogCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxSeats => $composableBuilder(
    column: $table.maxSeats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxLocalDocumentBytes => $composableBuilder(
    column: $table.maxLocalDocumentBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxPets => $composableBuilder(
    column: $table.maxPets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get featuresJson => $composableBuilder(
    column: $table.featuresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxFileSizeBytes => $composableBuilder(
    column: $table.maxFileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uploadPaceFiles => $composableBuilder(
    column: $table.uploadPaceFiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uploadPaceWindowMinutes => $composableBuilder(
    column: $table.uploadPaceWindowMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanCatalogCacheTableAnnotationComposer
    extends Composer<_$MuruDatabase, $PlanCatalogCacheTable> {
  $$PlanCatalogCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<int> get maxSeats =>
      $composableBuilder(column: $table.maxSeats, builder: (column) => column);

  GeneratedColumn<int> get maxLocalDocumentBytes => $composableBuilder(
    column: $table.maxLocalDocumentBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxPets =>
      $composableBuilder(column: $table.maxPets, builder: (column) => column);

  GeneratedColumn<String> get featuresJson => $composableBuilder(
    column: $table.featuresJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxFileSizeBytes => $composableBuilder(
    column: $table.maxFileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uploadPaceFiles => $composableBuilder(
    column: $table.uploadPaceFiles,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uploadPaceWindowMinutes => $composableBuilder(
    column: $table.uploadPaceWindowMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$PlanCatalogCacheTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $PlanCatalogCacheTable,
          PlanCatalogCacheData,
          $$PlanCatalogCacheTableFilterComposer,
          $$PlanCatalogCacheTableOrderingComposer,
          $$PlanCatalogCacheTableAnnotationComposer,
          $$PlanCatalogCacheTableCreateCompanionBuilder,
          $$PlanCatalogCacheTableUpdateCompanionBuilder,
          (
            PlanCatalogCacheData,
            BaseReferences<
              _$MuruDatabase,
              $PlanCatalogCacheTable,
              PlanCatalogCacheData
            >,
          ),
          PlanCatalogCacheData,
          PrefetchHooks Function()
        > {
  $$PlanCatalogCacheTableTableManager(
    _$MuruDatabase db,
    $PlanCatalogCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanCatalogCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanCatalogCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanCatalogCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tier = const Value.absent(),
                Value<int> maxSeats = const Value.absent(),
                Value<int> maxLocalDocumentBytes = const Value.absent(),
                Value<int> maxPets = const Value.absent(),
                Value<String> featuresJson = const Value.absent(),
                Value<int> maxFileSizeBytes = const Value.absent(),
                Value<int> uploadPaceFiles = const Value.absent(),
                Value<int> uploadPaceWindowMinutes = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanCatalogCacheCompanion(
                tier: tier,
                maxSeats: maxSeats,
                maxLocalDocumentBytes: maxLocalDocumentBytes,
                maxPets: maxPets,
                featuresJson: featuresJson,
                maxFileSizeBytes: maxFileSizeBytes,
                uploadPaceFiles: uploadPaceFiles,
                uploadPaceWindowMinutes: uploadPaceWindowMinutes,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tier,
                required int maxSeats,
                Value<int> maxLocalDocumentBytes = const Value.absent(),
                Value<int> maxPets = const Value.absent(),
                Value<String> featuresJson = const Value.absent(),
                Value<int> maxFileSizeBytes = const Value.absent(),
                Value<int> uploadPaceFiles = const Value.absent(),
                Value<int> uploadPaceWindowMinutes = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanCatalogCacheCompanion.insert(
                tier: tier,
                maxSeats: maxSeats,
                maxLocalDocumentBytes: maxLocalDocumentBytes,
                maxPets: maxPets,
                featuresJson: featuresJson,
                maxFileSizeBytes: maxFileSizeBytes,
                uploadPaceFiles: uploadPaceFiles,
                uploadPaceWindowMinutes: uploadPaceWindowMinutes,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanCatalogCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $PlanCatalogCacheTable,
      PlanCatalogCacheData,
      $$PlanCatalogCacheTableFilterComposer,
      $$PlanCatalogCacheTableOrderingComposer,
      $$PlanCatalogCacheTableAnnotationComposer,
      $$PlanCatalogCacheTableCreateCompanionBuilder,
      $$PlanCatalogCacheTableUpdateCompanionBuilder,
      (
        PlanCatalogCacheData,
        BaseReferences<
          _$MuruDatabase,
          $PlanCatalogCacheTable,
          PlanCatalogCacheData
        >,
      ),
      PlanCatalogCacheData,
      PrefetchHooks Function()
    >;
typedef $$FeedingScheduleRowsTableCreateCompanionBuilder =
    FeedingScheduleRowsCompanion Function({
      required String id,
      required String petId,
      required String label,
      required double portionValue,
      required String portionUnit,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$FeedingScheduleRowsTableUpdateCompanionBuilder =
    FeedingScheduleRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> label,
      Value<double> portionValue,
      Value<String> portionUnit,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$FeedingScheduleRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $FeedingScheduleRowsTable> {
  $$FeedingScheduleRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get portionValue => $composableBuilder(
    column: $table.portionValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get portionUnit => $composableBuilder(
    column: $table.portionUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedingScheduleRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $FeedingScheduleRowsTable> {
  $$FeedingScheduleRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get portionValue => $composableBuilder(
    column: $table.portionValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portionUnit => $composableBuilder(
    column: $table.portionUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedingScheduleRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $FeedingScheduleRowsTable> {
  $$FeedingScheduleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<double> get portionValue => $composableBuilder(
    column: $table.portionValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get portionUnit => $composableBuilder(
    column: $table.portionUnit,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$FeedingScheduleRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $FeedingScheduleRowsTable,
          FeedingScheduleRow,
          $$FeedingScheduleRowsTableFilterComposer,
          $$FeedingScheduleRowsTableOrderingComposer,
          $$FeedingScheduleRowsTableAnnotationComposer,
          $$FeedingScheduleRowsTableCreateCompanionBuilder,
          $$FeedingScheduleRowsTableUpdateCompanionBuilder,
          (
            FeedingScheduleRow,
            BaseReferences<
              _$MuruDatabase,
              $FeedingScheduleRowsTable,
              FeedingScheduleRow
            >,
          ),
          FeedingScheduleRow,
          PrefetchHooks Function()
        > {
  $$FeedingScheduleRowsTableTableManager(
    _$MuruDatabase db,
    $FeedingScheduleRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedingScheduleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedingScheduleRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FeedingScheduleRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<double> portionValue = const Value.absent(),
                Value<String> portionUnit = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedingScheduleRowsCompanion(
                id: id,
                petId: petId,
                label: label,
                portionValue: portionValue,
                portionUnit: portionUnit,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String label,
                required double portionValue,
                required String portionUnit,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => FeedingScheduleRowsCompanion.insert(
                id: id,
                petId: petId,
                label: label,
                portionValue: portionValue,
                portionUnit: portionUnit,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedingScheduleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $FeedingScheduleRowsTable,
      FeedingScheduleRow,
      $$FeedingScheduleRowsTableFilterComposer,
      $$FeedingScheduleRowsTableOrderingComposer,
      $$FeedingScheduleRowsTableAnnotationComposer,
      $$FeedingScheduleRowsTableCreateCompanionBuilder,
      $$FeedingScheduleRowsTableUpdateCompanionBuilder,
      (
        FeedingScheduleRow,
        BaseReferences<
          _$MuruDatabase,
          $FeedingScheduleRowsTable,
          FeedingScheduleRow
        >,
      ),
      FeedingScheduleRow,
      PrefetchHooks Function()
    >;
typedef $$FeedingLogRowsTableCreateCompanionBuilder =
    FeedingLogRowsCompanion Function({
      required String id,
      required String scheduleId,
      required String petId,
      required String outcome,
      required String completedBy,
      Value<String?> note,
      required DateTime at,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$FeedingLogRowsTableUpdateCompanionBuilder =
    FeedingLogRowsCompanion Function({
      Value<String> id,
      Value<String> scheduleId,
      Value<String> petId,
      Value<String> outcome,
      Value<String> completedBy,
      Value<String?> note,
      Value<DateTime> at,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$FeedingLogRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $FeedingLogRowsTable> {
  $$FeedingLogRowsTableFilterComposer({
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

  ColumnFilters<String> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedBy => $composableBuilder(
    column: $table.completedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedingLogRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $FeedingLogRowsTable> {
  $$FeedingLogRowsTableOrderingComposer({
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

  ColumnOrderings<String> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedBy => $composableBuilder(
    column: $table.completedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedingLogRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $FeedingLogRowsTable> {
  $$FeedingLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get completedBy => $composableBuilder(
    column: $table.completedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$FeedingLogRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $FeedingLogRowsTable,
          FeedingLogRow,
          $$FeedingLogRowsTableFilterComposer,
          $$FeedingLogRowsTableOrderingComposer,
          $$FeedingLogRowsTableAnnotationComposer,
          $$FeedingLogRowsTableCreateCompanionBuilder,
          $$FeedingLogRowsTableUpdateCompanionBuilder,
          (
            FeedingLogRow,
            BaseReferences<_$MuruDatabase, $FeedingLogRowsTable, FeedingLogRow>,
          ),
          FeedingLogRow,
          PrefetchHooks Function()
        > {
  $$FeedingLogRowsTableTableManager(
    _$MuruDatabase db,
    $FeedingLogRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedingLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedingLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedingLogRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scheduleId = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<String> completedBy = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedingLogRowsCompanion(
                id: id,
                scheduleId: scheduleId,
                petId: petId,
                outcome: outcome,
                completedBy: completedBy,
                note: note,
                at: at,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scheduleId,
                required String petId,
                required String outcome,
                required String completedBy,
                Value<String?> note = const Value.absent(),
                required DateTime at,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => FeedingLogRowsCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                petId: petId,
                outcome: outcome,
                completedBy: completedBy,
                note: note,
                at: at,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedingLogRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $FeedingLogRowsTable,
      FeedingLogRow,
      $$FeedingLogRowsTableFilterComposer,
      $$FeedingLogRowsTableOrderingComposer,
      $$FeedingLogRowsTableAnnotationComposer,
      $$FeedingLogRowsTableCreateCompanionBuilder,
      $$FeedingLogRowsTableUpdateCompanionBuilder,
      (
        FeedingLogRow,
        BaseReferences<_$MuruDatabase, $FeedingLogRowsTable, FeedingLogRow>,
      ),
      FeedingLogRow,
      PrefetchHooks Function()
    >;
typedef $$CalendarEventRowsTableCreateCompanionBuilder =
    CalendarEventRowsCompanion Function({
      required String id,
      required String householdId,
      Value<String?> petId,
      required String kind,
      required String title,
      required DateTime startsAt,
      required String status,
      Value<String?> linkedMedicationId,
      Value<String?> linkedTreatmentPlanId,
      Value<String?> externalGoogleId,
      Value<String?> externalAppleId,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$CalendarEventRowsTableUpdateCompanionBuilder =
    CalendarEventRowsCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<String?> petId,
      Value<String> kind,
      Value<String> title,
      Value<DateTime> startsAt,
      Value<String> status,
      Value<String?> linkedMedicationId,
      Value<String?> linkedTreatmentPlanId,
      Value<String?> externalGoogleId,
      Value<String?> externalAppleId,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$CalendarEventRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $CalendarEventRowsTable> {
  $$CalendarEventRowsTableFilterComposer({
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

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedMedicationId => $composableBuilder(
    column: $table.linkedMedicationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedTreatmentPlanId => $composableBuilder(
    column: $table.linkedTreatmentPlanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalGoogleId => $composableBuilder(
    column: $table.externalGoogleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalAppleId => $composableBuilder(
    column: $table.externalAppleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalendarEventRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $CalendarEventRowsTable> {
  $$CalendarEventRowsTableOrderingComposer({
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

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedMedicationId => $composableBuilder(
    column: $table.linkedMedicationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedTreatmentPlanId => $composableBuilder(
    column: $table.linkedTreatmentPlanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalGoogleId => $composableBuilder(
    column: $table.externalGoogleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalAppleId => $composableBuilder(
    column: $table.externalAppleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarEventRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $CalendarEventRowsTable> {
  $$CalendarEventRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get linkedMedicationId => $composableBuilder(
    column: $table.linkedMedicationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedTreatmentPlanId => $composableBuilder(
    column: $table.linkedTreatmentPlanId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalGoogleId => $composableBuilder(
    column: $table.externalGoogleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalAppleId => $composableBuilder(
    column: $table.externalAppleId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$CalendarEventRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $CalendarEventRowsTable,
          CalendarEventRow,
          $$CalendarEventRowsTableFilterComposer,
          $$CalendarEventRowsTableOrderingComposer,
          $$CalendarEventRowsTableAnnotationComposer,
          $$CalendarEventRowsTableCreateCompanionBuilder,
          $$CalendarEventRowsTableUpdateCompanionBuilder,
          (
            CalendarEventRow,
            BaseReferences<
              _$MuruDatabase,
              $CalendarEventRowsTable,
              CalendarEventRow
            >,
          ),
          CalendarEventRow,
          PrefetchHooks Function()
        > {
  $$CalendarEventRowsTableTableManager(
    _$MuruDatabase db,
    $CalendarEventRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarEventRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarEventRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarEventRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String?> petId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> linkedMedicationId = const Value.absent(),
                Value<String?> linkedTreatmentPlanId = const Value.absent(),
                Value<String?> externalGoogleId = const Value.absent(),
                Value<String?> externalAppleId = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarEventRowsCompanion(
                id: id,
                householdId: householdId,
                petId: petId,
                kind: kind,
                title: title,
                startsAt: startsAt,
                status: status,
                linkedMedicationId: linkedMedicationId,
                linkedTreatmentPlanId: linkedTreatmentPlanId,
                externalGoogleId: externalGoogleId,
                externalAppleId: externalAppleId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                Value<String?> petId = const Value.absent(),
                required String kind,
                required String title,
                required DateTime startsAt,
                required String status,
                Value<String?> linkedMedicationId = const Value.absent(),
                Value<String?> linkedTreatmentPlanId = const Value.absent(),
                Value<String?> externalGoogleId = const Value.absent(),
                Value<String?> externalAppleId = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => CalendarEventRowsCompanion.insert(
                id: id,
                householdId: householdId,
                petId: petId,
                kind: kind,
                title: title,
                startsAt: startsAt,
                status: status,
                linkedMedicationId: linkedMedicationId,
                linkedTreatmentPlanId: linkedTreatmentPlanId,
                externalGoogleId: externalGoogleId,
                externalAppleId: externalAppleId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarEventRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $CalendarEventRowsTable,
      CalendarEventRow,
      $$CalendarEventRowsTableFilterComposer,
      $$CalendarEventRowsTableOrderingComposer,
      $$CalendarEventRowsTableAnnotationComposer,
      $$CalendarEventRowsTableCreateCompanionBuilder,
      $$CalendarEventRowsTableUpdateCompanionBuilder,
      (
        CalendarEventRow,
        BaseReferences<
          _$MuruDatabase,
          $CalendarEventRowsTable,
          CalendarEventRow
        >,
      ),
      CalendarEventRow,
      PrefetchHooks Function()
    >;
typedef $$MedicationsTableCreateCompanionBuilder =
    MedicationsCompanion Function({
      required String id,
      required String petId,
      required String name,
      required String doseText,
      Value<String> status,
      Value<DateTime?> startedAt,
      Value<DateTime?> endedAt,
      Value<String?> note,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$MedicationsTableUpdateCompanionBuilder =
    MedicationsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> name,
      Value<String> doseText,
      Value<String> status,
      Value<DateTime?> startedAt,
      Value<DateTime?> endedAt,
      Value<String?> note,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$MedicationsTableFilterComposer
    extends Composer<_$MuruDatabase, $MedicationsTable> {
  $$MedicationsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseText => $composableBuilder(
    column: $table.doseText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicationsTableOrderingComposer
    extends Composer<_$MuruDatabase, $MedicationsTable> {
  $$MedicationsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseText => $composableBuilder(
    column: $table.doseText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicationsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $MedicationsTable> {
  $$MedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get doseText =>
      $composableBuilder(column: $table.doseText, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$MedicationsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $MedicationsTable,
          Medication,
          $$MedicationsTableFilterComposer,
          $$MedicationsTableOrderingComposer,
          $$MedicationsTableAnnotationComposer,
          $$MedicationsTableCreateCompanionBuilder,
          $$MedicationsTableUpdateCompanionBuilder,
          (
            Medication,
            BaseReferences<_$MuruDatabase, $MedicationsTable, Medication>,
          ),
          Medication,
          PrefetchHooks Function()
        > {
  $$MedicationsTableTableManager(_$MuruDatabase db, $MedicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> doseText = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationsCompanion(
                id: id,
                petId: petId,
                name: name,
                doseText: doseText,
                status: status,
                startedAt: startedAt,
                endedAt: endedAt,
                note: note,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String name,
                required String doseText,
                Value<String> status = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => MedicationsCompanion.insert(
                id: id,
                petId: petId,
                name: name,
                doseText: doseText,
                status: status,
                startedAt: startedAt,
                endedAt: endedAt,
                note: note,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $MedicationsTable,
      Medication,
      $$MedicationsTableFilterComposer,
      $$MedicationsTableOrderingComposer,
      $$MedicationsTableAnnotationComposer,
      $$MedicationsTableCreateCompanionBuilder,
      $$MedicationsTableUpdateCompanionBuilder,
      (
        Medication,
        BaseReferences<_$MuruDatabase, $MedicationsTable, Medication>,
      ),
      Medication,
      PrefetchHooks Function()
    >;
typedef $$VaccinesTableCreateCompanionBuilder =
    VaccinesCompanion Function({
      required String id,
      required String petId,
      required String name,
      required DateTime dueAt,
      Value<String> status,
      Value<DateTime?> appliedAt,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$VaccinesTableUpdateCompanionBuilder =
    VaccinesCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> name,
      Value<DateTime> dueAt,
      Value<String> status,
      Value<DateTime?> appliedAt,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$VaccinesTableFilterComposer
    extends Composer<_$MuruDatabase, $VaccinesTable> {
  $$VaccinesTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaccinesTableOrderingComposer
    extends Composer<_$MuruDatabase, $VaccinesTable> {
  $$VaccinesTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaccinesTableAnnotationComposer
    extends Composer<_$MuruDatabase, $VaccinesTable> {
  $$VaccinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get appliedAt =>
      $composableBuilder(column: $table.appliedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$VaccinesTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $VaccinesTable,
          Vaccine,
          $$VaccinesTableFilterComposer,
          $$VaccinesTableOrderingComposer,
          $$VaccinesTableAnnotationComposer,
          $$VaccinesTableCreateCompanionBuilder,
          $$VaccinesTableUpdateCompanionBuilder,
          (Vaccine, BaseReferences<_$MuruDatabase, $VaccinesTable, Vaccine>),
          Vaccine,
          PrefetchHooks Function()
        > {
  $$VaccinesTableTableManager(_$MuruDatabase db, $VaccinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaccinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaccinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaccinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> appliedAt = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaccinesCompanion(
                id: id,
                petId: petId,
                name: name,
                dueAt: dueAt,
                status: status,
                appliedAt: appliedAt,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String name,
                required DateTime dueAt,
                Value<String> status = const Value.absent(),
                Value<DateTime?> appliedAt = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => VaccinesCompanion.insert(
                id: id,
                petId: petId,
                name: name,
                dueAt: dueAt,
                status: status,
                appliedAt: appliedAt,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaccinesTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $VaccinesTable,
      Vaccine,
      $$VaccinesTableFilterComposer,
      $$VaccinesTableOrderingComposer,
      $$VaccinesTableAnnotationComposer,
      $$VaccinesTableCreateCompanionBuilder,
      $$VaccinesTableUpdateCompanionBuilder,
      (Vaccine, BaseReferences<_$MuruDatabase, $VaccinesTable, Vaccine>),
      Vaccine,
      PrefetchHooks Function()
    >;
typedef $$LocalDocumentRowsTableCreateCompanionBuilder =
    LocalDocumentRowsCompanion Function({
      required String id,
      required String petId,
      required String mimeType,
      required String path,
      required int sizeBytes,
      required String kind,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$LocalDocumentRowsTableUpdateCompanionBuilder =
    LocalDocumentRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> mimeType,
      Value<String> path,
      Value<int> sizeBytes,
      Value<String> kind,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$LocalDocumentRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $LocalDocumentRowsTable> {
  $$LocalDocumentRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDocumentRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $LocalDocumentRowsTable> {
  $$LocalDocumentRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDocumentRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $LocalDocumentRowsTable> {
  $$LocalDocumentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$LocalDocumentRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $LocalDocumentRowsTable,
          LocalDocumentRow,
          $$LocalDocumentRowsTableFilterComposer,
          $$LocalDocumentRowsTableOrderingComposer,
          $$LocalDocumentRowsTableAnnotationComposer,
          $$LocalDocumentRowsTableCreateCompanionBuilder,
          $$LocalDocumentRowsTableUpdateCompanionBuilder,
          (
            LocalDocumentRow,
            BaseReferences<
              _$MuruDatabase,
              $LocalDocumentRowsTable,
              LocalDocumentRow
            >,
          ),
          LocalDocumentRow,
          PrefetchHooks Function()
        > {
  $$LocalDocumentRowsTableTableManager(
    _$MuruDatabase db,
    $LocalDocumentRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDocumentRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDocumentRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDocumentRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDocumentRowsCompanion(
                id: id,
                petId: petId,
                mimeType: mimeType,
                path: path,
                sizeBytes: sizeBytes,
                kind: kind,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String mimeType,
                required String path,
                required int sizeBytes,
                required String kind,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalDocumentRowsCompanion.insert(
                id: id,
                petId: petId,
                mimeType: mimeType,
                path: path,
                sizeBytes: sizeBytes,
                kind: kind,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDocumentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $LocalDocumentRowsTable,
      LocalDocumentRow,
      $$LocalDocumentRowsTableFilterComposer,
      $$LocalDocumentRowsTableOrderingComposer,
      $$LocalDocumentRowsTableAnnotationComposer,
      $$LocalDocumentRowsTableCreateCompanionBuilder,
      $$LocalDocumentRowsTableUpdateCompanionBuilder,
      (
        LocalDocumentRow,
        BaseReferences<
          _$MuruDatabase,
          $LocalDocumentRowsTable,
          LocalDocumentRow
        >,
      ),
      LocalDocumentRow,
      PrefetchHooks Function()
    >;
typedef $$DocumentMetaDeleteRowsTableCreateCompanionBuilder =
    DocumentMetaDeleteRowsCompanion Function({
      required String id,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$DocumentMetaDeleteRowsTableUpdateCompanionBuilder =
    DocumentMetaDeleteRowsCompanion Function({
      Value<String> id,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$DocumentMetaDeleteRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $DocumentMetaDeleteRowsTable> {
  $$DocumentMetaDeleteRowsTableFilterComposer({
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

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DocumentMetaDeleteRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $DocumentMetaDeleteRowsTable> {
  $$DocumentMetaDeleteRowsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentMetaDeleteRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $DocumentMetaDeleteRowsTable> {
  $$DocumentMetaDeleteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$DocumentMetaDeleteRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $DocumentMetaDeleteRowsTable,
          DocumentMetaDeleteRow,
          $$DocumentMetaDeleteRowsTableFilterComposer,
          $$DocumentMetaDeleteRowsTableOrderingComposer,
          $$DocumentMetaDeleteRowsTableAnnotationComposer,
          $$DocumentMetaDeleteRowsTableCreateCompanionBuilder,
          $$DocumentMetaDeleteRowsTableUpdateCompanionBuilder,
          (
            DocumentMetaDeleteRow,
            BaseReferences<
              _$MuruDatabase,
              $DocumentMetaDeleteRowsTable,
              DocumentMetaDeleteRow
            >,
          ),
          DocumentMetaDeleteRow,
          PrefetchHooks Function()
        > {
  $$DocumentMetaDeleteRowsTableTableManager(
    _$MuruDatabase db,
    $DocumentMetaDeleteRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentMetaDeleteRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DocumentMetaDeleteRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DocumentMetaDeleteRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentMetaDeleteRowsCompanion(
                id: id,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentMetaDeleteRowsCompanion.insert(
                id: id,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DocumentMetaDeleteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $DocumentMetaDeleteRowsTable,
      DocumentMetaDeleteRow,
      $$DocumentMetaDeleteRowsTableFilterComposer,
      $$DocumentMetaDeleteRowsTableOrderingComposer,
      $$DocumentMetaDeleteRowsTableAnnotationComposer,
      $$DocumentMetaDeleteRowsTableCreateCompanionBuilder,
      $$DocumentMetaDeleteRowsTableUpdateCompanionBuilder,
      (
        DocumentMetaDeleteRow,
        BaseReferences<
          _$MuruDatabase,
          $DocumentMetaDeleteRowsTable,
          DocumentMetaDeleteRow
        >,
      ),
      DocumentMetaDeleteRow,
      PrefetchHooks Function()
    >;
typedef $$WeightEntryRowsTableCreateCompanionBuilder =
    WeightEntryRowsCompanion Function({
      required String id,
      required String petId,
      required double value,
      required String unit,
      required DateTime recordedAt,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$WeightEntryRowsTableUpdateCompanionBuilder =
    WeightEntryRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<double> value,
      Value<String> unit,
      Value<DateTime> recordedAt,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$WeightEntryRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $WeightEntryRowsTable> {
  $$WeightEntryRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightEntryRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $WeightEntryRowsTable> {
  $$WeightEntryRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightEntryRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $WeightEntryRowsTable> {
  $$WeightEntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$WeightEntryRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $WeightEntryRowsTable,
          WeightEntryRow,
          $$WeightEntryRowsTableFilterComposer,
          $$WeightEntryRowsTableOrderingComposer,
          $$WeightEntryRowsTableAnnotationComposer,
          $$WeightEntryRowsTableCreateCompanionBuilder,
          $$WeightEntryRowsTableUpdateCompanionBuilder,
          (
            WeightEntryRow,
            BaseReferences<
              _$MuruDatabase,
              $WeightEntryRowsTable,
              WeightEntryRow
            >,
          ),
          WeightEntryRow,
          PrefetchHooks Function()
        > {
  $$WeightEntryRowsTableTableManager(
    _$MuruDatabase db,
    $WeightEntryRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightEntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightEntryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightEntryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeightEntryRowsCompanion(
                id: id,
                petId: petId,
                value: value,
                unit: unit,
                recordedAt: recordedAt,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required double value,
                required String unit,
                required DateTime recordedAt,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => WeightEntryRowsCompanion.insert(
                id: id,
                petId: petId,
                value: value,
                unit: unit,
                recordedAt: recordedAt,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightEntryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $WeightEntryRowsTable,
      WeightEntryRow,
      $$WeightEntryRowsTableFilterComposer,
      $$WeightEntryRowsTableOrderingComposer,
      $$WeightEntryRowsTableAnnotationComposer,
      $$WeightEntryRowsTableCreateCompanionBuilder,
      $$WeightEntryRowsTableUpdateCompanionBuilder,
      (
        WeightEntryRow,
        BaseReferences<_$MuruDatabase, $WeightEntryRowsTable, WeightEntryRow>,
      ),
      WeightEntryRow,
      PrefetchHooks Function()
    >;
typedef $$ClinicalNoteRowsTableCreateCompanionBuilder =
    ClinicalNoteRowsCompanion Function({
      required String id,
      required String petId,
      required String authorId,
      required String label,
      Value<String?> title,
      required String body,
      required DateTime recordedAt,
      Value<String?> linkedEventId,
      Value<String?> linkedLabResultId,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$ClinicalNoteRowsTableUpdateCompanionBuilder =
    ClinicalNoteRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> authorId,
      Value<String> label,
      Value<String?> title,
      Value<String> body,
      Value<DateTime> recordedAt,
      Value<String?> linkedEventId,
      Value<String?> linkedLabResultId,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$ClinicalNoteRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $ClinicalNoteRowsTable> {
  $$ClinicalNoteRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedEventId => $composableBuilder(
    column: $table.linkedEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedLabResultId => $composableBuilder(
    column: $table.linkedLabResultId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClinicalNoteRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $ClinicalNoteRowsTable> {
  $$ClinicalNoteRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedEventId => $composableBuilder(
    column: $table.linkedEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedLabResultId => $composableBuilder(
    column: $table.linkedLabResultId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClinicalNoteRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $ClinicalNoteRowsTable> {
  $$ClinicalNoteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedEventId => $composableBuilder(
    column: $table.linkedEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedLabResultId => $composableBuilder(
    column: $table.linkedLabResultId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$ClinicalNoteRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $ClinicalNoteRowsTable,
          ClinicalNoteRow,
          $$ClinicalNoteRowsTableFilterComposer,
          $$ClinicalNoteRowsTableOrderingComposer,
          $$ClinicalNoteRowsTableAnnotationComposer,
          $$ClinicalNoteRowsTableCreateCompanionBuilder,
          $$ClinicalNoteRowsTableUpdateCompanionBuilder,
          (
            ClinicalNoteRow,
            BaseReferences<
              _$MuruDatabase,
              $ClinicalNoteRowsTable,
              ClinicalNoteRow
            >,
          ),
          ClinicalNoteRow,
          PrefetchHooks Function()
        > {
  $$ClinicalNoteRowsTableTableManager(
    _$MuruDatabase db,
    $ClinicalNoteRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClinicalNoteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClinicalNoteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClinicalNoteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String?> linkedEventId = const Value.absent(),
                Value<String?> linkedLabResultId = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClinicalNoteRowsCompanion(
                id: id,
                petId: petId,
                authorId: authorId,
                label: label,
                title: title,
                body: body,
                recordedAt: recordedAt,
                linkedEventId: linkedEventId,
                linkedLabResultId: linkedLabResultId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String authorId,
                required String label,
                Value<String?> title = const Value.absent(),
                required String body,
                required DateTime recordedAt,
                Value<String?> linkedEventId = const Value.absent(),
                Value<String?> linkedLabResultId = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => ClinicalNoteRowsCompanion.insert(
                id: id,
                petId: petId,
                authorId: authorId,
                label: label,
                title: title,
                body: body,
                recordedAt: recordedAt,
                linkedEventId: linkedEventId,
                linkedLabResultId: linkedLabResultId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClinicalNoteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $ClinicalNoteRowsTable,
      ClinicalNoteRow,
      $$ClinicalNoteRowsTableFilterComposer,
      $$ClinicalNoteRowsTableOrderingComposer,
      $$ClinicalNoteRowsTableAnnotationComposer,
      $$ClinicalNoteRowsTableCreateCompanionBuilder,
      $$ClinicalNoteRowsTableUpdateCompanionBuilder,
      (
        ClinicalNoteRow,
        BaseReferences<_$MuruDatabase, $ClinicalNoteRowsTable, ClinicalNoteRow>,
      ),
      ClinicalNoteRow,
      PrefetchHooks Function()
    >;
typedef $$LabResultRowsTableCreateCompanionBuilder =
    LabResultRowsCompanion Function({
      required String id,
      required String petId,
      required String title,
      required DateTime recordedAt,
      Value<String?> clinic,
      required String analytesJson,
      Value<String?> attachmentId,
      Value<bool> attachmentMissing,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$LabResultRowsTableUpdateCompanionBuilder =
    LabResultRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> title,
      Value<DateTime> recordedAt,
      Value<String?> clinic,
      Value<String> analytesJson,
      Value<String?> attachmentId,
      Value<bool> attachmentMissing,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$LabResultRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $LabResultRowsTable> {
  $$LabResultRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinic => $composableBuilder(
    column: $table.clinic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get analytesJson => $composableBuilder(
    column: $table.analytesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get attachmentMissing => $composableBuilder(
    column: $table.attachmentMissing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LabResultRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $LabResultRowsTable> {
  $$LabResultRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinic => $composableBuilder(
    column: $table.clinic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get analytesJson => $composableBuilder(
    column: $table.analytesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get attachmentMissing => $composableBuilder(
    column: $table.attachmentMissing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LabResultRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $LabResultRowsTable> {
  $$LabResultRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clinic =>
      $composableBuilder(column: $table.clinic, builder: (column) => column);

  GeneratedColumn<String> get analytesJson => $composableBuilder(
    column: $table.analytesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get attachmentMissing => $composableBuilder(
    column: $table.attachmentMissing,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$LabResultRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $LabResultRowsTable,
          LabResultRow,
          $$LabResultRowsTableFilterComposer,
          $$LabResultRowsTableOrderingComposer,
          $$LabResultRowsTableAnnotationComposer,
          $$LabResultRowsTableCreateCompanionBuilder,
          $$LabResultRowsTableUpdateCompanionBuilder,
          (
            LabResultRow,
            BaseReferences<_$MuruDatabase, $LabResultRowsTable, LabResultRow>,
          ),
          LabResultRow,
          PrefetchHooks Function()
        > {
  $$LabResultRowsTableTableManager(_$MuruDatabase db, $LabResultRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LabResultRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LabResultRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LabResultRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String?> clinic = const Value.absent(),
                Value<String> analytesJson = const Value.absent(),
                Value<String?> attachmentId = const Value.absent(),
                Value<bool> attachmentMissing = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabResultRowsCompanion(
                id: id,
                petId: petId,
                title: title,
                recordedAt: recordedAt,
                clinic: clinic,
                analytesJson: analytesJson,
                attachmentId: attachmentId,
                attachmentMissing: attachmentMissing,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String title,
                required DateTime recordedAt,
                Value<String?> clinic = const Value.absent(),
                required String analytesJson,
                Value<String?> attachmentId = const Value.absent(),
                Value<bool> attachmentMissing = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => LabResultRowsCompanion.insert(
                id: id,
                petId: petId,
                title: title,
                recordedAt: recordedAt,
                clinic: clinic,
                analytesJson: analytesJson,
                attachmentId: attachmentId,
                attachmentMissing: attachmentMissing,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LabResultRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $LabResultRowsTable,
      LabResultRow,
      $$LabResultRowsTableFilterComposer,
      $$LabResultRowsTableOrderingComposer,
      $$LabResultRowsTableAnnotationComposer,
      $$LabResultRowsTableCreateCompanionBuilder,
      $$LabResultRowsTableUpdateCompanionBuilder,
      (
        LabResultRow,
        BaseReferences<_$MuruDatabase, $LabResultRowsTable, LabResultRow>,
      ),
      LabResultRow,
      PrefetchHooks Function()
    >;
typedef $$TreatmentPlanRowsTableCreateCompanionBuilder =
    TreatmentPlanRowsCompanion Function({
      required String id,
      required String petId,
      required String name,
      required String instructions,
      required DateTime startsAt,
      Value<DateTime?> endsAt,
      required String status,
      Value<String> linkedEventIdsJson,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$TreatmentPlanRowsTableUpdateCompanionBuilder =
    TreatmentPlanRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> name,
      Value<String> instructions,
      Value<DateTime> startsAt,
      Value<DateTime?> endsAt,
      Value<String> status,
      Value<String> linkedEventIdsJson,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$TreatmentPlanRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $TreatmentPlanRowsTable> {
  $$TreatmentPlanRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedEventIdsJson => $composableBuilder(
    column: $table.linkedEventIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TreatmentPlanRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $TreatmentPlanRowsTable> {
  $$TreatmentPlanRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedEventIdsJson => $composableBuilder(
    column: $table.linkedEventIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TreatmentPlanRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $TreatmentPlanRowsTable> {
  $$TreatmentPlanRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get linkedEventIdsJson => $composableBuilder(
    column: $table.linkedEventIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$TreatmentPlanRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $TreatmentPlanRowsTable,
          TreatmentPlanRow,
          $$TreatmentPlanRowsTableFilterComposer,
          $$TreatmentPlanRowsTableOrderingComposer,
          $$TreatmentPlanRowsTableAnnotationComposer,
          $$TreatmentPlanRowsTableCreateCompanionBuilder,
          $$TreatmentPlanRowsTableUpdateCompanionBuilder,
          (
            TreatmentPlanRow,
            BaseReferences<
              _$MuruDatabase,
              $TreatmentPlanRowsTable,
              TreatmentPlanRow
            >,
          ),
          TreatmentPlanRow,
          PrefetchHooks Function()
        > {
  $$TreatmentPlanRowsTableTableManager(
    _$MuruDatabase db,
    $TreatmentPlanRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TreatmentPlanRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TreatmentPlanRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TreatmentPlanRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> linkedEventIdsJson = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TreatmentPlanRowsCompanion(
                id: id,
                petId: petId,
                name: name,
                instructions: instructions,
                startsAt: startsAt,
                endsAt: endsAt,
                status: status,
                linkedEventIdsJson: linkedEventIdsJson,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String name,
                required String instructions,
                required DateTime startsAt,
                Value<DateTime?> endsAt = const Value.absent(),
                required String status,
                Value<String> linkedEventIdsJson = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => TreatmentPlanRowsCompanion.insert(
                id: id,
                petId: petId,
                name: name,
                instructions: instructions,
                startsAt: startsAt,
                endsAt: endsAt,
                status: status,
                linkedEventIdsJson: linkedEventIdsJson,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TreatmentPlanRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $TreatmentPlanRowsTable,
      TreatmentPlanRow,
      $$TreatmentPlanRowsTableFilterComposer,
      $$TreatmentPlanRowsTableOrderingComposer,
      $$TreatmentPlanRowsTableAnnotationComposer,
      $$TreatmentPlanRowsTableCreateCompanionBuilder,
      $$TreatmentPlanRowsTableUpdateCompanionBuilder,
      (
        TreatmentPlanRow,
        BaseReferences<
          _$MuruDatabase,
          $TreatmentPlanRowsTable,
          TreatmentPlanRow
        >,
      ),
      TreatmentPlanRow,
      PrefetchHooks Function()
    >;
typedef $$IncidentRowsTableCreateCompanionBuilder =
    IncidentRowsCompanion Function({
      required String id,
      required String petId,
      required String authorId,
      required String kind,
      required DateTime occurredAt,
      Value<String?> note,
      Value<String?> severity,
      Value<int?> durationMinutes,
      Value<String?> durationText,
      Value<String?> photoDocumentId,
      Value<String?> clinicalNoteId,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$IncidentRowsTableUpdateCompanionBuilder =
    IncidentRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> authorId,
      Value<String> kind,
      Value<DateTime> occurredAt,
      Value<String?> note,
      Value<String?> severity,
      Value<int?> durationMinutes,
      Value<String?> durationText,
      Value<String?> photoDocumentId,
      Value<String?> clinicalNoteId,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$IncidentRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $IncidentRowsTable> {
  $$IncidentRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durationText => $composableBuilder(
    column: $table.durationText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoDocumentId => $composableBuilder(
    column: $table.photoDocumentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinicalNoteId => $composableBuilder(
    column: $table.clinicalNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IncidentRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $IncidentRowsTable> {
  $$IncidentRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durationText => $composableBuilder(
    column: $table.durationText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoDocumentId => $composableBuilder(
    column: $table.photoDocumentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinicalNoteId => $composableBuilder(
    column: $table.clinicalNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IncidentRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $IncidentRowsTable> {
  $$IncidentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durationText => $composableBuilder(
    column: $table.durationText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoDocumentId => $composableBuilder(
    column: $table.photoDocumentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clinicalNoteId => $composableBuilder(
    column: $table.clinicalNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$IncidentRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $IncidentRowsTable,
          IncidentRow,
          $$IncidentRowsTableFilterComposer,
          $$IncidentRowsTableOrderingComposer,
          $$IncidentRowsTableAnnotationComposer,
          $$IncidentRowsTableCreateCompanionBuilder,
          $$IncidentRowsTableUpdateCompanionBuilder,
          (
            IncidentRow,
            BaseReferences<_$MuruDatabase, $IncidentRowsTable, IncidentRow>,
          ),
          IncidentRow,
          PrefetchHooks Function()
        > {
  $$IncidentRowsTableTableManager(_$MuruDatabase db, $IncidentRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncidentRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncidentRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncidentRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> severity = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<String?> durationText = const Value.absent(),
                Value<String?> photoDocumentId = const Value.absent(),
                Value<String?> clinicalNoteId = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentRowsCompanion(
                id: id,
                petId: petId,
                authorId: authorId,
                kind: kind,
                occurredAt: occurredAt,
                note: note,
                severity: severity,
                durationMinutes: durationMinutes,
                durationText: durationText,
                photoDocumentId: photoDocumentId,
                clinicalNoteId: clinicalNoteId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String authorId,
                required String kind,
                required DateTime occurredAt,
                Value<String?> note = const Value.absent(),
                Value<String?> severity = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<String?> durationText = const Value.absent(),
                Value<String?> photoDocumentId = const Value.absent(),
                Value<String?> clinicalNoteId = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => IncidentRowsCompanion.insert(
                id: id,
                petId: petId,
                authorId: authorId,
                kind: kind,
                occurredAt: occurredAt,
                note: note,
                severity: severity,
                durationMinutes: durationMinutes,
                durationText: durationText,
                photoDocumentId: photoDocumentId,
                clinicalNoteId: clinicalNoteId,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IncidentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $IncidentRowsTable,
      IncidentRow,
      $$IncidentRowsTableFilterComposer,
      $$IncidentRowsTableOrderingComposer,
      $$IncidentRowsTableAnnotationComposer,
      $$IncidentRowsTableCreateCompanionBuilder,
      $$IncidentRowsTableUpdateCompanionBuilder,
      (
        IncidentRow,
        BaseReferences<_$MuruDatabase, $IncidentRowsTable, IncidentRow>,
      ),
      IncidentRow,
      PrefetchHooks Function()
    >;
typedef $$CareTaskRowsTableCreateCompanionBuilder =
    CareTaskRowsCompanion Function({
      required String id,
      required String petId,
      required String title,
      Value<String?> scheduleHint,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$CareTaskRowsTableUpdateCompanionBuilder =
    CareTaskRowsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> title,
      Value<String?> scheduleHint,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$CareTaskRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $CareTaskRowsTable> {
  $$CareTaskRowsTableFilterComposer({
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

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleHint => $composableBuilder(
    column: $table.scheduleHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CareTaskRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $CareTaskRowsTable> {
  $$CareTaskRowsTableOrderingComposer({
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

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleHint => $composableBuilder(
    column: $table.scheduleHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CareTaskRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $CareTaskRowsTable> {
  $$CareTaskRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get scheduleHint => $composableBuilder(
    column: $table.scheduleHint,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$CareTaskRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $CareTaskRowsTable,
          CareTaskRow,
          $$CareTaskRowsTableFilterComposer,
          $$CareTaskRowsTableOrderingComposer,
          $$CareTaskRowsTableAnnotationComposer,
          $$CareTaskRowsTableCreateCompanionBuilder,
          $$CareTaskRowsTableUpdateCompanionBuilder,
          (
            CareTaskRow,
            BaseReferences<_$MuruDatabase, $CareTaskRowsTable, CareTaskRow>,
          ),
          CareTaskRow,
          PrefetchHooks Function()
        > {
  $$CareTaskRowsTableTableManager(_$MuruDatabase db, $CareTaskRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareTaskRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareTaskRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareTaskRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> scheduleHint = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareTaskRowsCompanion(
                id: id,
                petId: petId,
                title: title,
                scheduleHint: scheduleHint,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String title,
                Value<String?> scheduleHint = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => CareTaskRowsCompanion.insert(
                id: id,
                petId: petId,
                title: title,
                scheduleHint: scheduleHint,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CareTaskRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $CareTaskRowsTable,
      CareTaskRow,
      $$CareTaskRowsTableFilterComposer,
      $$CareTaskRowsTableOrderingComposer,
      $$CareTaskRowsTableAnnotationComposer,
      $$CareTaskRowsTableCreateCompanionBuilder,
      $$CareTaskRowsTableUpdateCompanionBuilder,
      (
        CareTaskRow,
        BaseReferences<_$MuruDatabase, $CareTaskRowsTable, CareTaskRow>,
      ),
      CareTaskRow,
      PrefetchHooks Function()
    >;
typedef $$CareTaskCompletionRowsTableCreateCompanionBuilder =
    CareTaskCompletionRowsCompanion Function({
      required String id,
      required String taskId,
      required String petId,
      required String completedBy,
      required DateTime at,
      Value<String?> note,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$CareTaskCompletionRowsTableUpdateCompanionBuilder =
    CareTaskCompletionRowsCompanion Function({
      Value<String> id,
      Value<String> taskId,
      Value<String> petId,
      Value<String> completedBy,
      Value<DateTime> at,
      Value<String?> note,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$CareTaskCompletionRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $CareTaskCompletionRowsTable> {
  $$CareTaskCompletionRowsTableFilterComposer({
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

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedBy => $composableBuilder(
    column: $table.completedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CareTaskCompletionRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $CareTaskCompletionRowsTable> {
  $$CareTaskCompletionRowsTableOrderingComposer({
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

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedBy => $composableBuilder(
    column: $table.completedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CareTaskCompletionRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $CareTaskCompletionRowsTable> {
  $$CareTaskCompletionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get completedBy => $composableBuilder(
    column: $table.completedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$CareTaskCompletionRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $CareTaskCompletionRowsTable,
          CareTaskCompletionRow,
          $$CareTaskCompletionRowsTableFilterComposer,
          $$CareTaskCompletionRowsTableOrderingComposer,
          $$CareTaskCompletionRowsTableAnnotationComposer,
          $$CareTaskCompletionRowsTableCreateCompanionBuilder,
          $$CareTaskCompletionRowsTableUpdateCompanionBuilder,
          (
            CareTaskCompletionRow,
            BaseReferences<
              _$MuruDatabase,
              $CareTaskCompletionRowsTable,
              CareTaskCompletionRow
            >,
          ),
          CareTaskCompletionRow,
          PrefetchHooks Function()
        > {
  $$CareTaskCompletionRowsTableTableManager(
    _$MuruDatabase db,
    $CareTaskCompletionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareTaskCompletionRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CareTaskCompletionRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CareTaskCompletionRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> completedBy = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareTaskCompletionRowsCompanion(
                id: id,
                taskId: taskId,
                petId: petId,
                completedBy: completedBy,
                at: at,
                note: note,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String taskId,
                required String petId,
                required String completedBy,
                required DateTime at,
                Value<String?> note = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => CareTaskCompletionRowsCompanion.insert(
                id: id,
                taskId: taskId,
                petId: petId,
                completedBy: completedBy,
                at: at,
                note: note,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CareTaskCompletionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $CareTaskCompletionRowsTable,
      CareTaskCompletionRow,
      $$CareTaskCompletionRowsTableFilterComposer,
      $$CareTaskCompletionRowsTableOrderingComposer,
      $$CareTaskCompletionRowsTableAnnotationComposer,
      $$CareTaskCompletionRowsTableCreateCompanionBuilder,
      $$CareTaskCompletionRowsTableUpdateCompanionBuilder,
      (
        CareTaskCompletionRow,
        BaseReferences<
          _$MuruDatabase,
          $CareTaskCompletionRowsTable,
          CareTaskCompletionRow
        >,
      ),
      CareTaskCompletionRow,
      PrefetchHooks Function()
    >;
typedef $$HouseholdCurrencyRowsTableCreateCompanionBuilder =
    HouseholdCurrencyRowsCompanion Function({
      required String householdId,
      required String currency,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$HouseholdCurrencyRowsTableUpdateCompanionBuilder =
    HouseholdCurrencyRowsCompanion Function({
      Value<String> householdId,
      Value<String> currency,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$HouseholdCurrencyRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $HouseholdCurrencyRowsTable> {
  $$HouseholdCurrencyRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HouseholdCurrencyRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $HouseholdCurrencyRowsTable> {
  $$HouseholdCurrencyRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HouseholdCurrencyRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $HouseholdCurrencyRowsTable> {
  $$HouseholdCurrencyRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$HouseholdCurrencyRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $HouseholdCurrencyRowsTable,
          HouseholdCurrencyRow,
          $$HouseholdCurrencyRowsTableFilterComposer,
          $$HouseholdCurrencyRowsTableOrderingComposer,
          $$HouseholdCurrencyRowsTableAnnotationComposer,
          $$HouseholdCurrencyRowsTableCreateCompanionBuilder,
          $$HouseholdCurrencyRowsTableUpdateCompanionBuilder,
          (
            HouseholdCurrencyRow,
            BaseReferences<
              _$MuruDatabase,
              $HouseholdCurrencyRowsTable,
              HouseholdCurrencyRow
            >,
          ),
          HouseholdCurrencyRow,
          PrefetchHooks Function()
        > {
  $$HouseholdCurrencyRowsTableTableManager(
    _$MuruDatabase db,
    $HouseholdCurrencyRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HouseholdCurrencyRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HouseholdCurrencyRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HouseholdCurrencyRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> householdId = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HouseholdCurrencyRowsCompanion(
                householdId: householdId,
                currency: currency,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String householdId,
                required String currency,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => HouseholdCurrencyRowsCompanion.insert(
                householdId: householdId,
                currency: currency,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HouseholdCurrencyRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $HouseholdCurrencyRowsTable,
      HouseholdCurrencyRow,
      $$HouseholdCurrencyRowsTableFilterComposer,
      $$HouseholdCurrencyRowsTableOrderingComposer,
      $$HouseholdCurrencyRowsTableAnnotationComposer,
      $$HouseholdCurrencyRowsTableCreateCompanionBuilder,
      $$HouseholdCurrencyRowsTableUpdateCompanionBuilder,
      (
        HouseholdCurrencyRow,
        BaseReferences<
          _$MuruDatabase,
          $HouseholdCurrencyRowsTable,
          HouseholdCurrencyRow
        >,
      ),
      HouseholdCurrencyRow,
      PrefetchHooks Function()
    >;
typedef $$ExpenseRowsTableCreateCompanionBuilder =
    ExpenseRowsCompanion Function({
      required String id,
      required String householdId,
      required double principalAmount,
      required String currency,
      required String categoryCode,
      Value<bool> categoryCustom,
      required String recordedBy,
      required DateTime occurredAt,
      Value<String?> petId,
      Value<String?> note,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$ExpenseRowsTableUpdateCompanionBuilder =
    ExpenseRowsCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<double> principalAmount,
      Value<String> currency,
      Value<String> categoryCode,
      Value<bool> categoryCustom,
      Value<String> recordedBy,
      Value<DateTime> occurredAt,
      Value<String?> petId,
      Value<String?> note,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$ExpenseRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $ExpenseRowsTable> {
  $$ExpenseRowsTableFilterComposer({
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

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get principalAmount => $composableBuilder(
    column: $table.principalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get categoryCustom => $composableBuilder(
    column: $table.categoryCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpenseRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $ExpenseRowsTable> {
  $$ExpenseRowsTableOrderingComposer({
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

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get principalAmount => $composableBuilder(
    column: $table.principalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get categoryCustom => $composableBuilder(
    column: $table.categoryCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $ExpenseRowsTable> {
  $$ExpenseRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get principalAmount => $composableBuilder(
    column: $table.principalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get categoryCustom => $composableBuilder(
    column: $table.categoryCustom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$ExpenseRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $ExpenseRowsTable,
          ExpenseRow,
          $$ExpenseRowsTableFilterComposer,
          $$ExpenseRowsTableOrderingComposer,
          $$ExpenseRowsTableAnnotationComposer,
          $$ExpenseRowsTableCreateCompanionBuilder,
          $$ExpenseRowsTableUpdateCompanionBuilder,
          (
            ExpenseRow,
            BaseReferences<_$MuruDatabase, $ExpenseRowsTable, ExpenseRow>,
          ),
          ExpenseRow,
          PrefetchHooks Function()
        > {
  $$ExpenseRowsTableTableManager(_$MuruDatabase db, $ExpenseRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<double> principalAmount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<bool> categoryCustom = const Value.absent(),
                Value<String> recordedBy = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String?> petId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseRowsCompanion(
                id: id,
                householdId: householdId,
                principalAmount: principalAmount,
                currency: currency,
                categoryCode: categoryCode,
                categoryCustom: categoryCustom,
                recordedBy: recordedBy,
                occurredAt: occurredAt,
                petId: petId,
                note: note,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required double principalAmount,
                required String currency,
                required String categoryCode,
                Value<bool> categoryCustom = const Value.absent(),
                required String recordedBy,
                required DateTime occurredAt,
                Value<String?> petId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpenseRowsCompanion.insert(
                id: id,
                householdId: householdId,
                principalAmount: principalAmount,
                currency: currency,
                categoryCode: categoryCode,
                categoryCustom: categoryCustom,
                recordedBy: recordedBy,
                occurredAt: occurredAt,
                petId: petId,
                note: note,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpenseRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $ExpenseRowsTable,
      ExpenseRow,
      $$ExpenseRowsTableFilterComposer,
      $$ExpenseRowsTableOrderingComposer,
      $$ExpenseRowsTableAnnotationComposer,
      $$ExpenseRowsTableCreateCompanionBuilder,
      $$ExpenseRowsTableUpdateCompanionBuilder,
      (
        ExpenseRow,
        BaseReferences<_$MuruDatabase, $ExpenseRowsTable, ExpenseRow>,
      ),
      ExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$ExpenseShareRowsTableCreateCompanionBuilder =
    ExpenseShareRowsCompanion Function({
      required String id,
      required String expenseId,
      required String participantId,
      required double amount,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$ExpenseShareRowsTableUpdateCompanionBuilder =
    ExpenseShareRowsCompanion Function({
      Value<String> id,
      Value<String> expenseId,
      Value<String> participantId,
      Value<double> amount,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$ExpenseShareRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $ExpenseShareRowsTable> {
  $$ExpenseShareRowsTableFilterComposer({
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

  ColumnFilters<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get participantId => $composableBuilder(
    column: $table.participantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpenseShareRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $ExpenseShareRowsTable> {
  $$ExpenseShareRowsTableOrderingComposer({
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

  ColumnOrderings<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participantId => $composableBuilder(
    column: $table.participantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseShareRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $ExpenseShareRowsTable> {
  $$ExpenseShareRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get participantId => $composableBuilder(
    column: $table.participantId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$ExpenseShareRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $ExpenseShareRowsTable,
          ExpenseShareRow,
          $$ExpenseShareRowsTableFilterComposer,
          $$ExpenseShareRowsTableOrderingComposer,
          $$ExpenseShareRowsTableAnnotationComposer,
          $$ExpenseShareRowsTableCreateCompanionBuilder,
          $$ExpenseShareRowsTableUpdateCompanionBuilder,
          (
            ExpenseShareRow,
            BaseReferences<
              _$MuruDatabase,
              $ExpenseShareRowsTable,
              ExpenseShareRow
            >,
          ),
          ExpenseShareRow,
          PrefetchHooks Function()
        > {
  $$ExpenseShareRowsTableTableManager(
    _$MuruDatabase db,
    $ExpenseShareRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseShareRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseShareRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseShareRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expenseId = const Value.absent(),
                Value<String> participantId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseShareRowsCompanion(
                id: id,
                expenseId: expenseId,
                participantId: participantId,
                amount: amount,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expenseId,
                required String participantId,
                required double amount,
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpenseShareRowsCompanion.insert(
                id: id,
                expenseId: expenseId,
                participantId: participantId,
                amount: amount,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpenseShareRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $ExpenseShareRowsTable,
      ExpenseShareRow,
      $$ExpenseShareRowsTableFilterComposer,
      $$ExpenseShareRowsTableOrderingComposer,
      $$ExpenseShareRowsTableAnnotationComposer,
      $$ExpenseShareRowsTableCreateCompanionBuilder,
      $$ExpenseShareRowsTableUpdateCompanionBuilder,
      (
        ExpenseShareRow,
        BaseReferences<_$MuruDatabase, $ExpenseShareRowsTable, ExpenseShareRow>,
      ),
      ExpenseShareRow,
      PrefetchHooks Function()
    >;
typedef $$ServiceContactRowsTableCreateCompanionBuilder =
    ServiceContactRowsCompanion Function({
      required String id,
      required String householdId,
      required String name,
      required String role,
      Value<String?> phone,
      Value<String?> email,
      Value<String?> notes,
      Value<String?> bookingUrl,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$ServiceContactRowsTableUpdateCompanionBuilder =
    ServiceContactRowsCompanion Function({
      Value<String> id,
      Value<String> householdId,
      Value<String> name,
      Value<String> role,
      Value<String?> phone,
      Value<String?> email,
      Value<String?> notes,
      Value<String?> bookingUrl,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$ServiceContactRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $ServiceContactRowsTable> {
  $$ServiceContactRowsTableFilterComposer({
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

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookingUrl => $composableBuilder(
    column: $table.bookingUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServiceContactRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $ServiceContactRowsTable> {
  $$ServiceContactRowsTableOrderingComposer({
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

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookingUrl => $composableBuilder(
    column: $table.bookingUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServiceContactRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $ServiceContactRowsTable> {
  $$ServiceContactRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get bookingUrl => $composableBuilder(
    column: $table.bookingUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$ServiceContactRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $ServiceContactRowsTable,
          ServiceContactRow,
          $$ServiceContactRowsTableFilterComposer,
          $$ServiceContactRowsTableOrderingComposer,
          $$ServiceContactRowsTableAnnotationComposer,
          $$ServiceContactRowsTableCreateCompanionBuilder,
          $$ServiceContactRowsTableUpdateCompanionBuilder,
          (
            ServiceContactRow,
            BaseReferences<
              _$MuruDatabase,
              $ServiceContactRowsTable,
              ServiceContactRow
            >,
          ),
          ServiceContactRow,
          PrefetchHooks Function()
        > {
  $$ServiceContactRowsTableTableManager(
    _$MuruDatabase db,
    $ServiceContactRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceContactRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceContactRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceContactRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> bookingUrl = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceContactRowsCompanion(
                id: id,
                householdId: householdId,
                name: name,
                role: role,
                phone: phone,
                email: email,
                notes: notes,
                bookingUrl: bookingUrl,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String householdId,
                required String name,
                required String role,
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> bookingUrl = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => ServiceContactRowsCompanion.insert(
                id: id,
                householdId: householdId,
                name: name,
                role: role,
                phone: phone,
                email: email,
                notes: notes,
                bookingUrl: bookingUrl,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServiceContactRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $ServiceContactRowsTable,
      ServiceContactRow,
      $$ServiceContactRowsTableFilterComposer,
      $$ServiceContactRowsTableOrderingComposer,
      $$ServiceContactRowsTableAnnotationComposer,
      $$ServiceContactRowsTableCreateCompanionBuilder,
      $$ServiceContactRowsTableUpdateCompanionBuilder,
      (
        ServiceContactRow,
        BaseReferences<
          _$MuruDatabase,
          $ServiceContactRowsTable,
          ServiceContactRow
        >,
      ),
      ServiceContactRow,
      PrefetchHooks Function()
    >;
typedef $$ServiceAppointmentRowsTableCreateCompanionBuilder =
    ServiceAppointmentRowsCompanion Function({
      required String id,
      required String contactId,
      required String householdId,
      required DateTime at,
      required String recordedBy,
      Value<String?> petId,
      Value<String?> notes,
      required DateTime writtenAt,
      Value<int> rowid,
    });
typedef $$ServiceAppointmentRowsTableUpdateCompanionBuilder =
    ServiceAppointmentRowsCompanion Function({
      Value<String> id,
      Value<String> contactId,
      Value<String> householdId,
      Value<DateTime> at,
      Value<String> recordedBy,
      Value<String?> petId,
      Value<String?> notes,
      Value<DateTime> writtenAt,
      Value<int> rowid,
    });

class $$ServiceAppointmentRowsTableFilterComposer
    extends Composer<_$MuruDatabase, $ServiceAppointmentRowsTable> {
  $$ServiceAppointmentRowsTableFilterComposer({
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

  ColumnFilters<String> get contactId => $composableBuilder(
    column: $table.contactId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServiceAppointmentRowsTableOrderingComposer
    extends Composer<_$MuruDatabase, $ServiceAppointmentRowsTable> {
  $$ServiceAppointmentRowsTableOrderingComposer({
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

  ColumnOrderings<String> get contactId => $composableBuilder(
    column: $table.contactId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petId => $composableBuilder(
    column: $table.petId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServiceAppointmentRowsTableAnnotationComposer
    extends Composer<_$MuruDatabase, $ServiceAppointmentRowsTable> {
  $$ServiceAppointmentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contactId =>
      $composableBuilder(column: $table.contactId, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get petId =>
      $composableBuilder(column: $table.petId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);
}

class $$ServiceAppointmentRowsTableTableManager
    extends
        RootTableManager<
          _$MuruDatabase,
          $ServiceAppointmentRowsTable,
          ServiceAppointmentRow,
          $$ServiceAppointmentRowsTableFilterComposer,
          $$ServiceAppointmentRowsTableOrderingComposer,
          $$ServiceAppointmentRowsTableAnnotationComposer,
          $$ServiceAppointmentRowsTableCreateCompanionBuilder,
          $$ServiceAppointmentRowsTableUpdateCompanionBuilder,
          (
            ServiceAppointmentRow,
            BaseReferences<
              _$MuruDatabase,
              $ServiceAppointmentRowsTable,
              ServiceAppointmentRow
            >,
          ),
          ServiceAppointmentRow,
          PrefetchHooks Function()
        > {
  $$ServiceAppointmentRowsTableTableManager(
    _$MuruDatabase db,
    $ServiceAppointmentRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceAppointmentRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ServiceAppointmentRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ServiceAppointmentRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contactId = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> recordedBy = const Value.absent(),
                Value<String?> petId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceAppointmentRowsCompanion(
                id: id,
                contactId: contactId,
                householdId: householdId,
                at: at,
                recordedBy: recordedBy,
                petId: petId,
                notes: notes,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contactId,
                required String householdId,
                required DateTime at,
                required String recordedBy,
                Value<String?> petId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime writtenAt,
                Value<int> rowid = const Value.absent(),
              }) => ServiceAppointmentRowsCompanion.insert(
                id: id,
                contactId: contactId,
                householdId: householdId,
                at: at,
                recordedBy: recordedBy,
                petId: petId,
                notes: notes,
                writtenAt: writtenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServiceAppointmentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$MuruDatabase,
      $ServiceAppointmentRowsTable,
      ServiceAppointmentRow,
      $$ServiceAppointmentRowsTableFilterComposer,
      $$ServiceAppointmentRowsTableOrderingComposer,
      $$ServiceAppointmentRowsTableAnnotationComposer,
      $$ServiceAppointmentRowsTableCreateCompanionBuilder,
      $$ServiceAppointmentRowsTableUpdateCompanionBuilder,
      (
        ServiceAppointmentRow,
        BaseReferences<
          _$MuruDatabase,
          $ServiceAppointmentRowsTable,
          ServiceAppointmentRow
        >,
      ),
      ServiceAppointmentRow,
      PrefetchHooks Function()
    >;

class $MuruDatabaseManager {
  final _$MuruDatabase _db;
  $MuruDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$PasswordResetRowsTableTableManager get passwordResetRows =>
      $$PasswordResetRowsTableTableManager(_db, _db.passwordResetRows);
  $$HouseholdsTableTableManager get households =>
      $$HouseholdsTableTableManager(_db, _db.households);
  $$ParticipantesTableTableManager get participantes =>
      $$ParticipantesTableTableManager(_db, _db.participantes);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$InviteRowsTableTableManager get inviteRows =>
      $$InviteRowsTableTableManager(_db, _db.inviteRows);
  $$PlanCatalogCacheTableTableManager get planCatalogCache =>
      $$PlanCatalogCacheTableTableManager(_db, _db.planCatalogCache);
  $$FeedingScheduleRowsTableTableManager get feedingScheduleRows =>
      $$FeedingScheduleRowsTableTableManager(_db, _db.feedingScheduleRows);
  $$FeedingLogRowsTableTableManager get feedingLogRows =>
      $$FeedingLogRowsTableTableManager(_db, _db.feedingLogRows);
  $$CalendarEventRowsTableTableManager get calendarEventRows =>
      $$CalendarEventRowsTableTableManager(_db, _db.calendarEventRows);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db, _db.medications);
  $$VaccinesTableTableManager get vaccines =>
      $$VaccinesTableTableManager(_db, _db.vaccines);
  $$LocalDocumentRowsTableTableManager get localDocumentRows =>
      $$LocalDocumentRowsTableTableManager(_db, _db.localDocumentRows);
  $$DocumentMetaDeleteRowsTableTableManager get documentMetaDeleteRows =>
      $$DocumentMetaDeleteRowsTableTableManager(
        _db,
        _db.documentMetaDeleteRows,
      );
  $$WeightEntryRowsTableTableManager get weightEntryRows =>
      $$WeightEntryRowsTableTableManager(_db, _db.weightEntryRows);
  $$ClinicalNoteRowsTableTableManager get clinicalNoteRows =>
      $$ClinicalNoteRowsTableTableManager(_db, _db.clinicalNoteRows);
  $$LabResultRowsTableTableManager get labResultRows =>
      $$LabResultRowsTableTableManager(_db, _db.labResultRows);
  $$TreatmentPlanRowsTableTableManager get treatmentPlanRows =>
      $$TreatmentPlanRowsTableTableManager(_db, _db.treatmentPlanRows);
  $$IncidentRowsTableTableManager get incidentRows =>
      $$IncidentRowsTableTableManager(_db, _db.incidentRows);
  $$CareTaskRowsTableTableManager get careTaskRows =>
      $$CareTaskRowsTableTableManager(_db, _db.careTaskRows);
  $$CareTaskCompletionRowsTableTableManager get careTaskCompletionRows =>
      $$CareTaskCompletionRowsTableTableManager(
        _db,
        _db.careTaskCompletionRows,
      );
  $$HouseholdCurrencyRowsTableTableManager get householdCurrencyRows =>
      $$HouseholdCurrencyRowsTableTableManager(_db, _db.householdCurrencyRows);
  $$ExpenseRowsTableTableManager get expenseRows =>
      $$ExpenseRowsTableTableManager(_db, _db.expenseRows);
  $$ExpenseShareRowsTableTableManager get expenseShareRows =>
      $$ExpenseShareRowsTableTableManager(_db, _db.expenseShareRows);
  $$ServiceContactRowsTableTableManager get serviceContactRows =>
      $$ServiceContactRowsTableTableManager(_db, _db.serviceContactRows);
  $$ServiceAppointmentRowsTableTableManager get serviceAppointmentRows =>
      $$ServiceAppointmentRowsTableTableManager(
        _db,
        _db.serviceAppointmentRows,
      );
}
