// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ExamsTable extends Exams with TableInfo<$ExamsTable, Exam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _shortNameMeta = const VerificationMeta(
    'shortName',
  );
  @override
  late final GeneratedColumn<String> shortName = GeneratedColumn<String>(
    'short_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taglineMeta = const VerificationMeta(
    'tagline',
  );
  @override
  late final GeneratedColumn<String> tagline = GeneratedColumn<String>(
    'tagline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _accentColorHexMeta = const VerificationMeta(
    'accentColorHex',
  );
  @override
  late final GeneratedColumn<int> accentColorHex = GeneratedColumn<int>(
    'accent_color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSelectedMeta = const VerificationMeta(
    'isSelected',
  );
  @override
  late final GeneratedColumn<bool> isSelected = GeneratedColumn<bool>(
    'is_selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_selected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    shortName,
    tagline,
    accentColorHex,
    isSelected,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exams';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('short_name')) {
      context.handle(
        _shortNameMeta,
        shortName.isAcceptableOrUnknown(data['short_name']!, _shortNameMeta),
      );
    } else if (isInserting) {
      context.missing(_shortNameMeta);
    }
    if (data.containsKey('tagline')) {
      context.handle(
        _taglineMeta,
        tagline.isAcceptableOrUnknown(data['tagline']!, _taglineMeta),
      );
    }
    if (data.containsKey('accent_color_hex')) {
      context.handle(
        _accentColorHexMeta,
        accentColorHex.isAcceptableOrUnknown(
          data['accent_color_hex']!,
          _accentColorHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accentColorHexMeta);
    }
    if (data.containsKey('is_selected')) {
      context.handle(
        _isSelectedMeta,
        isSelected.isAcceptableOrUnknown(data['is_selected']!, _isSelectedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_name'],
      )!,
      tagline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tagline'],
      )!,
      accentColorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accent_color_hex'],
      )!,
      isSelected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_selected'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ExamsTable createAlias(String alias) {
    return $ExamsTable(attachedDatabase, alias);
  }
}

class Exam extends DataClass implements Insertable<Exam> {
  final String id;
  final String name;
  final String shortName;
  final String tagline;
  final int accentColorHex;
  final bool isSelected;
  final int sortOrder;
  const Exam({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.accentColorHex,
    required this.isSelected,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['short_name'] = Variable<String>(shortName);
    map['tagline'] = Variable<String>(tagline);
    map['accent_color_hex'] = Variable<int>(accentColorHex);
    map['is_selected'] = Variable<bool>(isSelected);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ExamsCompanion toCompanion(bool nullToAbsent) {
    return ExamsCompanion(
      id: Value(id),
      name: Value(name),
      shortName: Value(shortName),
      tagline: Value(tagline),
      accentColorHex: Value(accentColorHex),
      isSelected: Value(isSelected),
      sortOrder: Value(sortOrder),
    );
  }

  factory Exam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exam(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      shortName: serializer.fromJson<String>(json['shortName']),
      tagline: serializer.fromJson<String>(json['tagline']),
      accentColorHex: serializer.fromJson<int>(json['accentColorHex']),
      isSelected: serializer.fromJson<bool>(json['isSelected']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'shortName': serializer.toJson<String>(shortName),
      'tagline': serializer.toJson<String>(tagline),
      'accentColorHex': serializer.toJson<int>(accentColorHex),
      'isSelected': serializer.toJson<bool>(isSelected),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Exam copyWith({
    String? id,
    String? name,
    String? shortName,
    String? tagline,
    int? accentColorHex,
    bool? isSelected,
    int? sortOrder,
  }) => Exam(
    id: id ?? this.id,
    name: name ?? this.name,
    shortName: shortName ?? this.shortName,
    tagline: tagline ?? this.tagline,
    accentColorHex: accentColorHex ?? this.accentColorHex,
    isSelected: isSelected ?? this.isSelected,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Exam copyWithCompanion(ExamsCompanion data) {
    return Exam(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      shortName: data.shortName.present ? data.shortName.value : this.shortName,
      tagline: data.tagline.present ? data.tagline.value : this.tagline,
      accentColorHex: data.accentColorHex.present
          ? data.accentColorHex.value
          : this.accentColorHex,
      isSelected: data.isSelected.present
          ? data.isSelected.value
          : this.isSelected,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exam(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('tagline: $tagline, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('isSelected: $isSelected, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    shortName,
    tagline,
    accentColorHex,
    isSelected,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exam &&
          other.id == this.id &&
          other.name == this.name &&
          other.shortName == this.shortName &&
          other.tagline == this.tagline &&
          other.accentColorHex == this.accentColorHex &&
          other.isSelected == this.isSelected &&
          other.sortOrder == this.sortOrder);
}

class ExamsCompanion extends UpdateCompanion<Exam> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> shortName;
  final Value<String> tagline;
  final Value<int> accentColorHex;
  final Value<bool> isSelected;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ExamsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.shortName = const Value.absent(),
    this.tagline = const Value.absent(),
    this.accentColorHex = const Value.absent(),
    this.isSelected = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamsCompanion.insert({
    required String id,
    required String name,
    required String shortName,
    this.tagline = const Value.absent(),
    required int accentColorHex,
    this.isSelected = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       shortName = Value(shortName),
       accentColorHex = Value(accentColorHex);
  static Insertable<Exam> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? shortName,
    Expression<String>? tagline,
    Expression<int>? accentColorHex,
    Expression<bool>? isSelected,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (shortName != null) 'short_name': shortName,
      if (tagline != null) 'tagline': tagline,
      if (accentColorHex != null) 'accent_color_hex': accentColorHex,
      if (isSelected != null) 'is_selected': isSelected,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? shortName,
    Value<String>? tagline,
    Value<int>? accentColorHex,
    Value<bool>? isSelected,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ExamsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      tagline: tagline ?? this.tagline,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      isSelected: isSelected ?? this.isSelected,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shortName.present) {
      map['short_name'] = Variable<String>(shortName.value);
    }
    if (tagline.present) {
      map['tagline'] = Variable<String>(tagline.value);
    }
    if (accentColorHex.present) {
      map['accent_color_hex'] = Variable<int>(accentColorHex.value);
    }
    if (isSelected.present) {
      map['is_selected'] = Variable<bool>(isSelected.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('tagline: $tagline, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('isSelected: $isSelected, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourcesTable extends Sources with TableInfo<$SourcesTable, Source> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _feedUrlMeta = const VerificationMeta(
    'feedUrl',
  );
  @override
  late final GeneratedColumn<String> feedUrl = GeneratedColumn<String>(
    'feed_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _siteUrlMeta = const VerificationMeta(
    'siteUrl',
  );
  @override
  late final GeneratedColumn<String> siteUrl = GeneratedColumn<String>(
    'site_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('General'),
  );
  static const VerificationMeta _isOfficialGovMeta = const VerificationMeta(
    'isOfficialGov',
  );
  @override
  late final GeneratedColumn<bool> isOfficialGov = GeneratedColumn<bool>(
    'is_official_gov',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_official_gov" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
    'last_modified',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    feedUrl,
    siteUrl,
    publisher,
    category,
    isOfficialGov,
    isEnabled,
    etag,
    lastModified,
    lastSyncedAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<Source> instance, {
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
    if (data.containsKey('feed_url')) {
      context.handle(
        _feedUrlMeta,
        feedUrl.isAcceptableOrUnknown(data['feed_url']!, _feedUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_feedUrlMeta);
    }
    if (data.containsKey('site_url')) {
      context.handle(
        _siteUrlMeta,
        siteUrl.isAcceptableOrUnknown(data['site_url']!, _siteUrlMeta),
      );
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('is_official_gov')) {
      context.handle(
        _isOfficialGovMeta,
        isOfficialGov.isAcceptableOrUnknown(
          data['is_official_gov']!,
          _isOfficialGovMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Source map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Source(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      feedUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feed_url'],
      )!,
      siteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_url'],
      )!,
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      isOfficialGov: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_official_gov'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_modified'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }
}

class Source extends DataClass implements Insertable<Source> {
  final String id;
  final String title;
  final String feedUrl;
  final String siteUrl;
  final String publisher;
  final String category;
  final bool isOfficialGov;
  final bool isEnabled;
  final String? etag;
  final String? lastModified;
  final DateTime? lastSyncedAt;
  final String? lastError;
  const Source({
    required this.id,
    required this.title,
    required this.feedUrl,
    required this.siteUrl,
    required this.publisher,
    required this.category,
    required this.isOfficialGov,
    required this.isEnabled,
    this.etag,
    this.lastModified,
    this.lastSyncedAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['feed_url'] = Variable<String>(feedUrl);
    map['site_url'] = Variable<String>(siteUrl);
    map['publisher'] = Variable<String>(publisher);
    map['category'] = Variable<String>(category);
    map['is_official_gov'] = Variable<bool>(isOfficialGov);
    map['is_enabled'] = Variable<bool>(isEnabled);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      title: Value(title),
      feedUrl: Value(feedUrl),
      siteUrl: Value(siteUrl),
      publisher: Value(publisher),
      category: Value(category),
      isOfficialGov: Value(isOfficialGov),
      isEnabled: Value(isEnabled),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified: lastModified == null && nullToAbsent
          ? const Value.absent()
          : Value(lastModified),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory Source.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Source(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      feedUrl: serializer.fromJson<String>(json['feedUrl']),
      siteUrl: serializer.fromJson<String>(json['siteUrl']),
      publisher: serializer.fromJson<String>(json['publisher']),
      category: serializer.fromJson<String>(json['category']),
      isOfficialGov: serializer.fromJson<bool>(json['isOfficialGov']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'feedUrl': serializer.toJson<String>(feedUrl),
      'siteUrl': serializer.toJson<String>(siteUrl),
      'publisher': serializer.toJson<String>(publisher),
      'category': serializer.toJson<String>(category),
      'isOfficialGov': serializer.toJson<bool>(isOfficialGov),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  Source copyWith({
    String? id,
    String? title,
    String? feedUrl,
    String? siteUrl,
    String? publisher,
    String? category,
    bool? isOfficialGov,
    bool? isEnabled,
    Value<String?> etag = const Value.absent(),
    Value<String?> lastModified = const Value.absent(),
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => Source(
    id: id ?? this.id,
    title: title ?? this.title,
    feedUrl: feedUrl ?? this.feedUrl,
    siteUrl: siteUrl ?? this.siteUrl,
    publisher: publisher ?? this.publisher,
    category: category ?? this.category,
    isOfficialGov: isOfficialGov ?? this.isOfficialGov,
    isEnabled: isEnabled ?? this.isEnabled,
    etag: etag.present ? etag.value : this.etag,
    lastModified: lastModified.present ? lastModified.value : this.lastModified,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  Source copyWithCompanion(SourcesCompanion data) {
    return Source(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      feedUrl: data.feedUrl.present ? data.feedUrl.value : this.feedUrl,
      siteUrl: data.siteUrl.present ? data.siteUrl.value : this.siteUrl,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      category: data.category.present ? data.category.value : this.category,
      isOfficialGov: data.isOfficialGov.present
          ? data.isOfficialGov.value
          : this.isOfficialGov,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified: data.lastModified.present
          ? data.lastModified.value
          : this.lastModified,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Source(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('feedUrl: $feedUrl, ')
          ..write('siteUrl: $siteUrl, ')
          ..write('publisher: $publisher, ')
          ..write('category: $category, ')
          ..write('isOfficialGov: $isOfficialGov, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    feedUrl,
    siteUrl,
    publisher,
    category,
    isOfficialGov,
    isEnabled,
    etag,
    lastModified,
    lastSyncedAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Source &&
          other.id == this.id &&
          other.title == this.title &&
          other.feedUrl == this.feedUrl &&
          other.siteUrl == this.siteUrl &&
          other.publisher == this.publisher &&
          other.category == this.category &&
          other.isOfficialGov == this.isOfficialGov &&
          other.isEnabled == this.isEnabled &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.lastError == this.lastError);
}

class SourcesCompanion extends UpdateCompanion<Source> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> feedUrl;
  final Value<String> siteUrl;
  final Value<String> publisher;
  final Value<String> category;
  final Value<bool> isOfficialGov;
  final Value<bool> isEnabled;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<DateTime?> lastSyncedAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.feedUrl = const Value.absent(),
    this.siteUrl = const Value.absent(),
    this.publisher = const Value.absent(),
    this.category = const Value.absent(),
    this.isOfficialGov = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourcesCompanion.insert({
    required String id,
    required String title,
    required String feedUrl,
    this.siteUrl = const Value.absent(),
    this.publisher = const Value.absent(),
    this.category = const Value.absent(),
    this.isOfficialGov = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       feedUrl = Value(feedUrl);
  static Insertable<Source> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? feedUrl,
    Expression<String>? siteUrl,
    Expression<String>? publisher,
    Expression<String>? category,
    Expression<bool>? isOfficialGov,
    Expression<bool>? isEnabled,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (feedUrl != null) 'feed_url': feedUrl,
      if (siteUrl != null) 'site_url': siteUrl,
      if (publisher != null) 'publisher': publisher,
      if (category != null) 'category': category,
      if (isOfficialGov != null) 'is_official_gov': isOfficialGov,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? feedUrl,
    Value<String>? siteUrl,
    Value<String>? publisher,
    Value<String>? category,
    Value<bool>? isOfficialGov,
    Value<bool>? isEnabled,
    Value<String?>? etag,
    Value<String?>? lastModified,
    Value<DateTime?>? lastSyncedAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      feedUrl: feedUrl ?? this.feedUrl,
      siteUrl: siteUrl ?? this.siteUrl,
      publisher: publisher ?? this.publisher,
      category: category ?? this.category,
      isOfficialGov: isOfficialGov ?? this.isOfficialGov,
      isEnabled: isEnabled ?? this.isEnabled,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastError: lastError ?? this.lastError,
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
    if (feedUrl.present) {
      map['feed_url'] = Variable<String>(feedUrl.value);
    }
    if (siteUrl.present) {
      map['site_url'] = Variable<String>(siteUrl.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isOfficialGov.present) {
      map['is_official_gov'] = Variable<bool>(isOfficialGov.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('feedUrl: $feedUrl, ')
          ..write('siteUrl: $siteUrl, ')
          ..write('publisher: $publisher, ')
          ..write('category: $category, ')
          ..write('isOfficialGov: $isOfficialGov, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamSourcesTable extends ExamSources
    with TableInfo<$ExamSourcesTable, ExamSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _priorityWeightMeta = const VerificationMeta(
    'priorityWeight',
  );
  @override
  late final GeneratedColumn<int> priorityWeight = GeneratedColumn<int>(
    'priority_weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _defaultTagsJsonMeta = const VerificationMeta(
    'defaultTagsJson',
  );
  @override
  late final GeneratedColumn<String> defaultTagsJson = GeneratedColumn<String>(
    'default_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    examId,
    sourceId,
    priorityWeight,
    defaultTagsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('priority_weight')) {
      context.handle(
        _priorityWeightMeta,
        priorityWeight.isAcceptableOrUnknown(
          data['priority_weight']!,
          _priorityWeightMeta,
        ),
      );
    }
    if (data.containsKey('default_tags_json')) {
      context.handle(
        _defaultTagsJsonMeta,
        defaultTagsJson.isAcceptableOrUnknown(
          data['default_tags_json']!,
          _defaultTagsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examId, sourceId};
  @override
  ExamSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamSource(
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      priorityWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority_weight'],
      )!,
      defaultTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_tags_json'],
      )!,
    );
  }

  @override
  $ExamSourcesTable createAlias(String alias) {
    return $ExamSourcesTable(attachedDatabase, alias);
  }
}

class ExamSource extends DataClass implements Insertable<ExamSource> {
  final String examId;
  final String sourceId;
  final int priorityWeight;
  final String defaultTagsJson;
  const ExamSource({
    required this.examId,
    required this.sourceId,
    required this.priorityWeight,
    required this.defaultTagsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_id'] = Variable<String>(examId);
    map['source_id'] = Variable<String>(sourceId);
    map['priority_weight'] = Variable<int>(priorityWeight);
    map['default_tags_json'] = Variable<String>(defaultTagsJson);
    return map;
  }

  ExamSourcesCompanion toCompanion(bool nullToAbsent) {
    return ExamSourcesCompanion(
      examId: Value(examId),
      sourceId: Value(sourceId),
      priorityWeight: Value(priorityWeight),
      defaultTagsJson: Value(defaultTagsJson),
    );
  }

  factory ExamSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamSource(
      examId: serializer.fromJson<String>(json['examId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      priorityWeight: serializer.fromJson<int>(json['priorityWeight']),
      defaultTagsJson: serializer.fromJson<String>(json['defaultTagsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examId': serializer.toJson<String>(examId),
      'sourceId': serializer.toJson<String>(sourceId),
      'priorityWeight': serializer.toJson<int>(priorityWeight),
      'defaultTagsJson': serializer.toJson<String>(defaultTagsJson),
    };
  }

  ExamSource copyWith({
    String? examId,
    String? sourceId,
    int? priorityWeight,
    String? defaultTagsJson,
  }) => ExamSource(
    examId: examId ?? this.examId,
    sourceId: sourceId ?? this.sourceId,
    priorityWeight: priorityWeight ?? this.priorityWeight,
    defaultTagsJson: defaultTagsJson ?? this.defaultTagsJson,
  );
  ExamSource copyWithCompanion(ExamSourcesCompanion data) {
    return ExamSource(
      examId: data.examId.present ? data.examId.value : this.examId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      priorityWeight: data.priorityWeight.present
          ? data.priorityWeight.value
          : this.priorityWeight,
      defaultTagsJson: data.defaultTagsJson.present
          ? data.defaultTagsJson.value
          : this.defaultTagsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamSource(')
          ..write('examId: $examId, ')
          ..write('sourceId: $sourceId, ')
          ..write('priorityWeight: $priorityWeight, ')
          ..write('defaultTagsJson: $defaultTagsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(examId, sourceId, priorityWeight, defaultTagsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamSource &&
          other.examId == this.examId &&
          other.sourceId == this.sourceId &&
          other.priorityWeight == this.priorityWeight &&
          other.defaultTagsJson == this.defaultTagsJson);
}

class ExamSourcesCompanion extends UpdateCompanion<ExamSource> {
  final Value<String> examId;
  final Value<String> sourceId;
  final Value<int> priorityWeight;
  final Value<String> defaultTagsJson;
  final Value<int> rowid;
  const ExamSourcesCompanion({
    this.examId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.priorityWeight = const Value.absent(),
    this.defaultTagsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamSourcesCompanion.insert({
    required String examId,
    required String sourceId,
    this.priorityWeight = const Value.absent(),
    this.defaultTagsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : examId = Value(examId),
       sourceId = Value(sourceId);
  static Insertable<ExamSource> custom({
    Expression<String>? examId,
    Expression<String>? sourceId,
    Expression<int>? priorityWeight,
    Expression<String>? defaultTagsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examId != null) 'exam_id': examId,
      if (sourceId != null) 'source_id': sourceId,
      if (priorityWeight != null) 'priority_weight': priorityWeight,
      if (defaultTagsJson != null) 'default_tags_json': defaultTagsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamSourcesCompanion copyWith({
    Value<String>? examId,
    Value<String>? sourceId,
    Value<int>? priorityWeight,
    Value<String>? defaultTagsJson,
    Value<int>? rowid,
  }) {
    return ExamSourcesCompanion(
      examId: examId ?? this.examId,
      sourceId: sourceId ?? this.sourceId,
      priorityWeight: priorityWeight ?? this.priorityWeight,
      defaultTagsJson: defaultTagsJson ?? this.defaultTagsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (priorityWeight.present) {
      map['priority_weight'] = Variable<int>(priorityWeight.value);
    }
    if (defaultTagsJson.present) {
      map['default_tags_json'] = Variable<String>(defaultTagsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSourcesCompanion(')
          ..write('examId: $examId, ')
          ..write('sourceId: $sourceId, ')
          ..write('priorityWeight: $priorityWeight, ')
          ..write('defaultTagsJson: $defaultTagsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArticlesTable extends Articles with TableInfo<$ArticlesTable, Article> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalUrlMeta = const VerificationMeta(
    'canonicalUrl',
  );
  @override
  late final GeneratedColumn<String> canonicalUrl = GeneratedColumn<String>(
    'canonical_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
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
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rssSummaryMeta = const VerificationMeta(
    'rssSummary',
  );
  @override
  late final GeneratedColumn<String> rssSummary = GeneratedColumn<String>(
    'rss_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fullContentHtmlMeta = const VerificationMeta(
    'fullContentHtml',
  );
  @override
  late final GeneratedColumn<String> fullContentHtml = GeneratedColumn<String>(
    'full_content_html',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullContentStatusMeta = const VerificationMeta(
    'fullContentStatus',
  );
  @override
  late final GeneratedColumn<int> fullContentStatus = GeneratedColumn<int>(
    'full_content_status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readTimeMinsMeta = const VerificationMeta(
    'readTimeMins',
  );
  @override
  late final GeneratedColumn<int> readTimeMins = GeneratedColumn<int>(
    'read_time_mins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isBookmarkedMeta = const VerificationMeta(
    'isBookmarked',
  );
  @override
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
    'is_bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bookmarked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _bookmarkedAtMeta = const VerificationMeta(
    'bookmarkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> bookmarkedAt = GeneratedColumn<DateTime>(
    'bookmarked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingProgressMeta = const VerificationMeta(
    'readingProgress',
  );
  @override
  late final GeneratedColumn<double> readingProgress = GeneratedColumn<double>(
    'reading_progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _ttsSegmentIndexMeta = const VerificationMeta(
    'ttsSegmentIndex',
  );
  @override
  late final GeneratedColumn<int> ttsSegmentIndex = GeneratedColumn<int>(
    'tts_segment_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ttsTotalSegmentsMeta = const VerificationMeta(
    'ttsTotalSegments',
  );
  @override
  late final GeneratedColumn<int> ttsTotalSegments = GeneratedColumn<int>(
    'tts_total_segments',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _userTagsJsonMeta = const VerificationMeta(
    'userTagsJson',
  );
  @override
  late final GeneratedColumn<String> userTagsJson = GeneratedColumn<String>(
    'user_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    canonicalUrl,
    contentHash,
    title,
    author,
    rssSummary,
    fullContentHtml,
    fullContentStatus,
    imageUrl,
    publishedAt,
    readTimeMins,
    isRead,
    readAt,
    isBookmarked,
    bookmarkedAt,
    readingProgress,
    ttsSegmentIndex,
    ttsTotalSegments,
    userTagsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Article> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('canonical_url')) {
      context.handle(
        _canonicalUrlMeta,
        canonicalUrl.isAcceptableOrUnknown(
          data['canonical_url']!,
          _canonicalUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalUrlMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('rss_summary')) {
      context.handle(
        _rssSummaryMeta,
        rssSummary.isAcceptableOrUnknown(data['rss_summary']!, _rssSummaryMeta),
      );
    }
    if (data.containsKey('full_content_html')) {
      context.handle(
        _fullContentHtmlMeta,
        fullContentHtml.isAcceptableOrUnknown(
          data['full_content_html']!,
          _fullContentHtmlMeta,
        ),
      );
    }
    if (data.containsKey('full_content_status')) {
      context.handle(
        _fullContentStatusMeta,
        fullContentStatus.isAcceptableOrUnknown(
          data['full_content_status']!,
          _fullContentStatusMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    if (data.containsKey('read_time_mins')) {
      context.handle(
        _readTimeMinsMeta,
        readTimeMins.isAcceptableOrUnknown(
          data['read_time_mins']!,
          _readTimeMinsMeta,
        ),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
        _isBookmarkedMeta,
        isBookmarked.isAcceptableOrUnknown(
          data['is_bookmarked']!,
          _isBookmarkedMeta,
        ),
      );
    }
    if (data.containsKey('bookmarked_at')) {
      context.handle(
        _bookmarkedAtMeta,
        bookmarkedAt.isAcceptableOrUnknown(
          data['bookmarked_at']!,
          _bookmarkedAtMeta,
        ),
      );
    }
    if (data.containsKey('reading_progress')) {
      context.handle(
        _readingProgressMeta,
        readingProgress.isAcceptableOrUnknown(
          data['reading_progress']!,
          _readingProgressMeta,
        ),
      );
    }
    if (data.containsKey('tts_segment_index')) {
      context.handle(
        _ttsSegmentIndexMeta,
        ttsSegmentIndex.isAcceptableOrUnknown(
          data['tts_segment_index']!,
          _ttsSegmentIndexMeta,
        ),
      );
    }
    if (data.containsKey('tts_total_segments')) {
      context.handle(
        _ttsTotalSegmentsMeta,
        ttsTotalSegments.isAcceptableOrUnknown(
          data['tts_total_segments']!,
          _ttsTotalSegmentsMeta,
        ),
      );
    }
    if (data.containsKey('user_tags_json')) {
      context.handle(
        _userTagsJsonMeta,
        userTagsJson.isAcceptableOrUnknown(
          data['user_tags_json']!,
          _userTagsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Article map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Article(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      canonicalUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_url'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      rssSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rss_summary'],
      )!,
      fullContentHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_content_html'],
      ),
      fullContentStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}full_content_status'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
      readTimeMins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_time_mins'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
      isBookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bookmarked'],
      )!,
      bookmarkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bookmarked_at'],
      ),
      readingProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading_progress'],
      )!,
      ttsSegmentIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tts_segment_index'],
      )!,
      ttsTotalSegments: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tts_total_segments'],
      )!,
      userTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_tags_json'],
      )!,
    );
  }

  @override
  $ArticlesTable createAlias(String alias) {
    return $ArticlesTable(attachedDatabase, alias);
  }
}

class Article extends DataClass implements Insertable<Article> {
  final String id;
  final String canonicalUrl;
  final String contentHash;
  final String title;
  final String? author;
  final String rssSummary;
  final String? fullContentHtml;

  /// 0 = summaryOnly, 1 = extracted, 2 = paywalled, 3 = failed
  final int fullContentStatus;
  final String? imageUrl;
  final DateTime publishedAt;
  final int readTimeMins;
  final bool isRead;
  final DateTime? readAt;
  final bool isBookmarked;
  final DateTime? bookmarkedAt;
  final double readingProgress;
  final int ttsSegmentIndex;
  final int ttsTotalSegments;
  final String userTagsJson;
  const Article({
    required this.id,
    required this.canonicalUrl,
    required this.contentHash,
    required this.title,
    this.author,
    required this.rssSummary,
    this.fullContentHtml,
    required this.fullContentStatus,
    this.imageUrl,
    required this.publishedAt,
    required this.readTimeMins,
    required this.isRead,
    this.readAt,
    required this.isBookmarked,
    this.bookmarkedAt,
    required this.readingProgress,
    required this.ttsSegmentIndex,
    required this.ttsTotalSegments,
    required this.userTagsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['canonical_url'] = Variable<String>(canonicalUrl);
    map['content_hash'] = Variable<String>(contentHash);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    map['rss_summary'] = Variable<String>(rssSummary);
    if (!nullToAbsent || fullContentHtml != null) {
      map['full_content_html'] = Variable<String>(fullContentHtml);
    }
    map['full_content_status'] = Variable<int>(fullContentStatus);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['published_at'] = Variable<DateTime>(publishedAt);
    map['read_time_mins'] = Variable<int>(readTimeMins);
    map['is_read'] = Variable<bool>(isRead);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    if (!nullToAbsent || bookmarkedAt != null) {
      map['bookmarked_at'] = Variable<DateTime>(bookmarkedAt);
    }
    map['reading_progress'] = Variable<double>(readingProgress);
    map['tts_segment_index'] = Variable<int>(ttsSegmentIndex);
    map['tts_total_segments'] = Variable<int>(ttsTotalSegments);
    map['user_tags_json'] = Variable<String>(userTagsJson);
    return map;
  }

  ArticlesCompanion toCompanion(bool nullToAbsent) {
    return ArticlesCompanion(
      id: Value(id),
      canonicalUrl: Value(canonicalUrl),
      contentHash: Value(contentHash),
      title: Value(title),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      rssSummary: Value(rssSummary),
      fullContentHtml: fullContentHtml == null && nullToAbsent
          ? const Value.absent()
          : Value(fullContentHtml),
      fullContentStatus: Value(fullContentStatus),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      publishedAt: Value(publishedAt),
      readTimeMins: Value(readTimeMins),
      isRead: Value(isRead),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
      isBookmarked: Value(isBookmarked),
      bookmarkedAt: bookmarkedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmarkedAt),
      readingProgress: Value(readingProgress),
      ttsSegmentIndex: Value(ttsSegmentIndex),
      ttsTotalSegments: Value(ttsTotalSegments),
      userTagsJson: Value(userTagsJson),
    );
  }

  factory Article.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Article(
      id: serializer.fromJson<String>(json['id']),
      canonicalUrl: serializer.fromJson<String>(json['canonicalUrl']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      rssSummary: serializer.fromJson<String>(json['rssSummary']),
      fullContentHtml: serializer.fromJson<String?>(json['fullContentHtml']),
      fullContentStatus: serializer.fromJson<int>(json['fullContentStatus']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
      readTimeMins: serializer.fromJson<int>(json['readTimeMins']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
      bookmarkedAt: serializer.fromJson<DateTime?>(json['bookmarkedAt']),
      readingProgress: serializer.fromJson<double>(json['readingProgress']),
      ttsSegmentIndex: serializer.fromJson<int>(json['ttsSegmentIndex']),
      ttsTotalSegments: serializer.fromJson<int>(json['ttsTotalSegments']),
      userTagsJson: serializer.fromJson<String>(json['userTagsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'canonicalUrl': serializer.toJson<String>(canonicalUrl),
      'contentHash': serializer.toJson<String>(contentHash),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'rssSummary': serializer.toJson<String>(rssSummary),
      'fullContentHtml': serializer.toJson<String?>(fullContentHtml),
      'fullContentStatus': serializer.toJson<int>(fullContentStatus),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
      'readTimeMins': serializer.toJson<int>(readTimeMins),
      'isRead': serializer.toJson<bool>(isRead),
      'readAt': serializer.toJson<DateTime?>(readAt),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
      'bookmarkedAt': serializer.toJson<DateTime?>(bookmarkedAt),
      'readingProgress': serializer.toJson<double>(readingProgress),
      'ttsSegmentIndex': serializer.toJson<int>(ttsSegmentIndex),
      'ttsTotalSegments': serializer.toJson<int>(ttsTotalSegments),
      'userTagsJson': serializer.toJson<String>(userTagsJson),
    };
  }

  Article copyWith({
    String? id,
    String? canonicalUrl,
    String? contentHash,
    String? title,
    Value<String?> author = const Value.absent(),
    String? rssSummary,
    Value<String?> fullContentHtml = const Value.absent(),
    int? fullContentStatus,
    Value<String?> imageUrl = const Value.absent(),
    DateTime? publishedAt,
    int? readTimeMins,
    bool? isRead,
    Value<DateTime?> readAt = const Value.absent(),
    bool? isBookmarked,
    Value<DateTime?> bookmarkedAt = const Value.absent(),
    double? readingProgress,
    int? ttsSegmentIndex,
    int? ttsTotalSegments,
    String? userTagsJson,
  }) => Article(
    id: id ?? this.id,
    canonicalUrl: canonicalUrl ?? this.canonicalUrl,
    contentHash: contentHash ?? this.contentHash,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    rssSummary: rssSummary ?? this.rssSummary,
    fullContentHtml: fullContentHtml.present
        ? fullContentHtml.value
        : this.fullContentHtml,
    fullContentStatus: fullContentStatus ?? this.fullContentStatus,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    publishedAt: publishedAt ?? this.publishedAt,
    readTimeMins: readTimeMins ?? this.readTimeMins,
    isRead: isRead ?? this.isRead,
    readAt: readAt.present ? readAt.value : this.readAt,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    bookmarkedAt: bookmarkedAt.present ? bookmarkedAt.value : this.bookmarkedAt,
    readingProgress: readingProgress ?? this.readingProgress,
    ttsSegmentIndex: ttsSegmentIndex ?? this.ttsSegmentIndex,
    ttsTotalSegments: ttsTotalSegments ?? this.ttsTotalSegments,
    userTagsJson: userTagsJson ?? this.userTagsJson,
  );
  Article copyWithCompanion(ArticlesCompanion data) {
    return Article(
      id: data.id.present ? data.id.value : this.id,
      canonicalUrl: data.canonicalUrl.present
          ? data.canonicalUrl.value
          : this.canonicalUrl,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      rssSummary: data.rssSummary.present
          ? data.rssSummary.value
          : this.rssSummary,
      fullContentHtml: data.fullContentHtml.present
          ? data.fullContentHtml.value
          : this.fullContentHtml,
      fullContentStatus: data.fullContentStatus.present
          ? data.fullContentStatus.value
          : this.fullContentStatus,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      readTimeMins: data.readTimeMins.present
          ? data.readTimeMins.value
          : this.readTimeMins,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
      bookmarkedAt: data.bookmarkedAt.present
          ? data.bookmarkedAt.value
          : this.bookmarkedAt,
      readingProgress: data.readingProgress.present
          ? data.readingProgress.value
          : this.readingProgress,
      ttsSegmentIndex: data.ttsSegmentIndex.present
          ? data.ttsSegmentIndex.value
          : this.ttsSegmentIndex,
      ttsTotalSegments: data.ttsTotalSegments.present
          ? data.ttsTotalSegments.value
          : this.ttsTotalSegments,
      userTagsJson: data.userTagsJson.present
          ? data.userTagsJson.value
          : this.userTagsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Article(')
          ..write('id: $id, ')
          ..write('canonicalUrl: $canonicalUrl, ')
          ..write('contentHash: $contentHash, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('rssSummary: $rssSummary, ')
          ..write('fullContentHtml: $fullContentHtml, ')
          ..write('fullContentStatus: $fullContentStatus, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('readTimeMins: $readTimeMins, ')
          ..write('isRead: $isRead, ')
          ..write('readAt: $readAt, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('bookmarkedAt: $bookmarkedAt, ')
          ..write('readingProgress: $readingProgress, ')
          ..write('ttsSegmentIndex: $ttsSegmentIndex, ')
          ..write('ttsTotalSegments: $ttsTotalSegments, ')
          ..write('userTagsJson: $userTagsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    canonicalUrl,
    contentHash,
    title,
    author,
    rssSummary,
    fullContentHtml,
    fullContentStatus,
    imageUrl,
    publishedAt,
    readTimeMins,
    isRead,
    readAt,
    isBookmarked,
    bookmarkedAt,
    readingProgress,
    ttsSegmentIndex,
    ttsTotalSegments,
    userTagsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Article &&
          other.id == this.id &&
          other.canonicalUrl == this.canonicalUrl &&
          other.contentHash == this.contentHash &&
          other.title == this.title &&
          other.author == this.author &&
          other.rssSummary == this.rssSummary &&
          other.fullContentHtml == this.fullContentHtml &&
          other.fullContentStatus == this.fullContentStatus &&
          other.imageUrl == this.imageUrl &&
          other.publishedAt == this.publishedAt &&
          other.readTimeMins == this.readTimeMins &&
          other.isRead == this.isRead &&
          other.readAt == this.readAt &&
          other.isBookmarked == this.isBookmarked &&
          other.bookmarkedAt == this.bookmarkedAt &&
          other.readingProgress == this.readingProgress &&
          other.ttsSegmentIndex == this.ttsSegmentIndex &&
          other.ttsTotalSegments == this.ttsTotalSegments &&
          other.userTagsJson == this.userTagsJson);
}

class ArticlesCompanion extends UpdateCompanion<Article> {
  final Value<String> id;
  final Value<String> canonicalUrl;
  final Value<String> contentHash;
  final Value<String> title;
  final Value<String?> author;
  final Value<String> rssSummary;
  final Value<String?> fullContentHtml;
  final Value<int> fullContentStatus;
  final Value<String?> imageUrl;
  final Value<DateTime> publishedAt;
  final Value<int> readTimeMins;
  final Value<bool> isRead;
  final Value<DateTime?> readAt;
  final Value<bool> isBookmarked;
  final Value<DateTime?> bookmarkedAt;
  final Value<double> readingProgress;
  final Value<int> ttsSegmentIndex;
  final Value<int> ttsTotalSegments;
  final Value<String> userTagsJson;
  final Value<int> rowid;
  const ArticlesCompanion({
    this.id = const Value.absent(),
    this.canonicalUrl = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.rssSummary = const Value.absent(),
    this.fullContentHtml = const Value.absent(),
    this.fullContentStatus = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.readTimeMins = const Value.absent(),
    this.isRead = const Value.absent(),
    this.readAt = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.bookmarkedAt = const Value.absent(),
    this.readingProgress = const Value.absent(),
    this.ttsSegmentIndex = const Value.absent(),
    this.ttsTotalSegments = const Value.absent(),
    this.userTagsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticlesCompanion.insert({
    required String id,
    required String canonicalUrl,
    required String contentHash,
    required String title,
    this.author = const Value.absent(),
    this.rssSummary = const Value.absent(),
    this.fullContentHtml = const Value.absent(),
    this.fullContentStatus = const Value.absent(),
    this.imageUrl = const Value.absent(),
    required DateTime publishedAt,
    this.readTimeMins = const Value.absent(),
    this.isRead = const Value.absent(),
    this.readAt = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.bookmarkedAt = const Value.absent(),
    this.readingProgress = const Value.absent(),
    this.ttsSegmentIndex = const Value.absent(),
    this.ttsTotalSegments = const Value.absent(),
    this.userTagsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       canonicalUrl = Value(canonicalUrl),
       contentHash = Value(contentHash),
       title = Value(title),
       publishedAt = Value(publishedAt);
  static Insertable<Article> custom({
    Expression<String>? id,
    Expression<String>? canonicalUrl,
    Expression<String>? contentHash,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? rssSummary,
    Expression<String>? fullContentHtml,
    Expression<int>? fullContentStatus,
    Expression<String>? imageUrl,
    Expression<DateTime>? publishedAt,
    Expression<int>? readTimeMins,
    Expression<bool>? isRead,
    Expression<DateTime>? readAt,
    Expression<bool>? isBookmarked,
    Expression<DateTime>? bookmarkedAt,
    Expression<double>? readingProgress,
    Expression<int>? ttsSegmentIndex,
    Expression<int>? ttsTotalSegments,
    Expression<String>? userTagsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (canonicalUrl != null) 'canonical_url': canonicalUrl,
      if (contentHash != null) 'content_hash': contentHash,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (rssSummary != null) 'rss_summary': rssSummary,
      if (fullContentHtml != null) 'full_content_html': fullContentHtml,
      if (fullContentStatus != null) 'full_content_status': fullContentStatus,
      if (imageUrl != null) 'image_url': imageUrl,
      if (publishedAt != null) 'published_at': publishedAt,
      if (readTimeMins != null) 'read_time_mins': readTimeMins,
      if (isRead != null) 'is_read': isRead,
      if (readAt != null) 'read_at': readAt,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (bookmarkedAt != null) 'bookmarked_at': bookmarkedAt,
      if (readingProgress != null) 'reading_progress': readingProgress,
      if (ttsSegmentIndex != null) 'tts_segment_index': ttsSegmentIndex,
      if (ttsTotalSegments != null) 'tts_total_segments': ttsTotalSegments,
      if (userTagsJson != null) 'user_tags_json': userTagsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticlesCompanion copyWith({
    Value<String>? id,
    Value<String>? canonicalUrl,
    Value<String>? contentHash,
    Value<String>? title,
    Value<String?>? author,
    Value<String>? rssSummary,
    Value<String?>? fullContentHtml,
    Value<int>? fullContentStatus,
    Value<String?>? imageUrl,
    Value<DateTime>? publishedAt,
    Value<int>? readTimeMins,
    Value<bool>? isRead,
    Value<DateTime?>? readAt,
    Value<bool>? isBookmarked,
    Value<DateTime?>? bookmarkedAt,
    Value<double>? readingProgress,
    Value<int>? ttsSegmentIndex,
    Value<int>? ttsTotalSegments,
    Value<String>? userTagsJson,
    Value<int>? rowid,
  }) {
    return ArticlesCompanion(
      id: id ?? this.id,
      canonicalUrl: canonicalUrl ?? this.canonicalUrl,
      contentHash: contentHash ?? this.contentHash,
      title: title ?? this.title,
      author: author ?? this.author,
      rssSummary: rssSummary ?? this.rssSummary,
      fullContentHtml: fullContentHtml ?? this.fullContentHtml,
      fullContentStatus: fullContentStatus ?? this.fullContentStatus,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      readTimeMins: readTimeMins ?? this.readTimeMins,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      bookmarkedAt: bookmarkedAt ?? this.bookmarkedAt,
      readingProgress: readingProgress ?? this.readingProgress,
      ttsSegmentIndex: ttsSegmentIndex ?? this.ttsSegmentIndex,
      ttsTotalSegments: ttsTotalSegments ?? this.ttsTotalSegments,
      userTagsJson: userTagsJson ?? this.userTagsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (canonicalUrl.present) {
      map['canonical_url'] = Variable<String>(canonicalUrl.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (rssSummary.present) {
      map['rss_summary'] = Variable<String>(rssSummary.value);
    }
    if (fullContentHtml.present) {
      map['full_content_html'] = Variable<String>(fullContentHtml.value);
    }
    if (fullContentStatus.present) {
      map['full_content_status'] = Variable<int>(fullContentStatus.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (readTimeMins.present) {
      map['read_time_mins'] = Variable<int>(readTimeMins.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (bookmarkedAt.present) {
      map['bookmarked_at'] = Variable<DateTime>(bookmarkedAt.value);
    }
    if (readingProgress.present) {
      map['reading_progress'] = Variable<double>(readingProgress.value);
    }
    if (ttsSegmentIndex.present) {
      map['tts_segment_index'] = Variable<int>(ttsSegmentIndex.value);
    }
    if (ttsTotalSegments.present) {
      map['tts_total_segments'] = Variable<int>(ttsTotalSegments.value);
    }
    if (userTagsJson.present) {
      map['user_tags_json'] = Variable<String>(userTagsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesCompanion(')
          ..write('id: $id, ')
          ..write('canonicalUrl: $canonicalUrl, ')
          ..write('contentHash: $contentHash, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('rssSummary: $rssSummary, ')
          ..write('fullContentHtml: $fullContentHtml, ')
          ..write('fullContentStatus: $fullContentStatus, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('readTimeMins: $readTimeMins, ')
          ..write('isRead: $isRead, ')
          ..write('readAt: $readAt, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('bookmarkedAt: $bookmarkedAt, ')
          ..write('readingProgress: $readingProgress, ')
          ..write('ttsSegmentIndex: $ttsSegmentIndex, ')
          ..write('ttsTotalSegments: $ttsTotalSegments, ')
          ..write('userTagsJson: $userTagsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArticleSourcesTable extends ArticleSources
    with TableInfo<$ArticleSourcesTable, ArticleSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticleSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES articles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [articleId, sourceId, guid, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'article_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArticleSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {articleId, sourceId};
  @override
  ArticleSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArticleSource(
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ArticleSourcesTable createAlias(String alias) {
    return $ArticleSourcesTable(attachedDatabase, alias);
  }
}

class ArticleSource extends DataClass implements Insertable<ArticleSource> {
  final String articleId;
  final String sourceId;
  final String? guid;
  final DateTime fetchedAt;
  const ArticleSource({
    required this.articleId,
    required this.sourceId,
    this.guid,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['article_id'] = Variable<String>(articleId);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || guid != null) {
      map['guid'] = Variable<String>(guid);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ArticleSourcesCompanion toCompanion(bool nullToAbsent) {
    return ArticleSourcesCompanion(
      articleId: Value(articleId),
      sourceId: Value(sourceId),
      guid: guid == null && nullToAbsent ? const Value.absent() : Value(guid),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory ArticleSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArticleSource(
      articleId: serializer.fromJson<String>(json['articleId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      guid: serializer.fromJson<String?>(json['guid']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'articleId': serializer.toJson<String>(articleId),
      'sourceId': serializer.toJson<String>(sourceId),
      'guid': serializer.toJson<String?>(guid),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  ArticleSource copyWith({
    String? articleId,
    String? sourceId,
    Value<String?> guid = const Value.absent(),
    DateTime? fetchedAt,
  }) => ArticleSource(
    articleId: articleId ?? this.articleId,
    sourceId: sourceId ?? this.sourceId,
    guid: guid.present ? guid.value : this.guid,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  ArticleSource copyWithCompanion(ArticleSourcesCompanion data) {
    return ArticleSource(
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      guid: data.guid.present ? data.guid.value : this.guid,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArticleSource(')
          ..write('articleId: $articleId, ')
          ..write('sourceId: $sourceId, ')
          ..write('guid: $guid, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(articleId, sourceId, guid, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArticleSource &&
          other.articleId == this.articleId &&
          other.sourceId == this.sourceId &&
          other.guid == this.guid &&
          other.fetchedAt == this.fetchedAt);
}

class ArticleSourcesCompanion extends UpdateCompanion<ArticleSource> {
  final Value<String> articleId;
  final Value<String> sourceId;
  final Value<String?> guid;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ArticleSourcesCompanion({
    this.articleId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.guid = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticleSourcesCompanion.insert({
    required String articleId,
    required String sourceId,
    this.guid = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : articleId = Value(articleId),
       sourceId = Value(sourceId),
       fetchedAt = Value(fetchedAt);
  static Insertable<ArticleSource> custom({
    Expression<String>? articleId,
    Expression<String>? sourceId,
    Expression<String>? guid,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (articleId != null) 'article_id': articleId,
      if (sourceId != null) 'source_id': sourceId,
      if (guid != null) 'guid': guid,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticleSourcesCompanion copyWith({
    Value<String>? articleId,
    Value<String>? sourceId,
    Value<String?>? guid,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ArticleSourcesCompanion(
      articleId: articleId ?? this.articleId,
      sourceId: sourceId ?? this.sourceId,
      guid: guid ?? this.guid,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticleSourcesCompanion(')
          ..write('articleId: $articleId, ')
          ..write('sourceId: $sourceId, ')
          ..write('guid: $guid, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArticleExamRelevanceTable extends ArticleExamRelevance
    with TableInfo<$ArticleExamRelevanceTable, ArticleExamRelevanceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticleExamRelevanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES articles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _relevanceScoreMeta = const VerificationMeta(
    'relevanceScore',
  );
  @override
  late final GeneratedColumn<int> relevanceScore = GeneratedColumn<int>(
    'relevance_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _syllabusTagsJsonMeta = const VerificationMeta(
    'syllabusTagsJson',
  );
  @override
  late final GeneratedColumn<String> syllabusTagsJson = GeneratedColumn<String>(
    'syllabus_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _isNoiseDemotedMeta = const VerificationMeta(
    'isNoiseDemoted',
  );
  @override
  late final GeneratedColumn<bool> isNoiseDemoted = GeneratedColumn<bool>(
    'is_noise_demoted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_noise_demoted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    articleId,
    examId,
    relevanceScore,
    syllabusTagsJson,
    isNoiseDemoted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'article_exam_relevance';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArticleExamRelevanceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('relevance_score')) {
      context.handle(
        _relevanceScoreMeta,
        relevanceScore.isAcceptableOrUnknown(
          data['relevance_score']!,
          _relevanceScoreMeta,
        ),
      );
    }
    if (data.containsKey('syllabus_tags_json')) {
      context.handle(
        _syllabusTagsJsonMeta,
        syllabusTagsJson.isAcceptableOrUnknown(
          data['syllabus_tags_json']!,
          _syllabusTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_noise_demoted')) {
      context.handle(
        _isNoiseDemotedMeta,
        isNoiseDemoted.isAcceptableOrUnknown(
          data['is_noise_demoted']!,
          _isNoiseDemotedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {articleId, examId};
  @override
  ArticleExamRelevanceData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArticleExamRelevanceData(
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      relevanceScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relevance_score'],
      )!,
      syllabusTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syllabus_tags_json'],
      )!,
      isNoiseDemoted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_noise_demoted'],
      )!,
    );
  }

  @override
  $ArticleExamRelevanceTable createAlias(String alias) {
    return $ArticleExamRelevanceTable(attachedDatabase, alias);
  }
}

class ArticleExamRelevanceData extends DataClass
    implements Insertable<ArticleExamRelevanceData> {
  final String articleId;
  final String examId;
  final int relevanceScore;
  final String syllabusTagsJson;
  final bool isNoiseDemoted;
  const ArticleExamRelevanceData({
    required this.articleId,
    required this.examId,
    required this.relevanceScore,
    required this.syllabusTagsJson,
    required this.isNoiseDemoted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['article_id'] = Variable<String>(articleId);
    map['exam_id'] = Variable<String>(examId);
    map['relevance_score'] = Variable<int>(relevanceScore);
    map['syllabus_tags_json'] = Variable<String>(syllabusTagsJson);
    map['is_noise_demoted'] = Variable<bool>(isNoiseDemoted);
    return map;
  }

  ArticleExamRelevanceCompanion toCompanion(bool nullToAbsent) {
    return ArticleExamRelevanceCompanion(
      articleId: Value(articleId),
      examId: Value(examId),
      relevanceScore: Value(relevanceScore),
      syllabusTagsJson: Value(syllabusTagsJson),
      isNoiseDemoted: Value(isNoiseDemoted),
    );
  }

  factory ArticleExamRelevanceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArticleExamRelevanceData(
      articleId: serializer.fromJson<String>(json['articleId']),
      examId: serializer.fromJson<String>(json['examId']),
      relevanceScore: serializer.fromJson<int>(json['relevanceScore']),
      syllabusTagsJson: serializer.fromJson<String>(json['syllabusTagsJson']),
      isNoiseDemoted: serializer.fromJson<bool>(json['isNoiseDemoted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'articleId': serializer.toJson<String>(articleId),
      'examId': serializer.toJson<String>(examId),
      'relevanceScore': serializer.toJson<int>(relevanceScore),
      'syllabusTagsJson': serializer.toJson<String>(syllabusTagsJson),
      'isNoiseDemoted': serializer.toJson<bool>(isNoiseDemoted),
    };
  }

  ArticleExamRelevanceData copyWith({
    String? articleId,
    String? examId,
    int? relevanceScore,
    String? syllabusTagsJson,
    bool? isNoiseDemoted,
  }) => ArticleExamRelevanceData(
    articleId: articleId ?? this.articleId,
    examId: examId ?? this.examId,
    relevanceScore: relevanceScore ?? this.relevanceScore,
    syllabusTagsJson: syllabusTagsJson ?? this.syllabusTagsJson,
    isNoiseDemoted: isNoiseDemoted ?? this.isNoiseDemoted,
  );
  ArticleExamRelevanceData copyWithCompanion(
    ArticleExamRelevanceCompanion data,
  ) {
    return ArticleExamRelevanceData(
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      examId: data.examId.present ? data.examId.value : this.examId,
      relevanceScore: data.relevanceScore.present
          ? data.relevanceScore.value
          : this.relevanceScore,
      syllabusTagsJson: data.syllabusTagsJson.present
          ? data.syllabusTagsJson.value
          : this.syllabusTagsJson,
      isNoiseDemoted: data.isNoiseDemoted.present
          ? data.isNoiseDemoted.value
          : this.isNoiseDemoted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArticleExamRelevanceData(')
          ..write('articleId: $articleId, ')
          ..write('examId: $examId, ')
          ..write('relevanceScore: $relevanceScore, ')
          ..write('syllabusTagsJson: $syllabusTagsJson, ')
          ..write('isNoiseDemoted: $isNoiseDemoted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    articleId,
    examId,
    relevanceScore,
    syllabusTagsJson,
    isNoiseDemoted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArticleExamRelevanceData &&
          other.articleId == this.articleId &&
          other.examId == this.examId &&
          other.relevanceScore == this.relevanceScore &&
          other.syllabusTagsJson == this.syllabusTagsJson &&
          other.isNoiseDemoted == this.isNoiseDemoted);
}

class ArticleExamRelevanceCompanion
    extends UpdateCompanion<ArticleExamRelevanceData> {
  final Value<String> articleId;
  final Value<String> examId;
  final Value<int> relevanceScore;
  final Value<String> syllabusTagsJson;
  final Value<bool> isNoiseDemoted;
  final Value<int> rowid;
  const ArticleExamRelevanceCompanion({
    this.articleId = const Value.absent(),
    this.examId = const Value.absent(),
    this.relevanceScore = const Value.absent(),
    this.syllabusTagsJson = const Value.absent(),
    this.isNoiseDemoted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticleExamRelevanceCompanion.insert({
    required String articleId,
    required String examId,
    this.relevanceScore = const Value.absent(),
    this.syllabusTagsJson = const Value.absent(),
    this.isNoiseDemoted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : articleId = Value(articleId),
       examId = Value(examId);
  static Insertable<ArticleExamRelevanceData> custom({
    Expression<String>? articleId,
    Expression<String>? examId,
    Expression<int>? relevanceScore,
    Expression<String>? syllabusTagsJson,
    Expression<bool>? isNoiseDemoted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (articleId != null) 'article_id': articleId,
      if (examId != null) 'exam_id': examId,
      if (relevanceScore != null) 'relevance_score': relevanceScore,
      if (syllabusTagsJson != null) 'syllabus_tags_json': syllabusTagsJson,
      if (isNoiseDemoted != null) 'is_noise_demoted': isNoiseDemoted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticleExamRelevanceCompanion copyWith({
    Value<String>? articleId,
    Value<String>? examId,
    Value<int>? relevanceScore,
    Value<String>? syllabusTagsJson,
    Value<bool>? isNoiseDemoted,
    Value<int>? rowid,
  }) {
    return ArticleExamRelevanceCompanion(
      articleId: articleId ?? this.articleId,
      examId: examId ?? this.examId,
      relevanceScore: relevanceScore ?? this.relevanceScore,
      syllabusTagsJson: syllabusTagsJson ?? this.syllabusTagsJson,
      isNoiseDemoted: isNoiseDemoted ?? this.isNoiseDemoted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (relevanceScore.present) {
      map['relevance_score'] = Variable<int>(relevanceScore.value);
    }
    if (syllabusTagsJson.present) {
      map['syllabus_tags_json'] = Variable<String>(syllabusTagsJson.value);
    }
    if (isNoiseDemoted.present) {
      map['is_noise_demoted'] = Variable<bool>(isNoiseDemoted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticleExamRelevanceCompanion(')
          ..write('articleId: $articleId, ')
          ..write('examId: $examId, ')
          ..write('relevanceScore: $relevanceScore, ')
          ..write('syllabusTagsJson: $syllabusTagsJson, ')
          ..write('isNoiseDemoted: $isNoiseDemoted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExamsTable exams = $ExamsTable(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $ExamSourcesTable examSources = $ExamSourcesTable(this);
  late final $ArticlesTable articles = $ArticlesTable(this);
  late final $ArticleSourcesTable articleSources = $ArticleSourcesTable(this);
  late final $ArticleExamRelevanceTable articleExamRelevance =
      $ArticleExamRelevanceTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exams,
    sources,
    examSources,
    articles,
    articleSources,
    articleExamRelevance,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_sources', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_sources', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('article_sources', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('article_sources', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('article_exam_relevance', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('article_exam_relevance', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ExamsTableCreateCompanionBuilder = ExamsCompanion Function({
  required String id,
  required String name,
  required String shortName,
  Value<String> tagline,
  required int accentColorHex,
  Value<bool> isSelected,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$ExamsTableUpdateCompanionBuilder = ExamsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> shortName,
  Value<String> tagline,
  Value<int> accentColorHex,
  Value<bool> isSelected,
  Value<int> sortOrder,
  Value<int> rowid,
});

final class $$ExamsTableReferences
    extends BaseReferences<_$AppDatabase, $ExamsTable, Exam> {
  $$ExamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExamSourcesTable, List<ExamSource>>
  _examSourcesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examSources,
    aliasName: 'exams__id__exam_sources__exam_id',
  );

  $$ExamSourcesTableProcessedTableManager get examSourcesRefs {
    final manager = $$ExamSourcesTableTableManager(
      $_db,
      $_db.examSources,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examSourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ArticleExamRelevanceTable,
    List<ArticleExamRelevanceData>
  >
  _articleExamRelevanceRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.articleExamRelevance,
        aliasName: 'exams__id__article_exam_relevance__exam_id',
      );

  $$ArticleExamRelevanceTableProcessedTableManager
  get articleExamRelevanceRefs {
    final manager = $$ArticleExamRelevanceTableTableManager(
      $_db,
      $_db.articleExamRelevance,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _articleExamRelevanceRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamsTableFilterComposer extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableFilterComposer({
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

  ColumnFilters<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagline => $composableBuilder(
    column: $table.tagline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> examSourcesRefs(
    Expression<bool> Function($$ExamSourcesTableFilterComposer f) f,
  ) {
    final $$ExamSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSources,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSourcesTableFilterComposer(
            $db: $db,
            $table: $db.examSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> articleExamRelevanceRefs(
    Expression<bool> Function($$ArticleExamRelevanceTableFilterComposer f) f,
  ) {
    final $$ArticleExamRelevanceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleExamRelevance,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleExamRelevanceTableFilterComposer(
            $db: $db,
            $table: $db.articleExamRelevance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableOrderingComposer({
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

  ColumnOrderings<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagline => $composableBuilder(
    column: $table.tagline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableAnnotationComposer({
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

  GeneratedColumn<String> get shortName =>
      $composableBuilder(column: $table.shortName, builder: (column) => column);

  GeneratedColumn<String> get tagline =>
      $composableBuilder(column: $table.tagline, builder: (column) => column);

  GeneratedColumn<int> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> examSourcesRefs<T extends Object>(
    Expression<T> Function($$ExamSourcesTableAnnotationComposer a) f,
  ) {
    final $$ExamSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSources,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.examSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> articleExamRelevanceRefs<T extends Object>(
    Expression<T> Function($$ArticleExamRelevanceTableAnnotationComposer a) f,
  ) {
    final $$ArticleExamRelevanceTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.articleExamRelevance,
          getReferencedColumn: (t) => t.examId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ArticleExamRelevanceTableAnnotationComposer(
                $db: $db,
                $table: $db.articleExamRelevance,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamsTable,
          Exam,
          $$ExamsTableFilterComposer,
          $$ExamsTableOrderingComposer,
          $$ExamsTableAnnotationComposer,
          $$ExamsTableCreateCompanionBuilder,
          $$ExamsTableUpdateCompanionBuilder,
          (Exam, $$ExamsTableReferences),
          Exam,
          PrefetchHooks Function({
            bool examSourcesRefs,
            bool articleExamRelevanceRefs,
          })
        > {
  $$ExamsTableTableManager(_$AppDatabase db, $ExamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shortName = const Value.absent(),
                Value<String> tagline = const Value.absent(),
                Value<int> accentColorHex = const Value.absent(),
                Value<bool> isSelected = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamsCompanion(
                id: id,
                name: name,
                shortName: shortName,
                tagline: tagline,
                accentColorHex: accentColorHex,
                isSelected: isSelected,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String shortName,
                Value<String> tagline = const Value.absent(),
                required int accentColorHex,
                Value<bool> isSelected = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamsCompanion.insert(
                id: id,
                name: name,
                shortName: shortName,
                tagline: tagline,
                accentColorHex: accentColorHex,
                isSelected: isSelected,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamsTable, Exam>(table),
                  $$ExamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examSourcesRefs = false, articleExamRelevanceRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (examSourcesRefs) db.examSources,
                    if (articleExamRelevanceRefs) db.articleExamRelevance,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (examSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTable,
                          ExamSource,
                          $ExamSourcesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._examSourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(
                                db,
                                table,
                                p0,
                              ).examSourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (articleExamRelevanceRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTable,
                          ArticleExamRelevanceData,
                          $ArticleExamRelevanceTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._articleExamRelevanceRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(
                                db,
                                table,
                                p0,
                              ).articleExamRelevanceRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamsTable,
      Exam,
      $$ExamsTableFilterComposer,
      $$ExamsTableOrderingComposer,
      $$ExamsTableAnnotationComposer,
      $$ExamsTableCreateCompanionBuilder,
      $$ExamsTableUpdateCompanionBuilder,
      (Exam, $$ExamsTableReferences),
      Exam,
      PrefetchHooks Function({
        bool examSourcesRefs,
        bool articleExamRelevanceRefs,
      })
    >;
typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  required String id,
  required String title,
  required String feedUrl,
  Value<String> siteUrl,
  Value<String> publisher,
  Value<String> category,
  Value<bool> isOfficialGov,
  Value<bool> isEnabled,
  Value<String?> etag,
  Value<String?> lastModified,
  Value<DateTime?> lastSyncedAt,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> feedUrl,
  Value<String> siteUrl,
  Value<String> publisher,
  Value<String> category,
  Value<bool> isOfficialGov,
  Value<bool> isEnabled,
  Value<String?> etag,
  Value<String?> lastModified,
  Value<DateTime?> lastSyncedAt,
  Value<String?> lastError,
  Value<int> rowid,
});

final class $$SourcesTableReferences
    extends BaseReferences<_$AppDatabase, $SourcesTable, Source> {
  $$SourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExamSourcesTable, List<ExamSource>>
  _examSourcesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examSources,
    aliasName: 'sources__id__exam_sources__source_id',
  );

  $$ExamSourcesTableProcessedTableManager get examSourcesRefs {
    final manager = $$ExamSourcesTableTableManager(
      $_db,
      $_db.examSources,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examSourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ArticleSourcesTable, List<ArticleSource>>
  _articleSourcesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.articleSources,
    aliasName: 'sources__id__article_sources__source_id',
  );

  $$ArticleSourcesTableProcessedTableManager get articleSourcesRefs {
    final manager = $$ArticleSourcesTableTableManager(
      $_db,
      $_db.articleSources,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_articleSourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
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

  ColumnFilters<String> get feedUrl => $composableBuilder(
    column: $table.feedUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siteUrl => $composableBuilder(
    column: $table.siteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOfficialGov => $composableBuilder(
    column: $table.isOfficialGov,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> examSourcesRefs(
    Expression<bool> Function($$ExamSourcesTableFilterComposer f) f,
  ) {
    final $$ExamSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSources,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSourcesTableFilterComposer(
            $db: $db,
            $table: $db.examSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> articleSourcesRefs(
    Expression<bool> Function($$ArticleSourcesTableFilterComposer f) f,
  ) {
    final $$ArticleSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleSources,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleSourcesTableFilterComposer(
            $db: $db,
            $table: $db.articleSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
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

  ColumnOrderings<String> get feedUrl => $composableBuilder(
    column: $table.feedUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siteUrl => $composableBuilder(
    column: $table.siteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOfficialGov => $composableBuilder(
    column: $table.isOfficialGov,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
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

  GeneratedColumn<String> get feedUrl =>
      $composableBuilder(column: $table.feedUrl, builder: (column) => column);

  GeneratedColumn<String> get siteUrl =>
      $composableBuilder(column: $table.siteUrl, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isOfficialGov => $composableBuilder(
    column: $table.isOfficialGov,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  Expression<T> examSourcesRefs<T extends Object>(
    Expression<T> Function($$ExamSourcesTableAnnotationComposer a) f,
  ) {
    final $$ExamSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSources,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.examSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> articleSourcesRefs<T extends Object>(
    Expression<T> Function($$ArticleSourcesTableAnnotationComposer a) f,
  ) {
    final $$ArticleSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleSources,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.articleSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourcesTable,
          Source,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (Source, $$SourcesTableReferences),
          Source,
          PrefetchHooks Function({
            bool examSourcesRefs,
            bool articleSourcesRefs,
          })
        > {
  $$SourcesTableTableManager(_$AppDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> feedUrl = const Value.absent(),
                Value<String> siteUrl = const Value.absent(),
                Value<String> publisher = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> isOfficialGov = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                title: title,
                feedUrl: feedUrl,
                siteUrl: siteUrl,
                publisher: publisher,
                category: category,
                isOfficialGov: isOfficialGov,
                isEnabled: isEnabled,
                etag: etag,
                lastModified: lastModified,
                lastSyncedAt: lastSyncedAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String feedUrl,
                Value<String> siteUrl = const Value.absent(),
                Value<String> publisher = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> isOfficialGov = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                title: title,
                feedUrl: feedUrl,
                siteUrl: siteUrl,
                publisher: publisher,
                category: category,
                isOfficialGov: isOfficialGov,
                isEnabled: isEnabled,
                etag: etag,
                lastModified: lastModified,
                lastSyncedAt: lastSyncedAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, Source>(table),
                  $$SourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examSourcesRefs = false, articleSourcesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (examSourcesRefs) db.examSources,
                    if (articleSourcesRefs) db.articleSources,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (examSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          Source,
                          $SourcesTable,
                          ExamSource,
                          $ExamSourcesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._examSourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).examSourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (articleSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          Source,
                          $SourcesTable,
                          ArticleSource,
                          $ArticleSourcesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._articleSourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).articleSourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourcesTable,
      Source,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (Source, $$SourcesTableReferences),
      Source,
      PrefetchHooks Function({bool examSourcesRefs, bool articleSourcesRefs})
    >;
typedef $$ExamSourcesTableCreateCompanionBuilder =
    ExamSourcesCompanion Function({
      required String examId,
      required String sourceId,
      Value<int> priorityWeight,
      Value<String> defaultTagsJson,
      Value<int> rowid,
    });
typedef $$ExamSourcesTableUpdateCompanionBuilder =
    ExamSourcesCompanion Function({
      Value<String> examId,
      Value<String> sourceId,
      Value<int> priorityWeight,
      Value<String> defaultTagsJson,
      Value<int> rowid,
    });

final class $$ExamSourcesTableReferences
    extends BaseReferences<_$AppDatabase, $ExamSourcesTable, ExamSource> {
  $$ExamSourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('exam_sources__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<String>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('exam_sources__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExamSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $ExamSourcesTable> {
  $$ExamSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get priorityWeight => $composableBuilder(
    column: $table.priorityWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultTagsJson => $composableBuilder(
    column: $table.defaultTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamSourcesTable> {
  $$ExamSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get priorityWeight => $composableBuilder(
    column: $table.priorityWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultTagsJson => $composableBuilder(
    column: $table.defaultTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamSourcesTable> {
  $$ExamSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get priorityWeight => $composableBuilder(
    column: $table.priorityWeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultTagsJson => $composableBuilder(
    column: $table.defaultTagsJson,
    builder: (column) => column,
  );

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamSourcesTable,
          ExamSource,
          $$ExamSourcesTableFilterComposer,
          $$ExamSourcesTableOrderingComposer,
          $$ExamSourcesTableAnnotationComposer,
          $$ExamSourcesTableCreateCompanionBuilder,
          $$ExamSourcesTableUpdateCompanionBuilder,
          (ExamSource, $$ExamSourcesTableReferences),
          ExamSource,
          PrefetchHooks Function({bool examId, bool sourceId})
        > {
  $$ExamSourcesTableTableManager(_$AppDatabase db, $ExamSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> examId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<int> priorityWeight = const Value.absent(),
                Value<String> defaultTagsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSourcesCompanion(
                examId: examId,
                sourceId: sourceId,
                priorityWeight: priorityWeight,
                defaultTagsJson: defaultTagsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String examId,
                required String sourceId,
                Value<int> priorityWeight = const Value.absent(),
                Value<String> defaultTagsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSourcesCompanion.insert(
                examId: examId,
                sourceId: sourceId,
                priorityWeight: priorityWeight,
                defaultTagsJson: defaultTagsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSourcesTable, ExamSource>(table),
                  $$ExamSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examId = false, sourceId = false}) {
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
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$ExamSourcesTableReferences
                            ._examIdTable(db),
                        referencedColumn: $$ExamSourcesTableReferences
                            ._examIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$ExamSourcesTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$ExamSourcesTableReferences
                            ._sourceIdTable(db)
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

typedef $$ExamSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamSourcesTable,
      ExamSource,
      $$ExamSourcesTableFilterComposer,
      $$ExamSourcesTableOrderingComposer,
      $$ExamSourcesTableAnnotationComposer,
      $$ExamSourcesTableCreateCompanionBuilder,
      $$ExamSourcesTableUpdateCompanionBuilder,
      (ExamSource, $$ExamSourcesTableReferences),
      ExamSource,
      PrefetchHooks Function({bool examId, bool sourceId})
    >;
typedef $$ArticlesTableCreateCompanionBuilder = ArticlesCompanion Function({
  required String id,
  required String canonicalUrl,
  required String contentHash,
  required String title,
  Value<String?> author,
  Value<String> rssSummary,
  Value<String?> fullContentHtml,
  Value<int> fullContentStatus,
  Value<String?> imageUrl,
  required DateTime publishedAt,
  Value<int> readTimeMins,
  Value<bool> isRead,
  Value<DateTime?> readAt,
  Value<bool> isBookmarked,
  Value<DateTime?> bookmarkedAt,
  Value<double> readingProgress,
  Value<int> ttsSegmentIndex,
  Value<int> ttsTotalSegments,
  Value<String> userTagsJson,
  Value<int> rowid,
});
typedef $$ArticlesTableUpdateCompanionBuilder = ArticlesCompanion Function({
  Value<String> id,
  Value<String> canonicalUrl,
  Value<String> contentHash,
  Value<String> title,
  Value<String?> author,
  Value<String> rssSummary,
  Value<String?> fullContentHtml,
  Value<int> fullContentStatus,
  Value<String?> imageUrl,
  Value<DateTime> publishedAt,
  Value<int> readTimeMins,
  Value<bool> isRead,
  Value<DateTime?> readAt,
  Value<bool> isBookmarked,
  Value<DateTime?> bookmarkedAt,
  Value<double> readingProgress,
  Value<int> ttsSegmentIndex,
  Value<int> ttsTotalSegments,
  Value<String> userTagsJson,
  Value<int> rowid,
});

final class $$ArticlesTableReferences
    extends BaseReferences<_$AppDatabase, $ArticlesTable, Article> {
  $$ArticlesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ArticleSourcesTable, List<ArticleSource>>
  _articleSourcesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.articleSources,
    aliasName: 'articles__id__article_sources__article_id',
  );

  $$ArticleSourcesTableProcessedTableManager get articleSourcesRefs {
    final manager = $$ArticleSourcesTableTableManager(
      $_db,
      $_db.articleSources,
    ).filter((f) => f.articleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_articleSourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ArticleExamRelevanceTable,
    List<ArticleExamRelevanceData>
  >
  _articleExamRelevanceRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.articleExamRelevance,
        aliasName: 'articles__id__article_exam_relevance__article_id',
      );

  $$ArticleExamRelevanceTableProcessedTableManager
  get articleExamRelevanceRefs {
    final manager = $$ArticleExamRelevanceTableTableManager(
      $_db,
      $_db.articleExamRelevance,
    ).filter((f) => f.articleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _articleExamRelevanceRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ArticlesTableFilterComposer
    extends Composer<_$AppDatabase, $ArticlesTable> {
  $$ArticlesTableFilterComposer({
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

  ColumnFilters<String> get canonicalUrl => $composableBuilder(
    column: $table.canonicalUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rssSummary => $composableBuilder(
    column: $table.rssSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullContentHtml => $composableBuilder(
    column: $table.fullContentHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fullContentStatus => $composableBuilder(
    column: $table.fullContentStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readTimeMins => $composableBuilder(
    column: $table.readTimeMins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bookmarkedAt => $composableBuilder(
    column: $table.bookmarkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ttsSegmentIndex => $composableBuilder(
    column: $table.ttsSegmentIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ttsTotalSegments => $composableBuilder(
    column: $table.ttsTotalSegments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userTagsJson => $composableBuilder(
    column: $table.userTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> articleSourcesRefs(
    Expression<bool> Function($$ArticleSourcesTableFilterComposer f) f,
  ) {
    final $$ArticleSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleSources,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleSourcesTableFilterComposer(
            $db: $db,
            $table: $db.articleSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> articleExamRelevanceRefs(
    Expression<bool> Function($$ArticleExamRelevanceTableFilterComposer f) f,
  ) {
    final $$ArticleExamRelevanceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleExamRelevance,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleExamRelevanceTableFilterComposer(
            $db: $db,
            $table: $db.articleExamRelevance,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticlesTableOrderingComposer
    extends Composer<_$AppDatabase, $ArticlesTable> {
  $$ArticlesTableOrderingComposer({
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

  ColumnOrderings<String> get canonicalUrl => $composableBuilder(
    column: $table.canonicalUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rssSummary => $composableBuilder(
    column: $table.rssSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullContentHtml => $composableBuilder(
    column: $table.fullContentHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fullContentStatus => $composableBuilder(
    column: $table.fullContentStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readTimeMins => $composableBuilder(
    column: $table.readTimeMins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bookmarkedAt => $composableBuilder(
    column: $table.bookmarkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ttsSegmentIndex => $composableBuilder(
    column: $table.ttsSegmentIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ttsTotalSegments => $composableBuilder(
    column: $table.ttsTotalSegments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userTagsJson => $composableBuilder(
    column: $table.userTagsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArticlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArticlesTable> {
  $$ArticlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get canonicalUrl => $composableBuilder(
    column: $table.canonicalUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get rssSummary => $composableBuilder(
    column: $table.rssSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullContentHtml => $composableBuilder(
    column: $table.fullContentHtml,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fullContentStatus => $composableBuilder(
    column: $table.fullContentStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readTimeMins => $composableBuilder(
    column: $table.readTimeMins,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bookmarkedAt => $composableBuilder(
    column: $table.bookmarkedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ttsSegmentIndex => $composableBuilder(
    column: $table.ttsSegmentIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ttsTotalSegments => $composableBuilder(
    column: $table.ttsTotalSegments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userTagsJson => $composableBuilder(
    column: $table.userTagsJson,
    builder: (column) => column,
  );

  Expression<T> articleSourcesRefs<T extends Object>(
    Expression<T> Function($$ArticleSourcesTableAnnotationComposer a) f,
  ) {
    final $$ArticleSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleSources,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.articleSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> articleExamRelevanceRefs<T extends Object>(
    Expression<T> Function($$ArticleExamRelevanceTableAnnotationComposer a) f,
  ) {
    final $$ArticleExamRelevanceTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.articleExamRelevance,
          getReferencedColumn: (t) => t.articleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ArticleExamRelevanceTableAnnotationComposer(
                $db: $db,
                $table: $db.articleExamRelevance,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ArticlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArticlesTable,
          Article,
          $$ArticlesTableFilterComposer,
          $$ArticlesTableOrderingComposer,
          $$ArticlesTableAnnotationComposer,
          $$ArticlesTableCreateCompanionBuilder,
          $$ArticlesTableUpdateCompanionBuilder,
          (Article, $$ArticlesTableReferences),
          Article,
          PrefetchHooks Function({
            bool articleSourcesRefs,
            bool articleExamRelevanceRefs,
          })
        > {
  $$ArticlesTableTableManager(_$AppDatabase db, $ArticlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArticlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> canonicalUrl = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String> rssSummary = const Value.absent(),
                Value<String?> fullContentHtml = const Value.absent(),
                Value<int> fullContentStatus = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
                Value<int> readTimeMins = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<DateTime?> bookmarkedAt = const Value.absent(),
                Value<double> readingProgress = const Value.absent(),
                Value<int> ttsSegmentIndex = const Value.absent(),
                Value<int> ttsTotalSegments = const Value.absent(),
                Value<String> userTagsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesCompanion(
                id: id,
                canonicalUrl: canonicalUrl,
                contentHash: contentHash,
                title: title,
                author: author,
                rssSummary: rssSummary,
                fullContentHtml: fullContentHtml,
                fullContentStatus: fullContentStatus,
                imageUrl: imageUrl,
                publishedAt: publishedAt,
                readTimeMins: readTimeMins,
                isRead: isRead,
                readAt: readAt,
                isBookmarked: isBookmarked,
                bookmarkedAt: bookmarkedAt,
                readingProgress: readingProgress,
                ttsSegmentIndex: ttsSegmentIndex,
                ttsTotalSegments: ttsTotalSegments,
                userTagsJson: userTagsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String canonicalUrl,
                required String contentHash,
                required String title,
                Value<String?> author = const Value.absent(),
                Value<String> rssSummary = const Value.absent(),
                Value<String?> fullContentHtml = const Value.absent(),
                Value<int> fullContentStatus = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                required DateTime publishedAt,
                Value<int> readTimeMins = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<DateTime?> bookmarkedAt = const Value.absent(),
                Value<double> readingProgress = const Value.absent(),
                Value<int> ttsSegmentIndex = const Value.absent(),
                Value<int> ttsTotalSegments = const Value.absent(),
                Value<String> userTagsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesCompanion.insert(
                id: id,
                canonicalUrl: canonicalUrl,
                contentHash: contentHash,
                title: title,
                author: author,
                rssSummary: rssSummary,
                fullContentHtml: fullContentHtml,
                fullContentStatus: fullContentStatus,
                imageUrl: imageUrl,
                publishedAt: publishedAt,
                readTimeMins: readTimeMins,
                isRead: isRead,
                readAt: readAt,
                isBookmarked: isBookmarked,
                bookmarkedAt: bookmarkedAt,
                readingProgress: readingProgress,
                ttsSegmentIndex: ttsSegmentIndex,
                ttsTotalSegments: ttsTotalSegments,
                userTagsJson: userTagsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArticlesTable, Article>(table),
                  $$ArticlesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({articleSourcesRefs = false, articleExamRelevanceRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (articleSourcesRefs) db.articleSources,
                    if (articleExamRelevanceRefs) db.articleExamRelevance,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (articleSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          Article,
                          $ArticlesTable,
                          ArticleSource,
                          $ArticleSourcesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArticlesTableReferences
                              ._articleSourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArticlesTableReferences(
                                db,
                                table,
                                p0,
                              ).articleSourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'article_id',
                          typedResults: items,
                        ),
                      if (articleExamRelevanceRefs)
                        await $_getPrefetchedDataByColumns<
                          Article,
                          $ArticlesTable,
                          ArticleExamRelevanceData,
                          $ArticleExamRelevanceTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArticlesTableReferences
                              ._articleExamRelevanceRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArticlesTableReferences(
                                db,
                                table,
                                p0,
                              ).articleExamRelevanceRefs,
                          currentColumn: 'id',
                          referencedColumn: 'article_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ArticlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArticlesTable,
      Article,
      $$ArticlesTableFilterComposer,
      $$ArticlesTableOrderingComposer,
      $$ArticlesTableAnnotationComposer,
      $$ArticlesTableCreateCompanionBuilder,
      $$ArticlesTableUpdateCompanionBuilder,
      (Article, $$ArticlesTableReferences),
      Article,
      PrefetchHooks Function({
        bool articleSourcesRefs,
        bool articleExamRelevanceRefs,
      })
    >;
typedef $$ArticleSourcesTableCreateCompanionBuilder =
    ArticleSourcesCompanion Function({
      required String articleId,
      required String sourceId,
      Value<String?> guid,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$ArticleSourcesTableUpdateCompanionBuilder =
    ArticleSourcesCompanion Function({
      Value<String> articleId,
      Value<String> sourceId,
      Value<String?> guid,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

final class $$ArticleSourcesTableReferences
    extends BaseReferences<_$AppDatabase, $ArticleSourcesTable, ArticleSource> {
  $$ArticleSourcesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ArticlesTable _articleIdTable(_$AppDatabase db) =>
      db.articles.createAlias('article_sources__article_id__articles__id');

  $$ArticlesTableProcessedTableManager get articleId {
    final $_column = $_itemColumn<String>('article_id')!;

    final manager = $$ArticlesTableTableManager(
      $_db,
      $_db.articles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_articleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('article_sources__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArticleSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $ArticleSourcesTable> {
  $$ArticleSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ArticlesTableFilterComposer get articleId {
    final $$ArticlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableFilterComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $ArticleSourcesTable> {
  $$ArticleSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArticlesTableOrderingComposer get articleId {
    final $$ArticlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableOrderingComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArticleSourcesTable> {
  $$ArticleSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  $$ArticlesTableAnnotationComposer get articleId {
    final $$ArticlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableAnnotationComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArticleSourcesTable,
          ArticleSource,
          $$ArticleSourcesTableFilterComposer,
          $$ArticleSourcesTableOrderingComposer,
          $$ArticleSourcesTableAnnotationComposer,
          $$ArticleSourcesTableCreateCompanionBuilder,
          $$ArticleSourcesTableUpdateCompanionBuilder,
          (ArticleSource, $$ArticleSourcesTableReferences),
          ArticleSource,
          PrefetchHooks Function({bool articleId, bool sourceId})
        > {
  $$ArticleSourcesTableTableManager(
    _$AppDatabase db,
    $ArticleSourcesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticleSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticleSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArticleSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> articleId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> guid = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticleSourcesCompanion(
                articleId: articleId,
                sourceId: sourceId,
                guid: guid,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String articleId,
                required String sourceId,
                Value<String?> guid = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => ArticleSourcesCompanion.insert(
                articleId: articleId,
                sourceId: sourceId,
                guid: guid,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArticleSourcesTable, ArticleSource>(table),
                  $$ArticleSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({articleId = false, sourceId = false}) {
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
                    if (articleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.articleId,
                        referencedTable: $$ArticleSourcesTableReferences
                            ._articleIdTable(db),
                        referencedColumn: $$ArticleSourcesTableReferences
                            ._articleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$ArticleSourcesTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$ArticleSourcesTableReferences
                            ._sourceIdTable(db)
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

typedef $$ArticleSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArticleSourcesTable,
      ArticleSource,
      $$ArticleSourcesTableFilterComposer,
      $$ArticleSourcesTableOrderingComposer,
      $$ArticleSourcesTableAnnotationComposer,
      $$ArticleSourcesTableCreateCompanionBuilder,
      $$ArticleSourcesTableUpdateCompanionBuilder,
      (ArticleSource, $$ArticleSourcesTableReferences),
      ArticleSource,
      PrefetchHooks Function({bool articleId, bool sourceId})
    >;
typedef $$ArticleExamRelevanceTableCreateCompanionBuilder =
    ArticleExamRelevanceCompanion Function({
      required String articleId,
      required String examId,
      Value<int> relevanceScore,
      Value<String> syllabusTagsJson,
      Value<bool> isNoiseDemoted,
      Value<int> rowid,
    });
typedef $$ArticleExamRelevanceTableUpdateCompanionBuilder =
    ArticleExamRelevanceCompanion Function({
      Value<String> articleId,
      Value<String> examId,
      Value<int> relevanceScore,
      Value<String> syllabusTagsJson,
      Value<bool> isNoiseDemoted,
      Value<int> rowid,
    });

final class $$ArticleExamRelevanceTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ArticleExamRelevanceTable,
          ArticleExamRelevanceData
        > {
  $$ArticleExamRelevanceTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ArticlesTable _articleIdTable(_$AppDatabase db) => db.articles
      .createAlias('article_exam_relevance__article_id__articles__id');

  $$ArticlesTableProcessedTableManager get articleId {
    final $_column = $_itemColumn<String>('article_id')!;

    final manager = $$ArticlesTableTableManager(
      $_db,
      $_db.articles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_articleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('article_exam_relevance__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<String>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArticleExamRelevanceTableFilterComposer
    extends Composer<_$AppDatabase, $ArticleExamRelevanceTable> {
  $$ArticleExamRelevanceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get relevanceScore => $composableBuilder(
    column: $table.relevanceScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syllabusTagsJson => $composableBuilder(
    column: $table.syllabusTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNoiseDemoted => $composableBuilder(
    column: $table.isNoiseDemoted,
    builder: (column) => ColumnFilters(column),
  );

  $$ArticlesTableFilterComposer get articleId {
    final $$ArticlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableFilterComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleExamRelevanceTableOrderingComposer
    extends Composer<_$AppDatabase, $ArticleExamRelevanceTable> {
  $$ArticleExamRelevanceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get relevanceScore => $composableBuilder(
    column: $table.relevanceScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syllabusTagsJson => $composableBuilder(
    column: $table.syllabusTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNoiseDemoted => $composableBuilder(
    column: $table.isNoiseDemoted,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArticlesTableOrderingComposer get articleId {
    final $$ArticlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableOrderingComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleExamRelevanceTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArticleExamRelevanceTable> {
  $$ArticleExamRelevanceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get relevanceScore => $composableBuilder(
    column: $table.relevanceScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syllabusTagsJson => $composableBuilder(
    column: $table.syllabusTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isNoiseDemoted => $composableBuilder(
    column: $table.isNoiseDemoted,
    builder: (column) => column,
  );

  $$ArticlesTableAnnotationComposer get articleId {
    final $$ArticlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableAnnotationComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleExamRelevanceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArticleExamRelevanceTable,
          ArticleExamRelevanceData,
          $$ArticleExamRelevanceTableFilterComposer,
          $$ArticleExamRelevanceTableOrderingComposer,
          $$ArticleExamRelevanceTableAnnotationComposer,
          $$ArticleExamRelevanceTableCreateCompanionBuilder,
          $$ArticleExamRelevanceTableUpdateCompanionBuilder,
          (ArticleExamRelevanceData, $$ArticleExamRelevanceTableReferences),
          ArticleExamRelevanceData,
          PrefetchHooks Function({bool articleId, bool examId})
        > {
  $$ArticleExamRelevanceTableTableManager(
    _$AppDatabase db,
    $ArticleExamRelevanceTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticleExamRelevanceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticleExamRelevanceTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ArticleExamRelevanceTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> articleId = const Value.absent(),
                Value<String> examId = const Value.absent(),
                Value<int> relevanceScore = const Value.absent(),
                Value<String> syllabusTagsJson = const Value.absent(),
                Value<bool> isNoiseDemoted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticleExamRelevanceCompanion(
                articleId: articleId,
                examId: examId,
                relevanceScore: relevanceScore,
                syllabusTagsJson: syllabusTagsJson,
                isNoiseDemoted: isNoiseDemoted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String articleId,
                required String examId,
                Value<int> relevanceScore = const Value.absent(),
                Value<String> syllabusTagsJson = const Value.absent(),
                Value<bool> isNoiseDemoted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticleExamRelevanceCompanion.insert(
                articleId: articleId,
                examId: examId,
                relevanceScore: relevanceScore,
                syllabusTagsJson: syllabusTagsJson,
                isNoiseDemoted: isNoiseDemoted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ArticleExamRelevanceTable,
                    ArticleExamRelevanceData
                  >(table),
                  $$ArticleExamRelevanceTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({articleId = false, examId = false}) {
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
                    if (articleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.articleId,
                        referencedTable: $$ArticleExamRelevanceTableReferences
                            ._articleIdTable(db),
                        referencedColumn: $$ArticleExamRelevanceTableReferences
                            ._articleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$ArticleExamRelevanceTableReferences
                            ._examIdTable(db),
                        referencedColumn: $$ArticleExamRelevanceTableReferences
                            ._examIdTable(db)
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

typedef $$ArticleExamRelevanceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArticleExamRelevanceTable,
      ArticleExamRelevanceData,
      $$ArticleExamRelevanceTableFilterComposer,
      $$ArticleExamRelevanceTableOrderingComposer,
      $$ArticleExamRelevanceTableAnnotationComposer,
      $$ArticleExamRelevanceTableCreateCompanionBuilder,
      $$ArticleExamRelevanceTableUpdateCompanionBuilder,
      (ArticleExamRelevanceData, $$ArticleExamRelevanceTableReferences),
      ArticleExamRelevanceData,
      PrefetchHooks Function({bool articleId, bool examId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExamsTableTableManager get exams =>
      $$ExamsTableTableManager(_db, _db.exams);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$ExamSourcesTableTableManager get examSources =>
      $$ExamSourcesTableTableManager(_db, _db.examSources);
  $$ArticlesTableTableManager get articles =>
      $$ArticlesTableTableManager(_db, _db.articles);
  $$ArticleSourcesTableTableManager get articleSources =>
      $$ArticleSourcesTableTableManager(_db, _db.articleSources);
  $$ArticleExamRelevanceTableTableManager get articleExamRelevance =>
      $$ArticleExamRelevanceTableTableManager(_db, _db.articleExamRelevance);
}
