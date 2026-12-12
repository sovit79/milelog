// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TripsTable extends Trips with TableInfo<$TripsTable, TripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMilesMeta = const VerificationMeta(
    'distanceMiles',
  );
  @override
  late final GeneratedColumn<double> distanceMiles = GeneratedColumn<double>(
    'distance_miles',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routePolylineMeta = const VerificationMeta(
    'routePolyline',
  );
  @override
  late final GeneratedColumn<String> routePolyline = GeneratedColumn<String>(
    'route_polyline',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLatMeta = const VerificationMeta(
    'startLat',
  );
  @override
  late final GeneratedColumn<double> startLat = GeneratedColumn<double>(
    'start_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startLngMeta = const VerificationMeta(
    'startLng',
  );
  @override
  late final GeneratedColumn<double> startLng = GeneratedColumn<double>(
    'start_lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endLatMeta = const VerificationMeta('endLat');
  @override
  late final GeneratedColumn<double> endLat = GeneratedColumn<double>(
    'end_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endLngMeta = const VerificationMeta('endLng');
  @override
  late final GeneratedColumn<double> endLng = GeneratedColumn<double>(
    'end_lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAddressMeta = const VerificationMeta(
    'startAddress',
  );
  @override
  late final GeneratedColumn<String> startAddress = GeneratedColumn<String>(
    'start_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endAddressMeta = const VerificationMeta(
    'endAddress',
  );
  @override
  late final GeneratedColumn<String> endAddress = GeneratedColumn<String>(
    'end_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TripCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('unclassified'),
      ).withConverter<TripCategory>($TripsTable.$convertercategory);
  static const VerificationMeta _purposeNoteMeta = const VerificationMeta(
    'purposeNote',
  );
  @override
  late final GeneratedColumn<String> purposeNote = GeneratedColumn<String>(
    'purpose_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratePerMileMeta = const VerificationMeta(
    'ratePerMile',
  );
  @override
  late final GeneratedColumn<double> ratePerMile = GeneratedColumn<double>(
    'rate_per_mile',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deductionUsdMeta = const VerificationMeta(
    'deductionUsd',
  );
  @override
  late final GeneratedColumn<double> deductionUsd = GeneratedColumn<double>(
    'deduction_usd',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DetectionSource, String>
  detectionSource = GeneratedColumn<String>(
    'detection_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('activity'),
  ).withConverter<DetectionSource>($TripsTable.$converterdetectionSource);
  static const VerificationMeta _autoClassifiedMeta = const VerificationMeta(
    'autoClassified',
  );
  @override
  late final GeneratedColumn<bool> autoClassified = GeneratedColumn<bool>(
    'auto_classified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_classified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    distanceMiles,
    routePolyline,
    startLat,
    startLng,
    endLat,
    endLng,
    startAddress,
    endAddress,
    category,
    purposeNote,
    ratePerMile,
    deductionUsd,
    detectionSource,
    autoClassified,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('distance_miles')) {
      context.handle(
        _distanceMilesMeta,
        distanceMiles.isAcceptableOrUnknown(
          data['distance_miles']!,
          _distanceMilesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMilesMeta);
    }
    if (data.containsKey('route_polyline')) {
      context.handle(
        _routePolylineMeta,
        routePolyline.isAcceptableOrUnknown(
          data['route_polyline']!,
          _routePolylineMeta,
        ),
      );
    }
    if (data.containsKey('start_lat')) {
      context.handle(
        _startLatMeta,
        startLat.isAcceptableOrUnknown(data['start_lat']!, _startLatMeta),
      );
    } else if (isInserting) {
      context.missing(_startLatMeta);
    }
    if (data.containsKey('start_lng')) {
      context.handle(
        _startLngMeta,
        startLng.isAcceptableOrUnknown(data['start_lng']!, _startLngMeta),
      );
    } else if (isInserting) {
      context.missing(_startLngMeta);
    }
    if (data.containsKey('end_lat')) {
      context.handle(
        _endLatMeta,
        endLat.isAcceptableOrUnknown(data['end_lat']!, _endLatMeta),
      );
    } else if (isInserting) {
      context.missing(_endLatMeta);
    }
    if (data.containsKey('end_lng')) {
      context.handle(
        _endLngMeta,
        endLng.isAcceptableOrUnknown(data['end_lng']!, _endLngMeta),
      );
    } else if (isInserting) {
      context.missing(_endLngMeta);
    }
    if (data.containsKey('start_address')) {
      context.handle(
        _startAddressMeta,
        startAddress.isAcceptableOrUnknown(
          data['start_address']!,
          _startAddressMeta,
        ),
      );
    }
    if (data.containsKey('end_address')) {
      context.handle(
        _endAddressMeta,
        endAddress.isAcceptableOrUnknown(data['end_address']!, _endAddressMeta),
      );
    }
    if (data.containsKey('purpose_note')) {
      context.handle(
        _purposeNoteMeta,
        purposeNote.isAcceptableOrUnknown(
          data['purpose_note']!,
          _purposeNoteMeta,
        ),
      );
    }
    if (data.containsKey('rate_per_mile')) {
      context.handle(
        _ratePerMileMeta,
        ratePerMile.isAcceptableOrUnknown(
          data['rate_per_mile']!,
          _ratePerMileMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ratePerMileMeta);
    }
    if (data.containsKey('deduction_usd')) {
      context.handle(
        _deductionUsdMeta,
        deductionUsd.isAcceptableOrUnknown(
          data['deduction_usd']!,
          _deductionUsdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deductionUsdMeta);
    }
    if (data.containsKey('auto_classified')) {
      context.handle(
        _autoClassifiedMeta,
        autoClassified.isAcceptableOrUnknown(
          data['auto_classified']!,
          _autoClassifiedMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      )!,
      distanceMiles: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_miles'],
      )!,
      routePolyline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_polyline'],
      ),
      startLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lat'],
      )!,
      startLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lng'],
      )!,
      endLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_lat'],
      )!,
      endLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_lng'],
      )!,
      startAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_address'],
      ),
      endAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_address'],
      ),
      category: $TripsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      purposeNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose_note'],
      ),
      ratePerMile: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_per_mile'],
      )!,
      deductionUsd: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}deduction_usd'],
      )!,
      detectionSource: $TripsTable.$converterdetectionSource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}detection_source'],
        )!,
      ),
      autoClassified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_classified'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $TripsTable createAlias(String alias) {
    return $TripsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TripCategory, String, String> $convertercategory =
      const EnumNameConverter<TripCategory>(TripCategory.values);
  static JsonTypeConverter2<DetectionSource, String, String>
  $converterdetectionSource = const EnumNameConverter<DetectionSource>(
    DetectionSource.values,
  );
}

class TripRow extends DataClass implements Insertable<TripRow> {
  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceMiles;

  /// Encoded polyline of the whole route (~40 bytes/fix). Null for manual trips.
  final String? routePolyline;
  final double startLat;
  final double startLng;
  final double endLat;
  final double endLng;

  /// Geocoded lazily: only the two endpoints are reverse-geocoded, so we never
  /// pay per-point map API cost.
  final String? startAddress;
  final String? endAddress;
  final TripCategory category;
  final String? purposeNote;

  /// Rate that was actually applied when the trip was written.
  final double ratePerMile;
  final double deductionUsd;
  final DetectionSource detectionSource;

  /// True when a saved-place rule picked the category (user can still override).
  final bool autoClassified;

  /// Null = not backed up yet.
  final DateTime? syncedAt;
  const TripRow({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.distanceMiles,
    this.routePolyline,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    this.startAddress,
    this.endAddress,
    required this.category,
    this.purposeNote,
    required this.ratePerMile,
    required this.deductionUsd,
    required this.detectionSource,
    required this.autoClassified,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['ended_at'] = Variable<DateTime>(endedAt);
    map['distance_miles'] = Variable<double>(distanceMiles);
    if (!nullToAbsent || routePolyline != null) {
      map['route_polyline'] = Variable<String>(routePolyline);
    }
    map['start_lat'] = Variable<double>(startLat);
    map['start_lng'] = Variable<double>(startLng);
    map['end_lat'] = Variable<double>(endLat);
    map['end_lng'] = Variable<double>(endLng);
    if (!nullToAbsent || startAddress != null) {
      map['start_address'] = Variable<String>(startAddress);
    }
    if (!nullToAbsent || endAddress != null) {
      map['end_address'] = Variable<String>(endAddress);
    }
    {
      map['category'] = Variable<String>(
        $TripsTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || purposeNote != null) {
      map['purpose_note'] = Variable<String>(purposeNote);
    }
    map['rate_per_mile'] = Variable<double>(ratePerMile);
    map['deduction_usd'] = Variable<double>(deductionUsd);
    {
      map['detection_source'] = Variable<String>(
        $TripsTable.$converterdetectionSource.toSql(detectionSource),
      );
    }
    map['auto_classified'] = Variable<bool>(autoClassified);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      distanceMiles: Value(distanceMiles),
      routePolyline: routePolyline == null && nullToAbsent
          ? const Value.absent()
          : Value(routePolyline),
      startLat: Value(startLat),
      startLng: Value(startLng),
      endLat: Value(endLat),
      endLng: Value(endLng),
      startAddress: startAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(startAddress),
      endAddress: endAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(endAddress),
      category: Value(category),
      purposeNote: purposeNote == null && nullToAbsent
          ? const Value.absent()
          : Value(purposeNote),
      ratePerMile: Value(ratePerMile),
      deductionUsd: Value(deductionUsd),
      detectionSource: Value(detectionSource),
      autoClassified: Value(autoClassified),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory TripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRow(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
      distanceMiles: serializer.fromJson<double>(json['distanceMiles']),
      routePolyline: serializer.fromJson<String?>(json['routePolyline']),
      startLat: serializer.fromJson<double>(json['startLat']),
      startLng: serializer.fromJson<double>(json['startLng']),
      endLat: serializer.fromJson<double>(json['endLat']),
      endLng: serializer.fromJson<double>(json['endLng']),
      startAddress: serializer.fromJson<String?>(json['startAddress']),
      endAddress: serializer.fromJson<String?>(json['endAddress']),
      category: $TripsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      purposeNote: serializer.fromJson<String?>(json['purposeNote']),
      ratePerMile: serializer.fromJson<double>(json['ratePerMile']),
      deductionUsd: serializer.fromJson<double>(json['deductionUsd']),
      detectionSource: $TripsTable.$converterdetectionSource.fromJson(
        serializer.fromJson<String>(json['detectionSource']),
      ),
      autoClassified: serializer.fromJson<bool>(json['autoClassified']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime>(endedAt),
      'distanceMiles': serializer.toJson<double>(distanceMiles),
      'routePolyline': serializer.toJson<String?>(routePolyline),
      'startLat': serializer.toJson<double>(startLat),
      'startLng': serializer.toJson<double>(startLng),
      'endLat': serializer.toJson<double>(endLat),
      'endLng': serializer.toJson<double>(endLng),
      'startAddress': serializer.toJson<String?>(startAddress),
      'endAddress': serializer.toJson<String?>(endAddress),
      'category': serializer.toJson<String>(
        $TripsTable.$convertercategory.toJson(category),
      ),
      'purposeNote': serializer.toJson<String?>(purposeNote),
      'ratePerMile': serializer.toJson<double>(ratePerMile),
      'deductionUsd': serializer.toJson<double>(deductionUsd),
      'detectionSource': serializer.toJson<String>(
        $TripsTable.$converterdetectionSource.toJson(detectionSource),
      ),
      'autoClassified': serializer.toJson<bool>(autoClassified),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  TripRow copyWith({
    String? id,
    DateTime? startedAt,
    DateTime? endedAt,
    double? distanceMiles,
    Value<String?> routePolyline = const Value.absent(),
    double? startLat,
    double? startLng,
    double? endLat,
    double? endLng,
    Value<String?> startAddress = const Value.absent(),
    Value<String?> endAddress = const Value.absent(),
    TripCategory? category,
    Value<String?> purposeNote = const Value.absent(),
    double? ratePerMile,
    double? deductionUsd,
    DetectionSource? detectionSource,
    bool? autoClassified,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => TripRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    distanceMiles: distanceMiles ?? this.distanceMiles,
    routePolyline: routePolyline.present
        ? routePolyline.value
        : this.routePolyline,
    startLat: startLat ?? this.startLat,
    startLng: startLng ?? this.startLng,
    endLat: endLat ?? this.endLat,
    endLng: endLng ?? this.endLng,
    startAddress: startAddress.present ? startAddress.value : this.startAddress,
    endAddress: endAddress.present ? endAddress.value : this.endAddress,
    category: category ?? this.category,
    purposeNote: purposeNote.present ? purposeNote.value : this.purposeNote,
    ratePerMile: ratePerMile ?? this.ratePerMile,
    deductionUsd: deductionUsd ?? this.deductionUsd,
    detectionSource: detectionSource ?? this.detectionSource,
    autoClassified: autoClassified ?? this.autoClassified,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  TripRow copyWithCompanion(TripsCompanion data) {
    return TripRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      distanceMiles: data.distanceMiles.present
          ? data.distanceMiles.value
          : this.distanceMiles,
      routePolyline: data.routePolyline.present
          ? data.routePolyline.value
          : this.routePolyline,
      startLat: data.startLat.present ? data.startLat.value : this.startLat,
      startLng: data.startLng.present ? data.startLng.value : this.startLng,
      endLat: data.endLat.present ? data.endLat.value : this.endLat,
      endLng: data.endLng.present ? data.endLng.value : this.endLng,
      startAddress: data.startAddress.present
          ? data.startAddress.value
          : this.startAddress,
      endAddress: data.endAddress.present
          ? data.endAddress.value
          : this.endAddress,
      category: data.category.present ? data.category.value : this.category,
      purposeNote: data.purposeNote.present
          ? data.purposeNote.value
          : this.purposeNote,
      ratePerMile: data.ratePerMile.present
          ? data.ratePerMile.value
          : this.ratePerMile,
      deductionUsd: data.deductionUsd.present
          ? data.deductionUsd.value
          : this.deductionUsd,
      detectionSource: data.detectionSource.present
          ? data.detectionSource.value
          : this.detectionSource,
      autoClassified: data.autoClassified.present
          ? data.autoClassified.value
          : this.autoClassified,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceMiles: $distanceMiles, ')
          ..write('routePolyline: $routePolyline, ')
          ..write('startLat: $startLat, ')
          ..write('startLng: $startLng, ')
          ..write('endLat: $endLat, ')
          ..write('endLng: $endLng, ')
          ..write('startAddress: $startAddress, ')
          ..write('endAddress: $endAddress, ')
          ..write('category: $category, ')
          ..write('purposeNote: $purposeNote, ')
          ..write('ratePerMile: $ratePerMile, ')
          ..write('deductionUsd: $deductionUsd, ')
          ..write('detectionSource: $detectionSource, ')
          ..write('autoClassified: $autoClassified, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    endedAt,
    distanceMiles,
    routePolyline,
    startLat,
    startLng,
    endLat,
    endLng,
    startAddress,
    endAddress,
    category,
    purposeNote,
    ratePerMile,
    deductionUsd,
    detectionSource,
    autoClassified,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.distanceMiles == this.distanceMiles &&
          other.routePolyline == this.routePolyline &&
          other.startLat == this.startLat &&
          other.startLng == this.startLng &&
          other.endLat == this.endLat &&
          other.endLng == this.endLng &&
          other.startAddress == this.startAddress &&
          other.endAddress == this.endAddress &&
          other.category == this.category &&
          other.purposeNote == this.purposeNote &&
          other.ratePerMile == this.ratePerMile &&
          other.deductionUsd == this.deductionUsd &&
          other.detectionSource == this.detectionSource &&
          other.autoClassified == this.autoClassified &&
          other.syncedAt == this.syncedAt);
}

class TripsCompanion extends UpdateCompanion<TripRow> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime> endedAt;
  final Value<double> distanceMiles;
  final Value<String?> routePolyline;
  final Value<double> startLat;
  final Value<double> startLng;
  final Value<double> endLat;
  final Value<double> endLng;
  final Value<String?> startAddress;
  final Value<String?> endAddress;
  final Value<TripCategory> category;
  final Value<String?> purposeNote;
  final Value<double> ratePerMile;
  final Value<double> deductionUsd;
  final Value<DetectionSource> detectionSource;
  final Value<bool> autoClassified;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceMiles = const Value.absent(),
    this.routePolyline = const Value.absent(),
    this.startLat = const Value.absent(),
    this.startLng = const Value.absent(),
    this.endLat = const Value.absent(),
    this.endLng = const Value.absent(),
    this.startAddress = const Value.absent(),
    this.endAddress = const Value.absent(),
    this.category = const Value.absent(),
    this.purposeNote = const Value.absent(),
    this.ratePerMile = const Value.absent(),
    this.deductionUsd = const Value.absent(),
    this.detectionSource = const Value.absent(),
    this.autoClassified = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripsCompanion.insert({
    required String id,
    required DateTime startedAt,
    required DateTime endedAt,
    required double distanceMiles,
    this.routePolyline = const Value.absent(),
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    this.startAddress = const Value.absent(),
    this.endAddress = const Value.absent(),
    this.category = const Value.absent(),
    this.purposeNote = const Value.absent(),
    required double ratePerMile,
    required double deductionUsd,
    this.detectionSource = const Value.absent(),
    this.autoClassified = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       distanceMiles = Value(distanceMiles),
       startLat = Value(startLat),
       startLng = Value(startLng),
       endLat = Value(endLat),
       endLng = Value(endLng),
       ratePerMile = Value(ratePerMile),
       deductionUsd = Value(deductionUsd);
  static Insertable<TripRow> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? distanceMiles,
    Expression<String>? routePolyline,
    Expression<double>? startLat,
    Expression<double>? startLng,
    Expression<double>? endLat,
    Expression<double>? endLng,
    Expression<String>? startAddress,
    Expression<String>? endAddress,
    Expression<String>? category,
    Expression<String>? purposeNote,
    Expression<double>? ratePerMile,
    Expression<double>? deductionUsd,
    Expression<String>? detectionSource,
    Expression<bool>? autoClassified,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (distanceMiles != null) 'distance_miles': distanceMiles,
      if (routePolyline != null) 'route_polyline': routePolyline,
      if (startLat != null) 'start_lat': startLat,
      if (startLng != null) 'start_lng': startLng,
      if (endLat != null) 'end_lat': endLat,
      if (endLng != null) 'end_lng': endLng,
      if (startAddress != null) 'start_address': startAddress,
      if (endAddress != null) 'end_address': endAddress,
      if (category != null) 'category': category,
      if (purposeNote != null) 'purpose_note': purposeNote,
      if (ratePerMile != null) 'rate_per_mile': ratePerMile,
      if (deductionUsd != null) 'deduction_usd': deductionUsd,
      if (detectionSource != null) 'detection_source': detectionSource,
      if (autoClassified != null) 'auto_classified': autoClassified,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime>? endedAt,
    Value<double>? distanceMiles,
    Value<String?>? routePolyline,
    Value<double>? startLat,
    Value<double>? startLng,
    Value<double>? endLat,
    Value<double>? endLng,
    Value<String?>? startAddress,
    Value<String?>? endAddress,
    Value<TripCategory>? category,
    Value<String?>? purposeNote,
    Value<double>? ratePerMile,
    Value<double>? deductionUsd,
    Value<DetectionSource>? detectionSource,
    Value<bool>? autoClassified,
    Value<DateTime?>? syncedAt,
    Value<int>? rowid,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceMiles: distanceMiles ?? this.distanceMiles,
      routePolyline: routePolyline ?? this.routePolyline,
      startLat: startLat ?? this.startLat,
      startLng: startLng ?? this.startLng,
      endLat: endLat ?? this.endLat,
      endLng: endLng ?? this.endLng,
      startAddress: startAddress ?? this.startAddress,
      endAddress: endAddress ?? this.endAddress,
      category: category ?? this.category,
      purposeNote: purposeNote ?? this.purposeNote,
      ratePerMile: ratePerMile ?? this.ratePerMile,
      deductionUsd: deductionUsd ?? this.deductionUsd,
      detectionSource: detectionSource ?? this.detectionSource,
      autoClassified: autoClassified ?? this.autoClassified,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (distanceMiles.present) {
      map['distance_miles'] = Variable<double>(distanceMiles.value);
    }
    if (routePolyline.present) {
      map['route_polyline'] = Variable<String>(routePolyline.value);
    }
    if (startLat.present) {
      map['start_lat'] = Variable<double>(startLat.value);
    }
    if (startLng.present) {
      map['start_lng'] = Variable<double>(startLng.value);
    }
    if (endLat.present) {
      map['end_lat'] = Variable<double>(endLat.value);
    }
    if (endLng.present) {
      map['end_lng'] = Variable<double>(endLng.value);
    }
    if (startAddress.present) {
      map['start_address'] = Variable<String>(startAddress.value);
    }
    if (endAddress.present) {
      map['end_address'] = Variable<String>(endAddress.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $TripsTable.$convertercategory.toSql(category.value),
      );
    }
    if (purposeNote.present) {
      map['purpose_note'] = Variable<String>(purposeNote.value);
    }
    if (ratePerMile.present) {
      map['rate_per_mile'] = Variable<double>(ratePerMile.value);
    }
    if (deductionUsd.present) {
      map['deduction_usd'] = Variable<double>(deductionUsd.value);
    }
    if (detectionSource.present) {
      map['detection_source'] = Variable<String>(
        $TripsTable.$converterdetectionSource.toSql(detectionSource.value),
      );
    }
    if (autoClassified.present) {
      map['auto_classified'] = Variable<bool>(autoClassified.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceMiles: $distanceMiles, ')
          ..write('routePolyline: $routePolyline, ')
          ..write('startLat: $startLat, ')
          ..write('startLng: $startLng, ')
          ..write('endLat: $endLat, ')
          ..write('endLng: $endLng, ')
          ..write('startAddress: $startAddress, ')
          ..write('endAddress: $endAddress, ')
          ..write('category: $category, ')
          ..write('purposeNote: $purposeNote, ')
          ..write('ratePerMile: $ratePerMile, ')
          ..write('deductionUsd: $deductionUsd, ')
          ..write('detectionSource: $detectionSource, ')
          ..write('autoClassified: $autoClassified, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedPlacesTable extends SavedPlaces
    with TableInfo<$SavedPlacesTable, SavedPlaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedPlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _radiusMetersMeta = const VerificationMeta(
    'radiusMeters',
  );
  @override
  late final GeneratedColumn<double> radiusMeters = GeneratedColumn<double>(
    'radius_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(150),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TripCategory, String>
  defaultCategory = GeneratedColumn<String>(
    'default_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TripCategory>($SavedPlacesTable.$converterdefaultCategory);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    lat,
    lng,
    radiusMeters,
    defaultCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_places';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedPlaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('radius_meters')) {
      context.handle(
        _radiusMetersMeta,
        radiusMeters.isAcceptableOrUnknown(
          data['radius_meters']!,
          _radiusMetersMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedPlaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedPlaceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      radiusMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}radius_meters'],
      )!,
      defaultCategory: $SavedPlacesTable.$converterdefaultCategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_category'],
        )!,
      ),
    );
  }

  @override
  $SavedPlacesTable createAlias(String alias) {
    return $SavedPlacesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TripCategory, String, String>
  $converterdefaultCategory = const EnumNameConverter<TripCategory>(
    TripCategory.values,
  );
}

class SavedPlaceRow extends DataClass implements Insertable<SavedPlaceRow> {
  final int id;
  final String name;
  final double lat;
  final double lng;
  final double radiusMeters;
  final TripCategory defaultCategory;
  const SavedPlaceRow({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.radiusMeters,
    required this.defaultCategory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['radius_meters'] = Variable<double>(radiusMeters);
    {
      map['default_category'] = Variable<String>(
        $SavedPlacesTable.$converterdefaultCategory.toSql(defaultCategory),
      );
    }
    return map;
  }

  SavedPlacesCompanion toCompanion(bool nullToAbsent) {
    return SavedPlacesCompanion(
      id: Value(id),
      name: Value(name),
      lat: Value(lat),
      lng: Value(lng),
      radiusMeters: Value(radiusMeters),
      defaultCategory: Value(defaultCategory),
    );
  }

  factory SavedPlaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedPlaceRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      radiusMeters: serializer.fromJson<double>(json['radiusMeters']),
      defaultCategory: $SavedPlacesTable.$converterdefaultCategory.fromJson(
        serializer.fromJson<String>(json['defaultCategory']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'radiusMeters': serializer.toJson<double>(radiusMeters),
      'defaultCategory': serializer.toJson<String>(
        $SavedPlacesTable.$converterdefaultCategory.toJson(defaultCategory),
      ),
    };
  }

  SavedPlaceRow copyWith({
    int? id,
    String? name,
    double? lat,
    double? lng,
    double? radiusMeters,
    TripCategory? defaultCategory,
  }) => SavedPlaceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    defaultCategory: defaultCategory ?? this.defaultCategory,
  );
  SavedPlaceRow copyWithCompanion(SavedPlacesCompanion data) {
    return SavedPlaceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      radiusMeters: data.radiusMeters.present
          ? data.radiusMeters.value
          : this.radiusMeters,
      defaultCategory: data.defaultCategory.present
          ? data.defaultCategory.value
          : this.defaultCategory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedPlaceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('radiusMeters: $radiusMeters, ')
          ..write('defaultCategory: $defaultCategory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, lat, lng, radiusMeters, defaultCategory);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedPlaceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.radiusMeters == this.radiusMeters &&
          other.defaultCategory == this.defaultCategory);
}

class SavedPlacesCompanion extends UpdateCompanion<SavedPlaceRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double> radiusMeters;
  final Value<TripCategory> defaultCategory;
  const SavedPlacesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.radiusMeters = const Value.absent(),
    this.defaultCategory = const Value.absent(),
  });
  SavedPlacesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double lat,
    required double lng,
    this.radiusMeters = const Value.absent(),
    required TripCategory defaultCategory,
  }) : name = Value(name),
       lat = Value(lat),
       lng = Value(lng),
       defaultCategory = Value(defaultCategory);
  static Insertable<SavedPlaceRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? radiusMeters,
    Expression<String>? defaultCategory,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (radiusMeters != null) 'radius_meters': radiusMeters,
      if (defaultCategory != null) 'default_category': defaultCategory,
    });
  }

  SavedPlacesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? lat,
    Value<double>? lng,
    Value<double>? radiusMeters,
    Value<TripCategory>? defaultCategory,
  }) {
    return SavedPlacesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      defaultCategory: defaultCategory ?? this.defaultCategory,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (radiusMeters.present) {
      map['radius_meters'] = Variable<double>(radiusMeters.value);
    }
    if (defaultCategory.present) {
      map['default_category'] = Variable<String>(
        $SavedPlacesTable.$converterdefaultCategory.toSql(
          defaultCategory.value,
        ),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedPlacesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('radiusMeters: $radiusMeters, ')
          ..write('defaultCategory: $defaultCategory')
          ..write(')'))
        .toString();
  }
}

class $TaxRatesTable extends TaxRates
    with TableInfo<$TaxRatesTable, TaxRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaxRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<DateTime> effectiveFrom =
      GeneratedColumn<DateTime>(
        'effective_from',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _effectiveToMeta = const VerificationMeta(
    'effectiveTo',
  );
  @override
  late final GeneratedColumn<DateTime> effectiveTo = GeneratedColumn<DateTime>(
    'effective_to',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _businessRateMeta = const VerificationMeta(
    'businessRate',
  );
  @override
  late final GeneratedColumn<double> businessRate = GeneratedColumn<double>(
    'business_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medicalRateMeta = const VerificationMeta(
    'medicalRate',
  );
  @override
  late final GeneratedColumn<double> medicalRate = GeneratedColumn<double>(
    'medical_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _charityRateMeta = const VerificationMeta(
    'charityRate',
  );
  @override
  late final GeneratedColumn<double> charityRate = GeneratedColumn<double>(
    'charity_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    effectiveFrom,
    effectiveTo,
    businessRate,
    medicalRate,
    charityRate,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tax_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxRateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('effective_to')) {
      context.handle(
        _effectiveToMeta,
        effectiveTo.isAcceptableOrUnknown(
          data['effective_to']!,
          _effectiveToMeta,
        ),
      );
    }
    if (data.containsKey('business_rate')) {
      context.handle(
        _businessRateMeta,
        businessRate.isAcceptableOrUnknown(
          data['business_rate']!,
          _businessRateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessRateMeta);
    }
    if (data.containsKey('medical_rate')) {
      context.handle(
        _medicalRateMeta,
        medicalRate.isAcceptableOrUnknown(
          data['medical_rate']!,
          _medicalRateMeta,
        ),
      );
    }
    if (data.containsKey('charity_rate')) {
      context.handle(
        _charityRateMeta,
        charityRate.isAcceptableOrUnknown(
          data['charity_rate']!,
          _charityRateMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {effectiveFrom};
  @override
  TaxRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxRateRow(
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}effective_from'],
      )!,
      effectiveTo: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}effective_to'],
      ),
      businessRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}business_rate'],
      )!,
      medicalRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}medical_rate'],
      ),
      charityRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}charity_rate'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
    );
  }

  @override
  $TaxRatesTable createAlias(String alias) {
    return $TaxRatesTable(attachedDatabase, alias);
  }
}

class TaxRateRow extends DataClass implements Insertable<TaxRateRow> {
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final double businessRate;
  final double? medicalRate;
  final double? charityRate;
  final String? source;
  const TaxRateRow({
    required this.effectiveFrom,
    this.effectiveTo,
    required this.businessRate,
    this.medicalRate,
    this.charityRate,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['effective_from'] = Variable<DateTime>(effectiveFrom);
    if (!nullToAbsent || effectiveTo != null) {
      map['effective_to'] = Variable<DateTime>(effectiveTo);
    }
    map['business_rate'] = Variable<double>(businessRate);
    if (!nullToAbsent || medicalRate != null) {
      map['medical_rate'] = Variable<double>(medicalRate);
    }
    if (!nullToAbsent || charityRate != null) {
      map['charity_rate'] = Variable<double>(charityRate);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  TaxRatesCompanion toCompanion(bool nullToAbsent) {
    return TaxRatesCompanion(
      effectiveFrom: Value(effectiveFrom),
      effectiveTo: effectiveTo == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveTo),
      businessRate: Value(businessRate),
      medicalRate: medicalRate == null && nullToAbsent
          ? const Value.absent()
          : Value(medicalRate),
      charityRate: charityRate == null && nullToAbsent
          ? const Value.absent()
          : Value(charityRate),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
    );
  }

  factory TaxRateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxRateRow(
      effectiveFrom: serializer.fromJson<DateTime>(json['effectiveFrom']),
      effectiveTo: serializer.fromJson<DateTime?>(json['effectiveTo']),
      businessRate: serializer.fromJson<double>(json['businessRate']),
      medicalRate: serializer.fromJson<double?>(json['medicalRate']),
      charityRate: serializer.fromJson<double?>(json['charityRate']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'effectiveFrom': serializer.toJson<DateTime>(effectiveFrom),
      'effectiveTo': serializer.toJson<DateTime?>(effectiveTo),
      'businessRate': serializer.toJson<double>(businessRate),
      'medicalRate': serializer.toJson<double?>(medicalRate),
      'charityRate': serializer.toJson<double?>(charityRate),
      'source': serializer.toJson<String?>(source),
    };
  }

  TaxRateRow copyWith({
    DateTime? effectiveFrom,
    Value<DateTime?> effectiveTo = const Value.absent(),
    double? businessRate,
    Value<double?> medicalRate = const Value.absent(),
    Value<double?> charityRate = const Value.absent(),
    Value<String?> source = const Value.absent(),
  }) => TaxRateRow(
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    effectiveTo: effectiveTo.present ? effectiveTo.value : this.effectiveTo,
    businessRate: businessRate ?? this.businessRate,
    medicalRate: medicalRate.present ? medicalRate.value : this.medicalRate,
    charityRate: charityRate.present ? charityRate.value : this.charityRate,
    source: source.present ? source.value : this.source,
  );
  TaxRateRow copyWithCompanion(TaxRatesCompanion data) {
    return TaxRateRow(
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      effectiveTo: data.effectiveTo.present
          ? data.effectiveTo.value
          : this.effectiveTo,
      businessRate: data.businessRate.present
          ? data.businessRate.value
          : this.businessRate,
      medicalRate: data.medicalRate.present
          ? data.medicalRate.value
          : this.medicalRate,
      charityRate: data.charityRate.present
          ? data.charityRate.value
          : this.charityRate,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxRateRow(')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveTo: $effectiveTo, ')
          ..write('businessRate: $businessRate, ')
          ..write('medicalRate: $medicalRate, ')
          ..write('charityRate: $charityRate, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    effectiveFrom,
    effectiveTo,
    businessRate,
    medicalRate,
    charityRate,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxRateRow &&
          other.effectiveFrom == this.effectiveFrom &&
          other.effectiveTo == this.effectiveTo &&
          other.businessRate == this.businessRate &&
          other.medicalRate == this.medicalRate &&
          other.charityRate == this.charityRate &&
          other.source == this.source);
}

class TaxRatesCompanion extends UpdateCompanion<TaxRateRow> {
  final Value<DateTime> effectiveFrom;
  final Value<DateTime?> effectiveTo;
  final Value<double> businessRate;
  final Value<double?> medicalRate;
  final Value<double?> charityRate;
  final Value<String?> source;
  final Value<int> rowid;
  const TaxRatesCompanion({
    this.effectiveFrom = const Value.absent(),
    this.effectiveTo = const Value.absent(),
    this.businessRate = const Value.absent(),
    this.medicalRate = const Value.absent(),
    this.charityRate = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaxRatesCompanion.insert({
    required DateTime effectiveFrom,
    this.effectiveTo = const Value.absent(),
    required double businessRate,
    this.medicalRate = const Value.absent(),
    this.charityRate = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : effectiveFrom = Value(effectiveFrom),
       businessRate = Value(businessRate);
  static Insertable<TaxRateRow> custom({
    Expression<DateTime>? effectiveFrom,
    Expression<DateTime>? effectiveTo,
    Expression<double>? businessRate,
    Expression<double>? medicalRate,
    Expression<double>? charityRate,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (effectiveTo != null) 'effective_to': effectiveTo,
      if (businessRate != null) 'business_rate': businessRate,
      if (medicalRate != null) 'medical_rate': medicalRate,
      if (charityRate != null) 'charity_rate': charityRate,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaxRatesCompanion copyWith({
    Value<DateTime>? effectiveFrom,
    Value<DateTime?>? effectiveTo,
    Value<double>? businessRate,
    Value<double?>? medicalRate,
    Value<double?>? charityRate,
    Value<String?>? source,
    Value<int>? rowid,
  }) {
    return TaxRatesCompanion(
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveTo: effectiveTo ?? this.effectiveTo,
      businessRate: businessRate ?? this.businessRate,
      medicalRate: medicalRate ?? this.medicalRate,
      charityRate: charityRate ?? this.charityRate,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<DateTime>(effectiveFrom.value);
    }
    if (effectiveTo.present) {
      map['effective_to'] = Variable<DateTime>(effectiveTo.value);
    }
    if (businessRate.present) {
      map['business_rate'] = Variable<double>(businessRate.value);
    }
    if (medicalRate.present) {
      map['medical_rate'] = Variable<double>(medicalRate.value);
    }
    if (charityRate.present) {
      map['charity_rate'] = Variable<double>(charityRate.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxRatesCompanion(')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveTo: $effectiveTo, ')
          ..write('businessRate: $businessRate, ')
          ..write('medicalRate: $medicalRate, ')
          ..write('charityRate: $charityRate, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TripsTable trips = $TripsTable(this);
  late final $SavedPlacesTable savedPlaces = $SavedPlacesTable(this);
  late final $TaxRatesTable taxRates = $TaxRatesTable(this);
  late final TripDao tripDao = TripDao(this as AppDatabase);
  late final SavedPlaceDao savedPlaceDao = SavedPlaceDao(this as AppDatabase);
  late final TaxRateDao taxRateDao = TaxRateDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trips,
    savedPlaces,
    taxRates,
  ];
}

typedef $$TripsTableCreateCompanionBuilder =
    TripsCompanion Function({
      required String id,
      required DateTime startedAt,
      required DateTime endedAt,
      required double distanceMiles,
      Value<String?> routePolyline,
      required double startLat,
      required double startLng,
      required double endLat,
      required double endLng,
      Value<String?> startAddress,
      Value<String?> endAddress,
      Value<TripCategory> category,
      Value<String?> purposeNote,
      required double ratePerMile,
      required double deductionUsd,
      Value<DetectionSource> detectionSource,
      Value<bool> autoClassified,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });
typedef $$TripsTableUpdateCompanionBuilder =
    TripsCompanion Function({
      Value<String> id,
      Value<DateTime> startedAt,
      Value<DateTime> endedAt,
      Value<double> distanceMiles,
      Value<String?> routePolyline,
      Value<double> startLat,
      Value<double> startLng,
      Value<double> endLat,
      Value<double> endLng,
      Value<String?> startAddress,
      Value<String?> endAddress,
      Value<TripCategory> category,
      Value<String?> purposeNote,
      Value<double> ratePerMile,
      Value<double> deductionUsd,
      Value<DetectionSource> detectionSource,
      Value<bool> autoClassified,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });

class $$TripsTableFilterComposer extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMiles => $composableBuilder(
    column: $table.distanceMiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routePolyline => $composableBuilder(
    column: $table.routePolyline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLng => $composableBuilder(
    column: $table.startLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endLat => $composableBuilder(
    column: $table.endLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endLng => $composableBuilder(
    column: $table.endLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startAddress => $composableBuilder(
    column: $table.startAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endAddress => $composableBuilder(
    column: $table.endAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TripCategory, TripCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get purposeNote => $composableBuilder(
    column: $table.purposeNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratePerMile => $composableBuilder(
    column: $table.ratePerMile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deductionUsd => $composableBuilder(
    column: $table.deductionUsd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DetectionSource, DetectionSource, String>
  get detectionSource => $composableBuilder(
    column: $table.detectionSource,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get autoClassified => $composableBuilder(
    column: $table.autoClassified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMiles => $composableBuilder(
    column: $table.distanceMiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routePolyline => $composableBuilder(
    column: $table.routePolyline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLng => $composableBuilder(
    column: $table.startLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endLat => $composableBuilder(
    column: $table.endLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endLng => $composableBuilder(
    column: $table.endLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startAddress => $composableBuilder(
    column: $table.startAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endAddress => $composableBuilder(
    column: $table.endAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purposeNote => $composableBuilder(
    column: $table.purposeNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratePerMile => $composableBuilder(
    column: $table.ratePerMile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deductionUsd => $composableBuilder(
    column: $table.deductionUsd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectionSource => $composableBuilder(
    column: $table.detectionSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoClassified => $composableBuilder(
    column: $table.autoClassified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceMiles => $composableBuilder(
    column: $table.distanceMiles,
    builder: (column) => column,
  );

  GeneratedColumn<String> get routePolyline => $composableBuilder(
    column: $table.routePolyline,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startLat =>
      $composableBuilder(column: $table.startLat, builder: (column) => column);

  GeneratedColumn<double> get startLng =>
      $composableBuilder(column: $table.startLng, builder: (column) => column);

  GeneratedColumn<double> get endLat =>
      $composableBuilder(column: $table.endLat, builder: (column) => column);

  GeneratedColumn<double> get endLng =>
      $composableBuilder(column: $table.endLng, builder: (column) => column);

  GeneratedColumn<String> get startAddress => $composableBuilder(
    column: $table.startAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endAddress => $composableBuilder(
    column: $table.endAddress,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TripCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get purposeNote => $composableBuilder(
    column: $table.purposeNote,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ratePerMile => $composableBuilder(
    column: $table.ratePerMile,
    builder: (column) => column,
  );

  GeneratedColumn<double> get deductionUsd => $composableBuilder(
    column: $table.deductionUsd,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DetectionSource, String>
  get detectionSource => $composableBuilder(
    column: $table.detectionSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoClassified => $composableBuilder(
    column: $table.autoClassified,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$TripsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripsTable,
          TripRow,
          $$TripsTableFilterComposer,
          $$TripsTableOrderingComposer,
          $$TripsTableAnnotationComposer,
          $$TripsTableCreateCompanionBuilder,
          $$TripsTableUpdateCompanionBuilder,
          (TripRow, BaseReferences<_$AppDatabase, $TripsTable, TripRow>),
          TripRow,
          PrefetchHooks Function()
        > {
  $$TripsTableTableManager(_$AppDatabase db, $TripsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<double> distanceMiles = const Value.absent(),
                Value<String?> routePolyline = const Value.absent(),
                Value<double> startLat = const Value.absent(),
                Value<double> startLng = const Value.absent(),
                Value<double> endLat = const Value.absent(),
                Value<double> endLng = const Value.absent(),
                Value<String?> startAddress = const Value.absent(),
                Value<String?> endAddress = const Value.absent(),
                Value<TripCategory> category = const Value.absent(),
                Value<String?> purposeNote = const Value.absent(),
                Value<double> ratePerMile = const Value.absent(),
                Value<double> deductionUsd = const Value.absent(),
                Value<DetectionSource> detectionSource = const Value.absent(),
                Value<bool> autoClassified = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceMiles: distanceMiles,
                routePolyline: routePolyline,
                startLat: startLat,
                startLng: startLng,
                endLat: endLat,
                endLng: endLng,
                startAddress: startAddress,
                endAddress: endAddress,
                category: category,
                purposeNote: purposeNote,
                ratePerMile: ratePerMile,
                deductionUsd: deductionUsd,
                detectionSource: detectionSource,
                autoClassified: autoClassified,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                required DateTime endedAt,
                required double distanceMiles,
                Value<String?> routePolyline = const Value.absent(),
                required double startLat,
                required double startLng,
                required double endLat,
                required double endLng,
                Value<String?> startAddress = const Value.absent(),
                Value<String?> endAddress = const Value.absent(),
                Value<TripCategory> category = const Value.absent(),
                Value<String?> purposeNote = const Value.absent(),
                required double ratePerMile,
                required double deductionUsd,
                Value<DetectionSource> detectionSource = const Value.absent(),
                Value<bool> autoClassified = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceMiles: distanceMiles,
                routePolyline: routePolyline,
                startLat: startLat,
                startLng: startLng,
                endLat: endLat,
                endLng: endLng,
                startAddress: startAddress,
                endAddress: endAddress,
                category: category,
                purposeNote: purposeNote,
                ratePerMile: ratePerMile,
                deductionUsd: deductionUsd,
                detectionSource: detectionSource,
                autoClassified: autoClassified,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripsTable,
      TripRow,
      $$TripsTableFilterComposer,
      $$TripsTableOrderingComposer,
      $$TripsTableAnnotationComposer,
      $$TripsTableCreateCompanionBuilder,
      $$TripsTableUpdateCompanionBuilder,
      (TripRow, BaseReferences<_$AppDatabase, $TripsTable, TripRow>),
      TripRow,
      PrefetchHooks Function()
    >;
typedef $$SavedPlacesTableCreateCompanionBuilder =
    SavedPlacesCompanion Function({
      Value<int> id,
      required String name,
      required double lat,
      required double lng,
      Value<double> radiusMeters,
      required TripCategory defaultCategory,
    });
typedef $$SavedPlacesTableUpdateCompanionBuilder =
    SavedPlacesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<double> lat,
      Value<double> lng,
      Value<double> radiusMeters,
      Value<TripCategory> defaultCategory,
    });

class $$SavedPlacesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedPlacesTable> {
  $$SavedPlacesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TripCategory, TripCategory, String>
  get defaultCategory => $composableBuilder(
    column: $table.defaultCategory,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$SavedPlacesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedPlacesTable> {
  $$SavedPlacesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCategory => $composableBuilder(
    column: $table.defaultCategory,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedPlacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedPlacesTable> {
  $$SavedPlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TripCategory, String> get defaultCategory =>
      $composableBuilder(
        column: $table.defaultCategory,
        builder: (column) => column,
      );
}

class $$SavedPlacesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedPlacesTable,
          SavedPlaceRow,
          $$SavedPlacesTableFilterComposer,
          $$SavedPlacesTableOrderingComposer,
          $$SavedPlacesTableAnnotationComposer,
          $$SavedPlacesTableCreateCompanionBuilder,
          $$SavedPlacesTableUpdateCompanionBuilder,
          (
            SavedPlaceRow,
            BaseReferences<_$AppDatabase, $SavedPlacesTable, SavedPlaceRow>,
          ),
          SavedPlaceRow,
          PrefetchHooks Function()
        > {
  $$SavedPlacesTableTableManager(_$AppDatabase db, $SavedPlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedPlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedPlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedPlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<double> radiusMeters = const Value.absent(),
                Value<TripCategory> defaultCategory = const Value.absent(),
              }) => SavedPlacesCompanion(
                id: id,
                name: name,
                lat: lat,
                lng: lng,
                radiusMeters: radiusMeters,
                defaultCategory: defaultCategory,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double lat,
                required double lng,
                Value<double> radiusMeters = const Value.absent(),
                required TripCategory defaultCategory,
              }) => SavedPlacesCompanion.insert(
                id: id,
                name: name,
                lat: lat,
                lng: lng,
                radiusMeters: radiusMeters,
                defaultCategory: defaultCategory,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedPlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedPlacesTable,
      SavedPlaceRow,
      $$SavedPlacesTableFilterComposer,
      $$SavedPlacesTableOrderingComposer,
      $$SavedPlacesTableAnnotationComposer,
      $$SavedPlacesTableCreateCompanionBuilder,
      $$SavedPlacesTableUpdateCompanionBuilder,
      (
        SavedPlaceRow,
        BaseReferences<_$AppDatabase, $SavedPlacesTable, SavedPlaceRow>,
      ),
      SavedPlaceRow,
      PrefetchHooks Function()
    >;
typedef $$TaxRatesTableCreateCompanionBuilder =
    TaxRatesCompanion Function({
      required DateTime effectiveFrom,
      Value<DateTime?> effectiveTo,
      required double businessRate,
      Value<double?> medicalRate,
      Value<double?> charityRate,
      Value<String?> source,
      Value<int> rowid,
    });
typedef $$TaxRatesTableUpdateCompanionBuilder =
    TaxRatesCompanion Function({
      Value<DateTime> effectiveFrom,
      Value<DateTime?> effectiveTo,
      Value<double> businessRate,
      Value<double?> medicalRate,
      Value<double?> charityRate,
      Value<String?> source,
      Value<int> rowid,
    });

class $$TaxRatesTableFilterComposer
    extends Composer<_$AppDatabase, $TaxRatesTable> {
  $$TaxRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get businessRate => $composableBuilder(
    column: $table.businessRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get medicalRate => $composableBuilder(
    column: $table.medicalRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get charityRate => $composableBuilder(
    column: $table.charityRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaxRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $TaxRatesTable> {
  $$TaxRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get businessRate => $composableBuilder(
    column: $table.businessRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get medicalRate => $composableBuilder(
    column: $table.medicalRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get charityRate => $composableBuilder(
    column: $table.charityRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaxRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaxRatesTable> {
  $$TaxRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => column,
  );

  GeneratedColumn<double> get businessRate => $composableBuilder(
    column: $table.businessRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get medicalRate => $composableBuilder(
    column: $table.medicalRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get charityRate => $composableBuilder(
    column: $table.charityRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$TaxRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaxRatesTable,
          TaxRateRow,
          $$TaxRatesTableFilterComposer,
          $$TaxRatesTableOrderingComposer,
          $$TaxRatesTableAnnotationComposer,
          $$TaxRatesTableCreateCompanionBuilder,
          $$TaxRatesTableUpdateCompanionBuilder,
          (
            TaxRateRow,
            BaseReferences<_$AppDatabase, $TaxRatesTable, TaxRateRow>,
          ),
          TaxRateRow,
          PrefetchHooks Function()
        > {
  $$TaxRatesTableTableManager(_$AppDatabase db, $TaxRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaxRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaxRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaxRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> effectiveFrom = const Value.absent(),
                Value<DateTime?> effectiveTo = const Value.absent(),
                Value<double> businessRate = const Value.absent(),
                Value<double?> medicalRate = const Value.absent(),
                Value<double?> charityRate = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaxRatesCompanion(
                effectiveFrom: effectiveFrom,
                effectiveTo: effectiveTo,
                businessRate: businessRate,
                medicalRate: medicalRate,
                charityRate: charityRate,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime effectiveFrom,
                Value<DateTime?> effectiveTo = const Value.absent(),
                required double businessRate,
                Value<double?> medicalRate = const Value.absent(),
                Value<double?> charityRate = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaxRatesCompanion.insert(
                effectiveFrom: effectiveFrom,
                effectiveTo: effectiveTo,
                businessRate: businessRate,
                medicalRate: medicalRate,
                charityRate: charityRate,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaxRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaxRatesTable,
      TaxRateRow,
      $$TaxRatesTableFilterComposer,
      $$TaxRatesTableOrderingComposer,
      $$TaxRatesTableAnnotationComposer,
      $$TaxRatesTableCreateCompanionBuilder,
      $$TaxRatesTableUpdateCompanionBuilder,
      (TaxRateRow, BaseReferences<_$AppDatabase, $TaxRatesTable, TaxRateRow>),
      TaxRateRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TripsTableTableManager get trips =>
      $$TripsTableTableManager(_db, _db.trips);
  $$SavedPlacesTableTableManager get savedPlaces =>
      $$SavedPlacesTableTableManager(_db, _db.savedPlaces);
  $$TaxRatesTableTableManager get taxRates =>
      $$TaxRatesTableTableManager(_db, _db.taxRates);
}
