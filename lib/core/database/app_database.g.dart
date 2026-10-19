// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FarmRecordsTable extends FarmRecords
    with TableInfo<$FarmRecordsTable, FarmRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FarmRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverNoteMeta = const VerificationMeta(
    'serverNote',
  );
  @override
  late final GeneratedColumn<String> serverNote = GeneratedColumn<String>(
    'server_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    note,
    updatedAtMs,
    syncState,
    serverNote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farm_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FarmRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStateMeta);
    }
    if (data.containsKey('server_note')) {
      context.handle(
        _serverNoteMeta,
        serverNote.isAcceptableOrUnknown(data['server_note']!, _serverNoteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FarmRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FarmRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      serverNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_note'],
      ),
    );
  }

  @override
  $FarmRecordsTable createAlias(String alias) {
    return $FarmRecordsTable(attachedDatabase, alias);
  }
}

class FarmRecord extends DataClass implements Insertable<FarmRecord> {
  final String id;
  final String note;
  final int updatedAtMs;
  final String syncState;
  final String? serverNote;
  const FarmRecord({
    required this.id,
    required this.note,
    required this.updatedAtMs,
    required this.syncState,
    this.serverNote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note'] = Variable<String>(note);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || serverNote != null) {
      map['server_note'] = Variable<String>(serverNote);
    }
    return map;
  }

  FarmRecordsCompanion toCompanion(bool nullToAbsent) {
    return FarmRecordsCompanion(
      id: Value(id),
      note: Value(note),
      updatedAtMs: Value(updatedAtMs),
      syncState: Value(syncState),
      serverNote: serverNote == null && nullToAbsent
          ? const Value.absent()
          : Value(serverNote),
    );
  }

  factory FarmRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FarmRecord(
      id: serializer.fromJson<String>(json['id']),
      note: serializer.fromJson<String>(json['note']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      syncState: serializer.fromJson<String>(json['syncState']),
      serverNote: serializer.fromJson<String?>(json['serverNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'note': serializer.toJson<String>(note),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'syncState': serializer.toJson<String>(syncState),
      'serverNote': serializer.toJson<String?>(serverNote),
    };
  }

  FarmRecord copyWith({
    String? id,
    String? note,
    int? updatedAtMs,
    String? syncState,
    Value<String?> serverNote = const Value.absent(),
  }) => FarmRecord(
    id: id ?? this.id,
    note: note ?? this.note,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    syncState: syncState ?? this.syncState,
    serverNote: serverNote.present ? serverNote.value : this.serverNote,
  );
  FarmRecord copyWithCompanion(FarmRecordsCompanion data) {
    return FarmRecord(
      id: data.id.present ? data.id.value : this.id,
      note: data.note.present ? data.note.value : this.note,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      serverNote: data.serverNote.present
          ? data.serverNote.value
          : this.serverNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FarmRecord(')
          ..write('id: $id, ')
          ..write('note: $note, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('syncState: $syncState, ')
          ..write('serverNote: $serverNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, note, updatedAtMs, syncState, serverNote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FarmRecord &&
          other.id == this.id &&
          other.note == this.note &&
          other.updatedAtMs == this.updatedAtMs &&
          other.syncState == this.syncState &&
          other.serverNote == this.serverNote);
}

class FarmRecordsCompanion extends UpdateCompanion<FarmRecord> {
  final Value<String> id;
  final Value<String> note;
  final Value<int> updatedAtMs;
  final Value<String> syncState;
  final Value<String?> serverNote;
  final Value<int> rowid;
  const FarmRecordsCompanion({
    this.id = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.syncState = const Value.absent(),
    this.serverNote = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FarmRecordsCompanion.insert({
    required String id,
    required String note,
    required int updatedAtMs,
    required String syncState,
    this.serverNote = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       note = Value(note),
       updatedAtMs = Value(updatedAtMs),
       syncState = Value(syncState);
  static Insertable<FarmRecord> custom({
    Expression<String>? id,
    Expression<String>? note,
    Expression<int>? updatedAtMs,
    Expression<String>? syncState,
    Expression<String>? serverNote,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (note != null) 'note': note,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (syncState != null) 'sync_state': syncState,
      if (serverNote != null) 'server_note': serverNote,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FarmRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? note,
    Value<int>? updatedAtMs,
    Value<String>? syncState,
    Value<String?>? serverNote,
    Value<int>? rowid,
  }) {
    return FarmRecordsCompanion(
      id: id ?? this.id,
      note: note ?? this.note,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      syncState: syncState ?? this.syncState,
      serverNote: serverNote ?? this.serverNote,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (serverNote.present) {
      map['server_note'] = Variable<String>(serverNote.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmRecordsCompanion(')
          ..write('id: $id, ')
          ..write('note: $note, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('syncState: $syncState, ')
          ..write('serverNote: $serverNote, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverPayloadJsonMeta = const VerificationMeta(
    'serverPayloadJson',
  );
  @override
  late final GeneratedColumn<String> serverPayloadJson =
      GeneratedColumn<String>(
        'server_payload_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    entityType,
    entityId,
    action,
    payloadJson,
    revision,
    syncState,
    serverPayloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStateMeta);
    }
    if (data.containsKey('server_payload_json')) {
      context.handle(
        _serverPayloadJsonMeta,
        serverPayloadJson.isAcceptableOrUnknown(
          data['server_payload_json']!,
          _serverPayloadJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityType, entityId};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      serverPayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_payload_json'],
      ),
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final String entityType;
  final String entityId;
  final String action;
  final String payloadJson;
  final int revision;
  final String syncState;
  final String? serverPayloadJson;
  const OutboxEntry({
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.payloadJson,
    required this.revision,
    required this.syncState,
    this.serverPayloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['action'] = Variable<String>(action);
    map['payload_json'] = Variable<String>(payloadJson);
    map['revision'] = Variable<int>(revision);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || serverPayloadJson != null) {
      map['server_payload_json'] = Variable<String>(serverPayloadJson);
    }
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      entityType: Value(entityType),
      entityId: Value(entityId),
      action: Value(action),
      payloadJson: Value(payloadJson),
      revision: Value(revision),
      syncState: Value(syncState),
      serverPayloadJson: serverPayloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(serverPayloadJson),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      revision: serializer.fromJson<int>(json['revision']),
      syncState: serializer.fromJson<String>(json['syncState']),
      serverPayloadJson: serializer.fromJson<String?>(
        json['serverPayloadJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'action': serializer.toJson<String>(action),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'revision': serializer.toJson<int>(revision),
      'syncState': serializer.toJson<String>(syncState),
      'serverPayloadJson': serializer.toJson<String?>(serverPayloadJson),
    };
  }

  OutboxEntry copyWith({
    String? entityType,
    String? entityId,
    String? action,
    String? payloadJson,
    int? revision,
    String? syncState,
    Value<String?> serverPayloadJson = const Value.absent(),
  }) => OutboxEntry(
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    action: action ?? this.action,
    payloadJson: payloadJson ?? this.payloadJson,
    revision: revision ?? this.revision,
    syncState: syncState ?? this.syncState,
    serverPayloadJson: serverPayloadJson.present
        ? serverPayloadJson.value
        : this.serverPayloadJson,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      revision: data.revision.present ? data.revision.value : this.revision,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      serverPayloadJson: data.serverPayloadJson.present
          ? data.serverPayloadJson.value
          : this.serverPayloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('revision: $revision, ')
          ..write('syncState: $syncState, ')
          ..write('serverPayloadJson: $serverPayloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entityType,
    entityId,
    action,
    payloadJson,
    revision,
    syncState,
    serverPayloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.payloadJson == this.payloadJson &&
          other.revision == this.revision &&
          other.syncState == this.syncState &&
          other.serverPayloadJson == this.serverPayloadJson);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> action;
  final Value<String> payloadJson;
  final Value<int> revision;
  final Value<String> syncState;
  final Value<String?> serverPayloadJson;
  final Value<int> rowid;
  const OutboxEntriesCompanion({
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.revision = const Value.absent(),
    this.syncState = const Value.absent(),
    this.serverPayloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    required String entityType,
    required String entityId,
    required String action,
    required String payloadJson,
    required int revision,
    required String syncState,
    this.serverPayloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       action = Value(action),
       payloadJson = Value(payloadJson),
       revision = Value(revision),
       syncState = Value(syncState);
  static Insertable<OutboxEntry> custom({
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? action,
    Expression<String>? payloadJson,
    Expression<int>? revision,
    Expression<String>? syncState,
    Expression<String>? serverPayloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (revision != null) 'revision': revision,
      if (syncState != null) 'sync_state': syncState,
      if (serverPayloadJson != null) 'server_payload_json': serverPayloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? action,
    Value<String>? payloadJson,
    Value<int>? revision,
    Value<String>? syncState,
    Value<String?>? serverPayloadJson,
    Value<int>? rowid,
  }) {
    return OutboxEntriesCompanion(
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      payloadJson: payloadJson ?? this.payloadJson,
      revision: revision ?? this.revision,
      syncState: syncState ?? this.syncState,
      serverPayloadJson: serverPayloadJson ?? this.serverPayloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (serverPayloadJson.present) {
      map['server_payload_json'] = Variable<String>(serverPayloadJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('revision: $revision, ')
          ..write('syncState: $syncState, ')
          ..write('serverPayloadJson: $serverPayloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PestHistoryTable extends PestHistory
    with TableInfo<$PestHistoryTable, PestHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PestHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pestIdMeta = const VerificationMeta('pestId');
  @override
  late final GeneratedColumn<String> pestId = GeneratedColumn<String>(
    'pest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidencePercentMeta = const VerificationMeta(
    'confidencePercent',
  );
  @override
  late final GeneratedColumn<int> confidencePercent = GeneratedColumn<int>(
    'confidence_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    imagePath,
    pestId,
    confidencePercent,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pest_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PestHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('pest_id')) {
      context.handle(
        _pestIdMeta,
        pestId.isAcceptableOrUnknown(data['pest_id']!, _pestIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pestIdMeta);
    }
    if (data.containsKey('confidence_percent')) {
      context.handle(
        _confidencePercentMeta,
        confidencePercent.isAcceptableOrUnknown(
          data['confidence_percent']!,
          _confidencePercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_confidencePercentMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PestHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PestHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      pestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pest_id'],
      )!,
      confidencePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confidence_percent'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $PestHistoryTable createAlias(String alias) {
    return $PestHistoryTable(attachedDatabase, alias);
  }
}

class PestHistoryData extends DataClass implements Insertable<PestHistoryData> {
  final String id;
  final String imagePath;
  final String pestId;
  final int confidencePercent;
  final int createdAtMs;
  const PestHistoryData({
    required this.id,
    required this.imagePath,
    required this.pestId,
    required this.confidencePercent,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['image_path'] = Variable<String>(imagePath);
    map['pest_id'] = Variable<String>(pestId);
    map['confidence_percent'] = Variable<int>(confidencePercent);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  PestHistoryCompanion toCompanion(bool nullToAbsent) {
    return PestHistoryCompanion(
      id: Value(id),
      imagePath: Value(imagePath),
      pestId: Value(pestId),
      confidencePercent: Value(confidencePercent),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory PestHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PestHistoryData(
      id: serializer.fromJson<String>(json['id']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      pestId: serializer.fromJson<String>(json['pestId']),
      confidencePercent: serializer.fromJson<int>(json['confidencePercent']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'imagePath': serializer.toJson<String>(imagePath),
      'pestId': serializer.toJson<String>(pestId),
      'confidencePercent': serializer.toJson<int>(confidencePercent),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  PestHistoryData copyWith({
    String? id,
    String? imagePath,
    String? pestId,
    int? confidencePercent,
    int? createdAtMs,
  }) => PestHistoryData(
    id: id ?? this.id,
    imagePath: imagePath ?? this.imagePath,
    pestId: pestId ?? this.pestId,
    confidencePercent: confidencePercent ?? this.confidencePercent,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  PestHistoryData copyWithCompanion(PestHistoryCompanion data) {
    return PestHistoryData(
      id: data.id.present ? data.id.value : this.id,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      pestId: data.pestId.present ? data.pestId.value : this.pestId,
      confidencePercent: data.confidencePercent.present
          ? data.confidencePercent.value
          : this.confidencePercent,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PestHistoryData(')
          ..write('id: $id, ')
          ..write('imagePath: $imagePath, ')
          ..write('pestId: $pestId, ')
          ..write('confidencePercent: $confidencePercent, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, imagePath, pestId, confidencePercent, createdAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PestHistoryData &&
          other.id == this.id &&
          other.imagePath == this.imagePath &&
          other.pestId == this.pestId &&
          other.confidencePercent == this.confidencePercent &&
          other.createdAtMs == this.createdAtMs);
}

class PestHistoryCompanion extends UpdateCompanion<PestHistoryData> {
  final Value<String> id;
  final Value<String> imagePath;
  final Value<String> pestId;
  final Value<int> confidencePercent;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const PestHistoryCompanion({
    this.id = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.pestId = const Value.absent(),
    this.confidencePercent = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PestHistoryCompanion.insert({
    required String id,
    required String imagePath,
    required String pestId,
    required int confidencePercent,
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       imagePath = Value(imagePath),
       pestId = Value(pestId),
       confidencePercent = Value(confidencePercent),
       createdAtMs = Value(createdAtMs);
  static Insertable<PestHistoryData> custom({
    Expression<String>? id,
    Expression<String>? imagePath,
    Expression<String>? pestId,
    Expression<int>? confidencePercent,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (imagePath != null) 'image_path': imagePath,
      if (pestId != null) 'pest_id': pestId,
      if (confidencePercent != null) 'confidence_percent': confidencePercent,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PestHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? imagePath,
    Value<String>? pestId,
    Value<int>? confidencePercent,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return PestHistoryCompanion(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      pestId: pestId ?? this.pestId,
      confidencePercent: confidencePercent ?? this.confidencePercent,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (pestId.present) {
      map['pest_id'] = Variable<String>(pestId.value);
    }
    if (confidencePercent.present) {
      map['confidence_percent'] = Variable<int>(confidencePercent.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PestHistoryCompanion(')
          ..write('id: $id, ')
          ..write('imagePath: $imagePath, ')
          ..write('pestId: $pestId, ')
          ..write('confidencePercent: $confidencePercent, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PestInfoTable extends PestInfo
    with TableInfo<$PestInfoTable, PestInfoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PestInfoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pestIdMeta = const VerificationMeta('pestId');
  @override
  late final GeneratedColumn<String> pestId = GeneratedColumn<String>(
    'pest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commonNameMeta = const VerificationMeta(
    'commonName',
  );
  @override
  late final GeneratedColumn<String> commonName = GeneratedColumn<String>(
    'common_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scientificNameMeta = const VerificationMeta(
    'scientificName',
  );
  @override
  late final GeneratedColumn<String> scientificName = GeneratedColumn<String>(
    'scientific_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionsJsonMeta = const VerificationMeta(
    'actionsJson',
  );
  @override
  late final GeneratedColumn<String> actionsJson = GeneratedColumn<String>(
    'actions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    pestId,
    locale,
    commonName,
    scientificName,
    summary,
    severity,
    actionsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pest_info';
  @override
  VerificationContext validateIntegrity(
    Insertable<PestInfoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pest_id')) {
      context.handle(
        _pestIdMeta,
        pestId.isAcceptableOrUnknown(data['pest_id']!, _pestIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pestIdMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('common_name')) {
      context.handle(
        _commonNameMeta,
        commonName.isAcceptableOrUnknown(data['common_name']!, _commonNameMeta),
      );
    } else if (isInserting) {
      context.missing(_commonNameMeta);
    }
    if (data.containsKey('scientific_name')) {
      context.handle(
        _scientificNameMeta,
        scientificName.isAcceptableOrUnknown(
          data['scientific_name']!,
          _scientificNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scientificNameMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('actions_json')) {
      context.handle(
        _actionsJsonMeta,
        actionsJson.isAcceptableOrUnknown(
          data['actions_json']!,
          _actionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actionsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pestId, locale};
  @override
  PestInfoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PestInfoData(
      pestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pest_id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      commonName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}common_name'],
      )!,
      scientificName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scientific_name'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      actionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actions_json'],
      )!,
    );
  }

  @override
  $PestInfoTable createAlias(String alias) {
    return $PestInfoTable(attachedDatabase, alias);
  }
}

class PestInfoData extends DataClass implements Insertable<PestInfoData> {
  final String pestId;
  final String locale;
  final String commonName;
  final String scientificName;
  final String summary;
  final String severity;
  final String actionsJson;
  const PestInfoData({
    required this.pestId,
    required this.locale,
    required this.commonName,
    required this.scientificName,
    required this.summary,
    required this.severity,
    required this.actionsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pest_id'] = Variable<String>(pestId);
    map['locale'] = Variable<String>(locale);
    map['common_name'] = Variable<String>(commonName);
    map['scientific_name'] = Variable<String>(scientificName);
    map['summary'] = Variable<String>(summary);
    map['severity'] = Variable<String>(severity);
    map['actions_json'] = Variable<String>(actionsJson);
    return map;
  }

  PestInfoCompanion toCompanion(bool nullToAbsent) {
    return PestInfoCompanion(
      pestId: Value(pestId),
      locale: Value(locale),
      commonName: Value(commonName),
      scientificName: Value(scientificName),
      summary: Value(summary),
      severity: Value(severity),
      actionsJson: Value(actionsJson),
    );
  }

  factory PestInfoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PestInfoData(
      pestId: serializer.fromJson<String>(json['pestId']),
      locale: serializer.fromJson<String>(json['locale']),
      commonName: serializer.fromJson<String>(json['commonName']),
      scientificName: serializer.fromJson<String>(json['scientificName']),
      summary: serializer.fromJson<String>(json['summary']),
      severity: serializer.fromJson<String>(json['severity']),
      actionsJson: serializer.fromJson<String>(json['actionsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pestId': serializer.toJson<String>(pestId),
      'locale': serializer.toJson<String>(locale),
      'commonName': serializer.toJson<String>(commonName),
      'scientificName': serializer.toJson<String>(scientificName),
      'summary': serializer.toJson<String>(summary),
      'severity': serializer.toJson<String>(severity),
      'actionsJson': serializer.toJson<String>(actionsJson),
    };
  }

  PestInfoData copyWith({
    String? pestId,
    String? locale,
    String? commonName,
    String? scientificName,
    String? summary,
    String? severity,
    String? actionsJson,
  }) => PestInfoData(
    pestId: pestId ?? this.pestId,
    locale: locale ?? this.locale,
    commonName: commonName ?? this.commonName,
    scientificName: scientificName ?? this.scientificName,
    summary: summary ?? this.summary,
    severity: severity ?? this.severity,
    actionsJson: actionsJson ?? this.actionsJson,
  );
  PestInfoData copyWithCompanion(PestInfoCompanion data) {
    return PestInfoData(
      pestId: data.pestId.present ? data.pestId.value : this.pestId,
      locale: data.locale.present ? data.locale.value : this.locale,
      commonName: data.commonName.present
          ? data.commonName.value
          : this.commonName,
      scientificName: data.scientificName.present
          ? data.scientificName.value
          : this.scientificName,
      summary: data.summary.present ? data.summary.value : this.summary,
      severity: data.severity.present ? data.severity.value : this.severity,
      actionsJson: data.actionsJson.present
          ? data.actionsJson.value
          : this.actionsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PestInfoData(')
          ..write('pestId: $pestId, ')
          ..write('locale: $locale, ')
          ..write('commonName: $commonName, ')
          ..write('scientificName: $scientificName, ')
          ..write('summary: $summary, ')
          ..write('severity: $severity, ')
          ..write('actionsJson: $actionsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    pestId,
    locale,
    commonName,
    scientificName,
    summary,
    severity,
    actionsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PestInfoData &&
          other.pestId == this.pestId &&
          other.locale == this.locale &&
          other.commonName == this.commonName &&
          other.scientificName == this.scientificName &&
          other.summary == this.summary &&
          other.severity == this.severity &&
          other.actionsJson == this.actionsJson);
}

class PestInfoCompanion extends UpdateCompanion<PestInfoData> {
  final Value<String> pestId;
  final Value<String> locale;
  final Value<String> commonName;
  final Value<String> scientificName;
  final Value<String> summary;
  final Value<String> severity;
  final Value<String> actionsJson;
  final Value<int> rowid;
  const PestInfoCompanion({
    this.pestId = const Value.absent(),
    this.locale = const Value.absent(),
    this.commonName = const Value.absent(),
    this.scientificName = const Value.absent(),
    this.summary = const Value.absent(),
    this.severity = const Value.absent(),
    this.actionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PestInfoCompanion.insert({
    required String pestId,
    required String locale,
    required String commonName,
    required String scientificName,
    required String summary,
    required String severity,
    required String actionsJson,
    this.rowid = const Value.absent(),
  }) : pestId = Value(pestId),
       locale = Value(locale),
       commonName = Value(commonName),
       scientificName = Value(scientificName),
       summary = Value(summary),
       severity = Value(severity),
       actionsJson = Value(actionsJson);
  static Insertable<PestInfoData> custom({
    Expression<String>? pestId,
    Expression<String>? locale,
    Expression<String>? commonName,
    Expression<String>? scientificName,
    Expression<String>? summary,
    Expression<String>? severity,
    Expression<String>? actionsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pestId != null) 'pest_id': pestId,
      if (locale != null) 'locale': locale,
      if (commonName != null) 'common_name': commonName,
      if (scientificName != null) 'scientific_name': scientificName,
      if (summary != null) 'summary': summary,
      if (severity != null) 'severity': severity,
      if (actionsJson != null) 'actions_json': actionsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PestInfoCompanion copyWith({
    Value<String>? pestId,
    Value<String>? locale,
    Value<String>? commonName,
    Value<String>? scientificName,
    Value<String>? summary,
    Value<String>? severity,
    Value<String>? actionsJson,
    Value<int>? rowid,
  }) {
    return PestInfoCompanion(
      pestId: pestId ?? this.pestId,
      locale: locale ?? this.locale,
      commonName: commonName ?? this.commonName,
      scientificName: scientificName ?? this.scientificName,
      summary: summary ?? this.summary,
      severity: severity ?? this.severity,
      actionsJson: actionsJson ?? this.actionsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pestId.present) {
      map['pest_id'] = Variable<String>(pestId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (commonName.present) {
      map['common_name'] = Variable<String>(commonName.value);
    }
    if (scientificName.present) {
      map['scientific_name'] = Variable<String>(scientificName.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (actionsJson.present) {
      map['actions_json'] = Variable<String>(actionsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PestInfoCompanion(')
          ..write('pestId: $pestId, ')
          ..write('locale: $locale, ')
          ..write('commonName: $commonName, ')
          ..write('scientificName: $scientificName, ')
          ..write('summary: $summary, ')
          ..write('severity: $severity, ')
          ..write('actionsJson: $actionsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FarmRecordsTable farmRecords = $FarmRecordsTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $PestHistoryTable pestHistory = $PestHistoryTable(this);
  late final $PestInfoTable pestInfo = $PestInfoTable(this);
  late final Index pestHistoryCreatedAtMs = Index(
    'pest_history_created_at_ms',
    'CREATE INDEX pest_history_created_at_ms ON pest_history (created_at_ms DESC)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    farmRecords,
    outboxEntries,
    appSettings,
    pestHistory,
    pestInfo,
    pestHistoryCreatedAtMs,
  ];
}

typedef $$FarmRecordsTableCreateCompanionBuilder =
    FarmRecordsCompanion Function({
      required String id,
      required String note,
      required int updatedAtMs,
      required String syncState,
      Value<String?> serverNote,
      Value<int> rowid,
    });
typedef $$FarmRecordsTableUpdateCompanionBuilder =
    FarmRecordsCompanion Function({
      Value<String> id,
      Value<String> note,
      Value<int> updatedAtMs,
      Value<String> syncState,
      Value<String?> serverNote,
      Value<int> rowid,
    });

class $$FarmRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FarmRecordsTable> {
  $$FarmRecordsTableFilterComposer({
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

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverNote => $composableBuilder(
    column: $table.serverNote,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FarmRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FarmRecordsTable> {
  $$FarmRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverNote => $composableBuilder(
    column: $table.serverNote,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FarmRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FarmRecordsTable> {
  $$FarmRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get serverNote => $composableBuilder(
    column: $table.serverNote,
    builder: (column) => column,
  );
}

class $$FarmRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FarmRecordsTable,
          FarmRecord,
          $$FarmRecordsTableFilterComposer,
          $$FarmRecordsTableOrderingComposer,
          $$FarmRecordsTableAnnotationComposer,
          $$FarmRecordsTableCreateCompanionBuilder,
          $$FarmRecordsTableUpdateCompanionBuilder,
          (
            FarmRecord,
            BaseReferences<_$AppDatabase, $FarmRecordsTable, FarmRecord>,
          ),
          FarmRecord,
          PrefetchHooks Function()
        > {
  $$FarmRecordsTableTableManager(_$AppDatabase db, $FarmRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FarmRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FarmRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FarmRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> serverNote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmRecordsCompanion(
                id: id,
                note: note,
                updatedAtMs: updatedAtMs,
                syncState: syncState,
                serverNote: serverNote,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String note,
                required int updatedAtMs,
                required String syncState,
                Value<String?> serverNote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmRecordsCompanion.insert(
                id: id,
                note: note,
                updatedAtMs: updatedAtMs,
                syncState: syncState,
                serverNote: serverNote,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FarmRecordsTable, FarmRecord>(table),
                  BaseReferences<_$AppDatabase, $FarmRecordsTable, FarmRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FarmRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FarmRecordsTable,
      FarmRecord,
      $$FarmRecordsTableFilterComposer,
      $$FarmRecordsTableOrderingComposer,
      $$FarmRecordsTableAnnotationComposer,
      $$FarmRecordsTableCreateCompanionBuilder,
      $$FarmRecordsTableUpdateCompanionBuilder,
      (
        FarmRecord,
        BaseReferences<_$AppDatabase, $FarmRecordsTable, FarmRecord>,
      ),
      FarmRecord,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      required String entityType,
      required String entityId,
      required String action,
      required String payloadJson,
      required int revision,
      required String syncState,
      Value<String?> serverPayloadJson,
      Value<int> rowid,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<String> entityType,
      Value<String> entityId,
      Value<String> action,
      Value<String> payloadJson,
      Value<int> revision,
      Value<String> syncState,
      Value<String?> serverPayloadJson,
      Value<int> rowid,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverPayloadJson => $composableBuilder(
    column: $table.serverPayloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverPayloadJson => $composableBuilder(
    column: $table.serverPayloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get serverPayloadJson => $composableBuilder(
    column: $table.serverPayloadJson,
    builder: (column) => column,
  );
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$AppDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> serverPayloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEntriesCompanion(
                entityType: entityType,
                entityId: entityId,
                action: action,
                payloadJson: payloadJson,
                revision: revision,
                syncState: syncState,
                serverPayloadJson: serverPayloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entityType,
                required String entityId,
                required String action,
                required String payloadJson,
                required int revision,
                required String syncState,
                Value<String?> serverPayloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEntriesCompanion.insert(
                entityType: entityType,
                entityId: entityId,
                action: action,
                payloadJson: payloadJson,
                revision: revision,
                syncState: syncState,
                serverPayloadJson: serverPayloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEntriesTable, OutboxEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxEntriesTable,
                    OutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$PestHistoryTableCreateCompanionBuilder =
    PestHistoryCompanion Function({
      required String id,
      required String imagePath,
      required String pestId,
      required int confidencePercent,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$PestHistoryTableUpdateCompanionBuilder =
    PestHistoryCompanion Function({
      Value<String> id,
      Value<String> imagePath,
      Value<String> pestId,
      Value<int> confidencePercent,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

class $$PestHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PestHistoryTable> {
  $$PestHistoryTableFilterComposer({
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

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pestId => $composableBuilder(
    column: $table.pestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confidencePercent => $composableBuilder(
    column: $table.confidencePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PestHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $PestHistoryTable> {
  $$PestHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pestId => $composableBuilder(
    column: $table.pestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confidencePercent => $composableBuilder(
    column: $table.confidencePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PestHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PestHistoryTable> {
  $$PestHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get pestId =>
      $composableBuilder(column: $table.pestId, builder: (column) => column);

  GeneratedColumn<int> get confidencePercent => $composableBuilder(
    column: $table.confidencePercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$PestHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PestHistoryTable,
          PestHistoryData,
          $$PestHistoryTableFilterComposer,
          $$PestHistoryTableOrderingComposer,
          $$PestHistoryTableAnnotationComposer,
          $$PestHistoryTableCreateCompanionBuilder,
          $$PestHistoryTableUpdateCompanionBuilder,
          (
            PestHistoryData,
            BaseReferences<_$AppDatabase, $PestHistoryTable, PestHistoryData>,
          ),
          PestHistoryData,
          PrefetchHooks Function()
        > {
  $$PestHistoryTableTableManager(_$AppDatabase db, $PestHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PestHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PestHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PestHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<String> pestId = const Value.absent(),
                Value<int> confidencePercent = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PestHistoryCompanion(
                id: id,
                imagePath: imagePath,
                pestId: pestId,
                confidencePercent: confidencePercent,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String imagePath,
                required String pestId,
                required int confidencePercent,
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => PestHistoryCompanion.insert(
                id: id,
                imagePath: imagePath,
                pestId: pestId,
                confidencePercent: confidencePercent,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PestHistoryTable, PestHistoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PestHistoryTable,
                    PestHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PestHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PestHistoryTable,
      PestHistoryData,
      $$PestHistoryTableFilterComposer,
      $$PestHistoryTableOrderingComposer,
      $$PestHistoryTableAnnotationComposer,
      $$PestHistoryTableCreateCompanionBuilder,
      $$PestHistoryTableUpdateCompanionBuilder,
      (
        PestHistoryData,
        BaseReferences<_$AppDatabase, $PestHistoryTable, PestHistoryData>,
      ),
      PestHistoryData,
      PrefetchHooks Function()
    >;
typedef $$PestInfoTableCreateCompanionBuilder = PestInfoCompanion Function({
  required String pestId,
  required String locale,
  required String commonName,
  required String scientificName,
  required String summary,
  required String severity,
  required String actionsJson,
  Value<int> rowid,
});
typedef $$PestInfoTableUpdateCompanionBuilder = PestInfoCompanion Function({
  Value<String> pestId,
  Value<String> locale,
  Value<String> commonName,
  Value<String> scientificName,
  Value<String> summary,
  Value<String> severity,
  Value<String> actionsJson,
  Value<int> rowid,
});

class $$PestInfoTableFilterComposer
    extends Composer<_$AppDatabase, $PestInfoTable> {
  $$PestInfoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pestId => $composableBuilder(
    column: $table.pestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commonName => $composableBuilder(
    column: $table.commonName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scientificName => $composableBuilder(
    column: $table.scientificName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionsJson => $composableBuilder(
    column: $table.actionsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PestInfoTableOrderingComposer
    extends Composer<_$AppDatabase, $PestInfoTable> {
  $$PestInfoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pestId => $composableBuilder(
    column: $table.pestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commonName => $composableBuilder(
    column: $table.commonName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scientificName => $composableBuilder(
    column: $table.scientificName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionsJson => $composableBuilder(
    column: $table.actionsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PestInfoTableAnnotationComposer
    extends Composer<_$AppDatabase, $PestInfoTable> {
  $$PestInfoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pestId =>
      $composableBuilder(column: $table.pestId, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get commonName => $composableBuilder(
    column: $table.commonName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scientificName => $composableBuilder(
    column: $table.scientificName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get actionsJson => $composableBuilder(
    column: $table.actionsJson,
    builder: (column) => column,
  );
}

class $$PestInfoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PestInfoTable,
          PestInfoData,
          $$PestInfoTableFilterComposer,
          $$PestInfoTableOrderingComposer,
          $$PestInfoTableAnnotationComposer,
          $$PestInfoTableCreateCompanionBuilder,
          $$PestInfoTableUpdateCompanionBuilder,
          (
            PestInfoData,
            BaseReferences<_$AppDatabase, $PestInfoTable, PestInfoData>,
          ),
          PestInfoData,
          PrefetchHooks Function()
        > {
  $$PestInfoTableTableManager(_$AppDatabase db, $PestInfoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PestInfoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PestInfoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PestInfoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> pestId = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> commonName = const Value.absent(),
                Value<String> scientificName = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String> actionsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PestInfoCompanion(
                pestId: pestId,
                locale: locale,
                commonName: commonName,
                scientificName: scientificName,
                summary: summary,
                severity: severity,
                actionsJson: actionsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String pestId,
                required String locale,
                required String commonName,
                required String scientificName,
                required String summary,
                required String severity,
                required String actionsJson,
                Value<int> rowid = const Value.absent(),
              }) => PestInfoCompanion.insert(
                pestId: pestId,
                locale: locale,
                commonName: commonName,
                scientificName: scientificName,
                summary: summary,
                severity: severity,
                actionsJson: actionsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PestInfoTable, PestInfoData>(table),
                  BaseReferences<_$AppDatabase, $PestInfoTable, PestInfoData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PestInfoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PestInfoTable,
      PestInfoData,
      $$PestInfoTableFilterComposer,
      $$PestInfoTableOrderingComposer,
      $$PestInfoTableAnnotationComposer,
      $$PestInfoTableCreateCompanionBuilder,
      $$PestInfoTableUpdateCompanionBuilder,
      (
        PestInfoData,
        BaseReferences<_$AppDatabase, $PestInfoTable, PestInfoData>,
      ),
      PestInfoData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FarmRecordsTableTableManager get farmRecords =>
      $$FarmRecordsTableTableManager(_db, _db.farmRecords);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$PestHistoryTableTableManager get pestHistory =>
      $$PestHistoryTableTableManager(_db, _db.pestHistory);
  $$PestInfoTableTableManager get pestInfo =>
      $$PestInfoTableTableManager(_db, _db.pestInfo);
}
