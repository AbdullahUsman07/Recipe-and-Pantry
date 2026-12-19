// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FavoriteRowsTable extends FavoriteRows
    with TableInfo<$FavoriteRowsTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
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
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, name, zone, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $FavoriteRowsTable createAlias(String alias) {
    return $FavoriteRowsTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final String itemId;
  final String name;
  final String zone;
  final DateTime savedAt;
  const FavoriteRow({
    required this.itemId,
    required this.name,
    required this.zone,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['name'] = Variable<String>(name);
    map['zone'] = Variable<String>(zone);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  FavoriteRowsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteRowsCompanion(
      itemId: Value(itemId),
      name: Value(name),
      zone: Value(zone),
      savedAt: Value(savedAt),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      name: serializer.fromJson<String>(json['name']),
      zone: serializer.fromJson<String>(json['zone']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'name': serializer.toJson<String>(name),
      'zone': serializer.toJson<String>(zone),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  FavoriteRow copyWith({
    String? itemId,
    String? name,
    String? zone,
    DateTime? savedAt,
  }) => FavoriteRow(
    itemId: itemId ?? this.itemId,
    name: name ?? this.name,
    zone: zone ?? this.zone,
    savedAt: savedAt ?? this.savedAt,
  );
  FavoriteRow copyWithCompanion(FavoriteRowsCompanion data) {
    return FavoriteRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      name: data.name.present ? data.name.value : this.name,
      zone: data.zone.present ? data.zone.value : this.zone,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('itemId: $itemId, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, name, zone, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.itemId == this.itemId &&
          other.name == this.name &&
          other.zone == this.zone &&
          other.savedAt == this.savedAt);
}

class FavoriteRowsCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<String> itemId;
  final Value<String> name;
  final Value<String> zone;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const FavoriteRowsCompanion({
    this.itemId = const Value.absent(),
    this.name = const Value.absent(),
    this.zone = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteRowsCompanion.insert({
    required String itemId,
    required String name,
    required String zone,
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       name = Value(name),
       zone = Value(zone);
  static Insertable<FavoriteRow> custom({
    Expression<String>? itemId,
    Expression<String>? name,
    Expression<String>? zone,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (name != null) 'name': name,
      if (zone != null) 'zone': zone,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteRowsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? name,
    Value<String>? zone,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return FavoriteRowsCompanion(
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      zone: zone ?? this.zone,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRowsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShoppingItemRowsTable extends ShoppingItemRows
    with TableInfo<$ShoppingItemRowsTable, ShoppingItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingItemRowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1 pc'),
  );
  static const VerificationMeta _fromRecipeMeta = const VerificationMeta(
    'fromRecipe',
  );
  @override
  late final GeneratedColumn<bool> fromRecipe = GeneratedColumn<bool>(
    'from_recipe',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_recipe" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    quantity,
    fromRecipe,
    checked,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_item_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingItemRow> instance, {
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
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('from_recipe')) {
      context.handle(
        _fromRecipeMeta,
        fromRecipe.isAcceptableOrUnknown(data['from_recipe']!, _fromRecipeMeta),
      );
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      )!,
      fromRecipe: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}from_recipe'],
      )!,
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ShoppingItemRowsTable createAlias(String alias) {
    return $ShoppingItemRowsTable(attachedDatabase, alias);
  }
}

class ShoppingItemRow extends DataClass implements Insertable<ShoppingItemRow> {
  final String id;
  final String name;
  final String quantity;
  final bool fromRecipe;
  final bool checked;
  final DateTime createdAt;
  const ShoppingItemRow({
    required this.id,
    required this.name,
    required this.quantity,
    required this.fromRecipe,
    required this.checked,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<String>(quantity);
    map['from_recipe'] = Variable<bool>(fromRecipe);
    map['checked'] = Variable<bool>(checked);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ShoppingItemRowsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingItemRowsCompanion(
      id: Value(id),
      name: Value(name),
      quantity: Value(quantity),
      fromRecipe: Value(fromRecipe),
      checked: Value(checked),
      createdAt: Value(createdAt),
    );
  }

  factory ShoppingItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingItemRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<String>(json['quantity']),
      fromRecipe: serializer.fromJson<bool>(json['fromRecipe']),
      checked: serializer.fromJson<bool>(json['checked']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<String>(quantity),
      'fromRecipe': serializer.toJson<bool>(fromRecipe),
      'checked': serializer.toJson<bool>(checked),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ShoppingItemRow copyWith({
    String? id,
    String? name,
    String? quantity,
    bool? fromRecipe,
    bool? checked,
    DateTime? createdAt,
  }) => ShoppingItemRow(
    id: id ?? this.id,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    fromRecipe: fromRecipe ?? this.fromRecipe,
    checked: checked ?? this.checked,
    createdAt: createdAt ?? this.createdAt,
  );
  ShoppingItemRow copyWithCompanion(ShoppingItemRowsCompanion data) {
    return ShoppingItemRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      fromRecipe: data.fromRecipe.present
          ? data.fromRecipe.value
          : this.fromRecipe,
      checked: data.checked.present ? data.checked.value : this.checked,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('fromRecipe: $fromRecipe, ')
          ..write('checked: $checked, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, quantity, fromRecipe, checked, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingItemRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.fromRecipe == this.fromRecipe &&
          other.checked == this.checked &&
          other.createdAt == this.createdAt);
}

class ShoppingItemRowsCompanion extends UpdateCompanion<ShoppingItemRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> quantity;
  final Value<bool> fromRecipe;
  final Value<bool> checked;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ShoppingItemRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.fromRecipe = const Value.absent(),
    this.checked = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingItemRowsCompanion.insert({
    required String id,
    required String name,
    this.quantity = const Value.absent(),
    this.fromRecipe = const Value.absent(),
    this.checked = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ShoppingItemRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? quantity,
    Expression<bool>? fromRecipe,
    Expression<bool>? checked,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (fromRecipe != null) 'from_recipe': fromRecipe,
      if (checked != null) 'checked': checked,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingItemRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? quantity,
    Value<bool>? fromRecipe,
    Value<bool>? checked,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ShoppingItemRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      fromRecipe: fromRecipe ?? this.fromRecipe,
      checked: checked ?? this.checked,
      createdAt: createdAt ?? this.createdAt,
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
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (fromRecipe.present) {
      map['from_recipe'] = Variable<bool>(fromRecipe.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('fromRecipe: $fromRecipe, ')
          ..write('checked: $checked, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MyRecipeRowsTable extends MyRecipeRows
    with TableInfo<$MyRecipeRowsTable, MyRecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MyRecipeRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _preparedCountMeta = const VerificationMeta(
    'preparedCount',
  );
  @override
  late final GeneratedColumn<int> preparedCount = GeneratedColumn<int>(
    'prepared_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPreparedAtMeta = const VerificationMeta(
    'lastPreparedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPreparedAt =
      GeneratedColumn<DateTime>(
        'last_prepared_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    snapshot,
    isFavorite,
    preparedCount,
    lastPreparedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'my_recipe_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MyRecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('prepared_count')) {
      context.handle(
        _preparedCountMeta,
        preparedCount.isAcceptableOrUnknown(
          data['prepared_count']!,
          _preparedCountMeta,
        ),
      );
    }
    if (data.containsKey('last_prepared_at')) {
      context.handle(
        _lastPreparedAtMeta,
        lastPreparedAt.isAcceptableOrUnknown(
          data['last_prepared_at']!,
          _lastPreparedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MyRecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MyRecipeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      preparedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prepared_count'],
      )!,
      lastPreparedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_prepared_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MyRecipeRowsTable createAlias(String alias) {
    return $MyRecipeRowsTable(attachedDatabase, alias);
  }
}

class MyRecipeRow extends DataClass implements Insertable<MyRecipeRow> {
  final String id;
  final String snapshot;
  final bool isFavorite;
  final int preparedCount;
  final DateTime? lastPreparedAt;
  final DateTime updatedAt;
  const MyRecipeRow({
    required this.id,
    required this.snapshot,
    required this.isFavorite,
    required this.preparedCount,
    this.lastPreparedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['snapshot'] = Variable<String>(snapshot);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['prepared_count'] = Variable<int>(preparedCount);
    if (!nullToAbsent || lastPreparedAt != null) {
      map['last_prepared_at'] = Variable<DateTime>(lastPreparedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MyRecipeRowsCompanion toCompanion(bool nullToAbsent) {
    return MyRecipeRowsCompanion(
      id: Value(id),
      snapshot: Value(snapshot),
      isFavorite: Value(isFavorite),
      preparedCount: Value(preparedCount),
      lastPreparedAt: lastPreparedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPreparedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MyRecipeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MyRecipeRow(
      id: serializer.fromJson<String>(json['id']),
      snapshot: serializer.fromJson<String>(json['snapshot']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      preparedCount: serializer.fromJson<int>(json['preparedCount']),
      lastPreparedAt: serializer.fromJson<DateTime?>(json['lastPreparedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'snapshot': serializer.toJson<String>(snapshot),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'preparedCount': serializer.toJson<int>(preparedCount),
      'lastPreparedAt': serializer.toJson<DateTime?>(lastPreparedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MyRecipeRow copyWith({
    String? id,
    String? snapshot,
    bool? isFavorite,
    int? preparedCount,
    Value<DateTime?> lastPreparedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => MyRecipeRow(
    id: id ?? this.id,
    snapshot: snapshot ?? this.snapshot,
    isFavorite: isFavorite ?? this.isFavorite,
    preparedCount: preparedCount ?? this.preparedCount,
    lastPreparedAt: lastPreparedAt.present
        ? lastPreparedAt.value
        : this.lastPreparedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MyRecipeRow copyWithCompanion(MyRecipeRowsCompanion data) {
    return MyRecipeRow(
      id: data.id.present ? data.id.value : this.id,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      preparedCount: data.preparedCount.present
          ? data.preparedCount.value
          : this.preparedCount,
      lastPreparedAt: data.lastPreparedAt.present
          ? data.lastPreparedAt.value
          : this.lastPreparedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MyRecipeRow(')
          ..write('id: $id, ')
          ..write('snapshot: $snapshot, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('preparedCount: $preparedCount, ')
          ..write('lastPreparedAt: $lastPreparedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    snapshot,
    isFavorite,
    preparedCount,
    lastPreparedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MyRecipeRow &&
          other.id == this.id &&
          other.snapshot == this.snapshot &&
          other.isFavorite == this.isFavorite &&
          other.preparedCount == this.preparedCount &&
          other.lastPreparedAt == this.lastPreparedAt &&
          other.updatedAt == this.updatedAt);
}

class MyRecipeRowsCompanion extends UpdateCompanion<MyRecipeRow> {
  final Value<String> id;
  final Value<String> snapshot;
  final Value<bool> isFavorite;
  final Value<int> preparedCount;
  final Value<DateTime?> lastPreparedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MyRecipeRowsCompanion({
    this.id = const Value.absent(),
    this.snapshot = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.preparedCount = const Value.absent(),
    this.lastPreparedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MyRecipeRowsCompanion.insert({
    required String id,
    required String snapshot,
    this.isFavorite = const Value.absent(),
    this.preparedCount = const Value.absent(),
    this.lastPreparedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       snapshot = Value(snapshot);
  static Insertable<MyRecipeRow> custom({
    Expression<String>? id,
    Expression<String>? snapshot,
    Expression<bool>? isFavorite,
    Expression<int>? preparedCount,
    Expression<DateTime>? lastPreparedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (snapshot != null) 'snapshot': snapshot,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (preparedCount != null) 'prepared_count': preparedCount,
      if (lastPreparedAt != null) 'last_prepared_at': lastPreparedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MyRecipeRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? snapshot,
    Value<bool>? isFavorite,
    Value<int>? preparedCount,
    Value<DateTime?>? lastPreparedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MyRecipeRowsCompanion(
      id: id ?? this.id,
      snapshot: snapshot ?? this.snapshot,
      isFavorite: isFavorite ?? this.isFavorite,
      preparedCount: preparedCount ?? this.preparedCount,
      lastPreparedAt: lastPreparedAt ?? this.lastPreparedAt,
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
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (preparedCount.present) {
      map['prepared_count'] = Variable<int>(preparedCount.value);
    }
    if (lastPreparedAt.present) {
      map['last_prepared_at'] = Variable<DateTime>(lastPreparedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MyRecipeRowsCompanion(')
          ..write('id: $id, ')
          ..write('snapshot: $snapshot, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('preparedCount: $preparedCount, ')
          ..write('lastPreparedAt: $lastPreparedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BarcodeCacheRowsTable extends BarcodeCacheRows
    with TableInfo<$BarcodeCacheRowsTable, BarcodeCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BarcodeCacheRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [barcode, productName, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'barcode_cache_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BarcodeCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {barcode};
  @override
  BarcodeCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BarcodeCacheRow(
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BarcodeCacheRowsTable createAlias(String alias) {
    return $BarcodeCacheRowsTable(attachedDatabase, alias);
  }
}

class BarcodeCacheRow extends DataClass implements Insertable<BarcodeCacheRow> {
  final String barcode;
  final String productName;
  final DateTime updatedAt;
  const BarcodeCacheRow({
    required this.barcode,
    required this.productName,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['barcode'] = Variable<String>(barcode);
    map['product_name'] = Variable<String>(productName);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BarcodeCacheRowsCompanion toCompanion(bool nullToAbsent) {
    return BarcodeCacheRowsCompanion(
      barcode: Value(barcode),
      productName: Value(productName),
      updatedAt: Value(updatedAt),
    );
  }

  factory BarcodeCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BarcodeCacheRow(
      barcode: serializer.fromJson<String>(json['barcode']),
      productName: serializer.fromJson<String>(json['productName']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'barcode': serializer.toJson<String>(barcode),
      'productName': serializer.toJson<String>(productName),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BarcodeCacheRow copyWith({
    String? barcode,
    String? productName,
    DateTime? updatedAt,
  }) => BarcodeCacheRow(
    barcode: barcode ?? this.barcode,
    productName: productName ?? this.productName,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BarcodeCacheRow copyWithCompanion(BarcodeCacheRowsCompanion data) {
    return BarcodeCacheRow(
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BarcodeCacheRow(')
          ..write('barcode: $barcode, ')
          ..write('productName: $productName, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(barcode, productName, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BarcodeCacheRow &&
          other.barcode == this.barcode &&
          other.productName == this.productName &&
          other.updatedAt == this.updatedAt);
}

class BarcodeCacheRowsCompanion extends UpdateCompanion<BarcodeCacheRow> {
  final Value<String> barcode;
  final Value<String> productName;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BarcodeCacheRowsCompanion({
    this.barcode = const Value.absent(),
    this.productName = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BarcodeCacheRowsCompanion.insert({
    required String barcode,
    required String productName,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : barcode = Value(barcode),
       productName = Value(productName);
  static Insertable<BarcodeCacheRow> custom({
    Expression<String>? barcode,
    Expression<String>? productName,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (barcode != null) 'barcode': barcode,
      if (productName != null) 'product_name': productName,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BarcodeCacheRowsCompanion copyWith({
    Value<String>? barcode,
    Value<String>? productName,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BarcodeCacheRowsCompanion(
      barcode: barcode ?? this.barcode,
      productName: productName ?? this.productName,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BarcodeCacheRowsCompanion(')
          ..write('barcode: $barcode, ')
          ..write('productName: $productName, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FavoriteRowsTable favoriteRows = $FavoriteRowsTable(this);
  late final $ShoppingItemRowsTable shoppingItemRows = $ShoppingItemRowsTable(
    this,
  );
  late final $MyRecipeRowsTable myRecipeRows = $MyRecipeRowsTable(this);
  late final $BarcodeCacheRowsTable barcodeCacheRows = $BarcodeCacheRowsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    favoriteRows,
    shoppingItemRows,
    myRecipeRows,
    barcodeCacheRows,
  ];
}

typedef $$FavoriteRowsTableCreateCompanionBuilder =
    FavoriteRowsCompanion Function({
      required String itemId,
      required String name,
      required String zone,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });
typedef $$FavoriteRowsTableUpdateCompanionBuilder =
    FavoriteRowsCompanion Function({
      Value<String> itemId,
      Value<String> name,
      Value<String> zone,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$FavoriteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteRowsTable> {
  $$FavoriteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteRowsTable> {
  $$FavoriteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteRowsTable> {
  $$FavoriteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$FavoriteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteRowsTable,
          FavoriteRow,
          $$FavoriteRowsTableFilterComposer,
          $$FavoriteRowsTableOrderingComposer,
          $$FavoriteRowsTableAnnotationComposer,
          $$FavoriteRowsTableCreateCompanionBuilder,
          $$FavoriteRowsTableUpdateCompanionBuilder,
          (
            FavoriteRow,
            BaseReferences<_$AppDatabase, $FavoriteRowsTable, FavoriteRow>,
          ),
          FavoriteRow,
          PrefetchHooks Function()
        > {
  $$FavoriteRowsTableTableManager(_$AppDatabase db, $FavoriteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteRowsCompanion(
                itemId: itemId,
                name: name,
                zone: zone,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String name,
                required String zone,
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteRowsCompanion.insert(
                itemId: itemId,
                name: name,
                zone: zone,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteRowsTable, FavoriteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteRowsTable,
                    FavoriteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteRowsTable,
      FavoriteRow,
      $$FavoriteRowsTableFilterComposer,
      $$FavoriteRowsTableOrderingComposer,
      $$FavoriteRowsTableAnnotationComposer,
      $$FavoriteRowsTableCreateCompanionBuilder,
      $$FavoriteRowsTableUpdateCompanionBuilder,
      (
        FavoriteRow,
        BaseReferences<_$AppDatabase, $FavoriteRowsTable, FavoriteRow>,
      ),
      FavoriteRow,
      PrefetchHooks Function()
    >;
typedef $$ShoppingItemRowsTableCreateCompanionBuilder =
    ShoppingItemRowsCompanion Function({
      required String id,
      required String name,
      Value<String> quantity,
      Value<bool> fromRecipe,
      Value<bool> checked,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ShoppingItemRowsTableUpdateCompanionBuilder =
    ShoppingItemRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> quantity,
      Value<bool> fromRecipe,
      Value<bool> checked,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ShoppingItemRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingItemRowsTable> {
  $$ShoppingItemRowsTableFilterComposer({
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

  ColumnFilters<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromRecipe => $composableBuilder(
    column: $table.fromRecipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShoppingItemRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingItemRowsTable> {
  $$ShoppingItemRowsTableOrderingComposer({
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

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromRecipe => $composableBuilder(
    column: $table.fromRecipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShoppingItemRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingItemRowsTable> {
  $$ShoppingItemRowsTableAnnotationComposer({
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

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<bool> get fromRecipe => $composableBuilder(
    column: $table.fromRecipe,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ShoppingItemRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingItemRowsTable,
          ShoppingItemRow,
          $$ShoppingItemRowsTableFilterComposer,
          $$ShoppingItemRowsTableOrderingComposer,
          $$ShoppingItemRowsTableAnnotationComposer,
          $$ShoppingItemRowsTableCreateCompanionBuilder,
          $$ShoppingItemRowsTableUpdateCompanionBuilder,
          (
            ShoppingItemRow,
            BaseReferences<
              _$AppDatabase,
              $ShoppingItemRowsTable,
              ShoppingItemRow
            >,
          ),
          ShoppingItemRow,
          PrefetchHooks Function()
        > {
  $$ShoppingItemRowsTableTableManager(
    _$AppDatabase db,
    $ShoppingItemRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingItemRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingItemRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingItemRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> quantity = const Value.absent(),
                Value<bool> fromRecipe = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingItemRowsCompanion(
                id: id,
                name: name,
                quantity: quantity,
                fromRecipe: fromRecipe,
                checked: checked,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> quantity = const Value.absent(),
                Value<bool> fromRecipe = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingItemRowsCompanion.insert(
                id: id,
                name: name,
                quantity: quantity,
                fromRecipe: fromRecipe,
                checked: checked,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingItemRowsTable, ShoppingItemRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ShoppingItemRowsTable,
                    ShoppingItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShoppingItemRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingItemRowsTable,
      ShoppingItemRow,
      $$ShoppingItemRowsTableFilterComposer,
      $$ShoppingItemRowsTableOrderingComposer,
      $$ShoppingItemRowsTableAnnotationComposer,
      $$ShoppingItemRowsTableCreateCompanionBuilder,
      $$ShoppingItemRowsTableUpdateCompanionBuilder,
      (
        ShoppingItemRow,
        BaseReferences<_$AppDatabase, $ShoppingItemRowsTable, ShoppingItemRow>,
      ),
      ShoppingItemRow,
      PrefetchHooks Function()
    >;
typedef $$MyRecipeRowsTableCreateCompanionBuilder =
    MyRecipeRowsCompanion Function({
      required String id,
      required String snapshot,
      Value<bool> isFavorite,
      Value<int> preparedCount,
      Value<DateTime?> lastPreparedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$MyRecipeRowsTableUpdateCompanionBuilder =
    MyRecipeRowsCompanion Function({
      Value<String> id,
      Value<String> snapshot,
      Value<bool> isFavorite,
      Value<int> preparedCount,
      Value<DateTime?> lastPreparedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MyRecipeRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MyRecipeRowsTable> {
  $$MyRecipeRowsTableFilterComposer({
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

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preparedCount => $composableBuilder(
    column: $table.preparedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPreparedAt => $composableBuilder(
    column: $table.lastPreparedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MyRecipeRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MyRecipeRowsTable> {
  $$MyRecipeRowsTableOrderingComposer({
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

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preparedCount => $composableBuilder(
    column: $table.preparedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPreparedAt => $composableBuilder(
    column: $table.lastPreparedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MyRecipeRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MyRecipeRowsTable> {
  $$MyRecipeRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preparedCount => $composableBuilder(
    column: $table.preparedCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPreparedAt => $composableBuilder(
    column: $table.lastPreparedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MyRecipeRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MyRecipeRowsTable,
          MyRecipeRow,
          $$MyRecipeRowsTableFilterComposer,
          $$MyRecipeRowsTableOrderingComposer,
          $$MyRecipeRowsTableAnnotationComposer,
          $$MyRecipeRowsTableCreateCompanionBuilder,
          $$MyRecipeRowsTableUpdateCompanionBuilder,
          (
            MyRecipeRow,
            BaseReferences<_$AppDatabase, $MyRecipeRowsTable, MyRecipeRow>,
          ),
          MyRecipeRow,
          PrefetchHooks Function()
        > {
  $$MyRecipeRowsTableTableManager(_$AppDatabase db, $MyRecipeRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MyRecipeRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MyRecipeRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MyRecipeRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> snapshot = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> preparedCount = const Value.absent(),
                Value<DateTime?> lastPreparedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MyRecipeRowsCompanion(
                id: id,
                snapshot: snapshot,
                isFavorite: isFavorite,
                preparedCount: preparedCount,
                lastPreparedAt: lastPreparedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String snapshot,
                Value<bool> isFavorite = const Value.absent(),
                Value<int> preparedCount = const Value.absent(),
                Value<DateTime?> lastPreparedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MyRecipeRowsCompanion.insert(
                id: id,
                snapshot: snapshot,
                isFavorite: isFavorite,
                preparedCount: preparedCount,
                lastPreparedAt: lastPreparedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MyRecipeRowsTable, MyRecipeRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MyRecipeRowsTable,
                    MyRecipeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MyRecipeRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MyRecipeRowsTable,
      MyRecipeRow,
      $$MyRecipeRowsTableFilterComposer,
      $$MyRecipeRowsTableOrderingComposer,
      $$MyRecipeRowsTableAnnotationComposer,
      $$MyRecipeRowsTableCreateCompanionBuilder,
      $$MyRecipeRowsTableUpdateCompanionBuilder,
      (
        MyRecipeRow,
        BaseReferences<_$AppDatabase, $MyRecipeRowsTable, MyRecipeRow>,
      ),
      MyRecipeRow,
      PrefetchHooks Function()
    >;
typedef $$BarcodeCacheRowsTableCreateCompanionBuilder =
    BarcodeCacheRowsCompanion Function({
      required String barcode,
      required String productName,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$BarcodeCacheRowsTableUpdateCompanionBuilder =
    BarcodeCacheRowsCompanion Function({
      Value<String> barcode,
      Value<String> productName,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$BarcodeCacheRowsTableFilterComposer
    extends Composer<_$AppDatabase, $BarcodeCacheRowsTable> {
  $$BarcodeCacheRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BarcodeCacheRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BarcodeCacheRowsTable> {
  $$BarcodeCacheRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BarcodeCacheRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BarcodeCacheRowsTable> {
  $$BarcodeCacheRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BarcodeCacheRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BarcodeCacheRowsTable,
          BarcodeCacheRow,
          $$BarcodeCacheRowsTableFilterComposer,
          $$BarcodeCacheRowsTableOrderingComposer,
          $$BarcodeCacheRowsTableAnnotationComposer,
          $$BarcodeCacheRowsTableCreateCompanionBuilder,
          $$BarcodeCacheRowsTableUpdateCompanionBuilder,
          (
            BarcodeCacheRow,
            BaseReferences<
              _$AppDatabase,
              $BarcodeCacheRowsTable,
              BarcodeCacheRow
            >,
          ),
          BarcodeCacheRow,
          PrefetchHooks Function()
        > {
  $$BarcodeCacheRowsTableTableManager(
    _$AppDatabase db,
    $BarcodeCacheRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BarcodeCacheRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BarcodeCacheRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BarcodeCacheRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> barcode = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BarcodeCacheRowsCompanion(
                barcode: barcode,
                productName: productName,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String barcode,
                required String productName,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BarcodeCacheRowsCompanion.insert(
                barcode: barcode,
                productName: productName,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BarcodeCacheRowsTable, BarcodeCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BarcodeCacheRowsTable,
                    BarcodeCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BarcodeCacheRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BarcodeCacheRowsTable,
      BarcodeCacheRow,
      $$BarcodeCacheRowsTableFilterComposer,
      $$BarcodeCacheRowsTableOrderingComposer,
      $$BarcodeCacheRowsTableAnnotationComposer,
      $$BarcodeCacheRowsTableCreateCompanionBuilder,
      $$BarcodeCacheRowsTableUpdateCompanionBuilder,
      (
        BarcodeCacheRow,
        BaseReferences<_$AppDatabase, $BarcodeCacheRowsTable, BarcodeCacheRow>,
      ),
      BarcodeCacheRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FavoriteRowsTableTableManager get favoriteRows =>
      $$FavoriteRowsTableTableManager(_db, _db.favoriteRows);
  $$ShoppingItemRowsTableTableManager get shoppingItemRows =>
      $$ShoppingItemRowsTableTableManager(_db, _db.shoppingItemRows);
  $$MyRecipeRowsTableTableManager get myRecipeRows =>
      $$MyRecipeRowsTableTableManager(_db, _db.myRecipeRows);
  $$BarcodeCacheRowsTableTableManager get barcodeCacheRows =>
      $$BarcodeCacheRowsTableTableManager(_db, _db.barcodeCacheRows);
}
