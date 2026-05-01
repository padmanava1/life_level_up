// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_entry.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetHabitEntryCollection on Isar {
  IsarCollection<HabitEntry> get habitEntrys => this.collection();
}

const HabitEntrySchema = CollectionSchema(
  name: r'HabitEntry',
  id: -4242304331580288944,
  properties: {
    r'completedAtMs': PropertySchema(
      id: 0,
      name: r'completedAtMs',
      type: IsarType.long,
    ),
    r'dateKey': PropertySchema(
      id: 1,
      name: r'dateKey',
      type: IsarType.string,
    ),
    r'habitType': PropertySchema(
      id: 2,
      name: r'habitType',
      type: IsarType.string,
    ),
    r'isDone': PropertySchema(
      id: 3,
      name: r'isDone',
      type: IsarType.bool,
    ),
    r'xpEarned': PropertySchema(
      id: 4,
      name: r'xpEarned',
      type: IsarType.long,
    )
  },
  estimateSize: _habitEntryEstimateSize,
  serialize: _habitEntrySerialize,
  deserialize: _habitEntryDeserialize,
  deserializeProp: _habitEntryDeserializeProp,
  idName: r'id',
  indexes: {
    r'dateKey_habitType': IndexSchema(
      id: -2038639436369237325,
      name: r'dateKey_habitType',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'dateKey',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'habitType',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'habitType': IndexSchema(
      id: 2087625929216974771,
      name: r'habitType',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'habitType',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _habitEntryGetId,
  getLinks: _habitEntryGetLinks,
  attach: _habitEntryAttach,
  version: '3.1.0+1',
);

int _habitEntryEstimateSize(
  HabitEntry object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.dateKey.length * 3;
  bytesCount += 3 + object.habitType.length * 3;
  return bytesCount;
}

void _habitEntrySerialize(
  HabitEntry object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.completedAtMs);
  writer.writeString(offsets[1], object.dateKey);
  writer.writeString(offsets[2], object.habitType);
  writer.writeBool(offsets[3], object.isDone);
  writer.writeLong(offsets[4], object.xpEarned);
}

HabitEntry _habitEntryDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = HabitEntry();
  object.completedAtMs = reader.readLongOrNull(offsets[0]);
  object.dateKey = reader.readString(offsets[1]);
  object.habitType = reader.readString(offsets[2]);
  object.id = id;
  object.isDone = reader.readBool(offsets[3]);
  object.xpEarned = reader.readLong(offsets[4]);
  return object;
}

P _habitEntryDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _habitEntryGetId(HabitEntry object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _habitEntryGetLinks(HabitEntry object) {
  return [];
}

void _habitEntryAttach(IsarCollection<dynamic> col, Id id, HabitEntry object) {
  object.id = id;
}

extension HabitEntryByIndex on IsarCollection<HabitEntry> {
  Future<HabitEntry?> getByDateKeyHabitType(String dateKey, String habitType) {
    return getByIndex(r'dateKey_habitType', [dateKey, habitType]);
  }

  HabitEntry? getByDateKeyHabitTypeSync(String dateKey, String habitType) {
    return getByIndexSync(r'dateKey_habitType', [dateKey, habitType]);
  }

  Future<bool> deleteByDateKeyHabitType(String dateKey, String habitType) {
    return deleteByIndex(r'dateKey_habitType', [dateKey, habitType]);
  }

  bool deleteByDateKeyHabitTypeSync(String dateKey, String habitType) {
    return deleteByIndexSync(r'dateKey_habitType', [dateKey, habitType]);
  }

  Future<List<HabitEntry?>> getAllByDateKeyHabitType(
      List<String> dateKeyValues, List<String> habitTypeValues) {
    final len = dateKeyValues.length;
    assert(habitTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([dateKeyValues[i], habitTypeValues[i]]);
    }

    return getAllByIndex(r'dateKey_habitType', values);
  }

  List<HabitEntry?> getAllByDateKeyHabitTypeSync(
      List<String> dateKeyValues, List<String> habitTypeValues) {
    final len = dateKeyValues.length;
    assert(habitTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([dateKeyValues[i], habitTypeValues[i]]);
    }

    return getAllByIndexSync(r'dateKey_habitType', values);
  }

  Future<int> deleteAllByDateKeyHabitType(
      List<String> dateKeyValues, List<String> habitTypeValues) {
    final len = dateKeyValues.length;
    assert(habitTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([dateKeyValues[i], habitTypeValues[i]]);
    }

    return deleteAllByIndex(r'dateKey_habitType', values);
  }

  int deleteAllByDateKeyHabitTypeSync(
      List<String> dateKeyValues, List<String> habitTypeValues) {
    final len = dateKeyValues.length;
    assert(habitTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([dateKeyValues[i], habitTypeValues[i]]);
    }

    return deleteAllByIndexSync(r'dateKey_habitType', values);
  }

  Future<Id> putByDateKeyHabitType(HabitEntry object) {
    return putByIndex(r'dateKey_habitType', object);
  }

  Id putByDateKeyHabitTypeSync(HabitEntry object, {bool saveLinks = true}) {
    return putByIndexSync(r'dateKey_habitType', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDateKeyHabitType(List<HabitEntry> objects) {
    return putAllByIndex(r'dateKey_habitType', objects);
  }

  List<Id> putAllByDateKeyHabitTypeSync(List<HabitEntry> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'dateKey_habitType', objects,
        saveLinks: saveLinks);
  }
}

extension HabitEntryQueryWhereSort
    on QueryBuilder<HabitEntry, HabitEntry, QWhere> {
  QueryBuilder<HabitEntry, HabitEntry, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension HabitEntryQueryWhere
    on QueryBuilder<HabitEntry, HabitEntry, QWhereClause> {
  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause>
      dateKeyEqualToAnyHabitType(String dateKey) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'dateKey_habitType',
        value: [dateKey],
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause>
      dateKeyNotEqualToAnyHabitType(String dateKey) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [],
              upper: [dateKey],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [dateKey],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [dateKey],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [],
              upper: [dateKey],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause>
      dateKeyHabitTypeEqualTo(String dateKey, String habitType) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'dateKey_habitType',
        value: [dateKey, habitType],
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause>
      dateKeyEqualToHabitTypeNotEqualTo(String dateKey, String habitType) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [dateKey],
              upper: [dateKey, habitType],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [dateKey, habitType],
              includeLower: false,
              upper: [dateKey],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [dateKey, habitType],
              includeLower: false,
              upper: [dateKey],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateKey_habitType',
              lower: [dateKey],
              upper: [dateKey, habitType],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> habitTypeEqualTo(
      String habitType) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'habitType',
        value: [habitType],
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterWhereClause> habitTypeNotEqualTo(
      String habitType) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'habitType',
              lower: [],
              upper: [habitType],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'habitType',
              lower: [habitType],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'habitType',
              lower: [habitType],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'habitType',
              lower: [],
              upper: [habitType],
              includeUpper: false,
            ));
      }
    });
  }
}

extension HabitEntryQueryFilter
    on QueryBuilder<HabitEntry, HabitEntry, QFilterCondition> {
  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      completedAtMsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'completedAtMs',
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      completedAtMsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'completedAtMs',
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      completedAtMsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'completedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      completedAtMsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'completedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      completedAtMsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'completedAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      completedAtMsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'completedAtMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      dateKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dateKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dateKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dateKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'dateKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'dateKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'dateKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'dateKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> dateKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateKey',
        value: '',
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      dateKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'dateKey',
        value: '',
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> habitTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'habitType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      habitTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'habitType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> habitTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'habitType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> habitTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'habitType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      habitTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'habitType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> habitTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'habitType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> habitTypeContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'habitType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> habitTypeMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'habitType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      habitTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'habitType',
        value: '',
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      habitTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'habitType',
        value: '',
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> isDoneEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isDone',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> xpEarnedEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'xpEarned',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition>
      xpEarnedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'xpEarned',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> xpEarnedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'xpEarned',
        value: value,
      ));
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterFilterCondition> xpEarnedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'xpEarned',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension HabitEntryQueryObject
    on QueryBuilder<HabitEntry, HabitEntry, QFilterCondition> {}

extension HabitEntryQueryLinks
    on QueryBuilder<HabitEntry, HabitEntry, QFilterCondition> {}

extension HabitEntryQuerySortBy
    on QueryBuilder<HabitEntry, HabitEntry, QSortBy> {
  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByCompletedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAtMs', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByCompletedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAtMs', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByDateKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateKey', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByDateKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateKey', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByHabitType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitType', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByHabitTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitType', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByIsDone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDone', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByIsDoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDone', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByXpEarned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xpEarned', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> sortByXpEarnedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xpEarned', Sort.desc);
    });
  }
}

extension HabitEntryQuerySortThenBy
    on QueryBuilder<HabitEntry, HabitEntry, QSortThenBy> {
  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByCompletedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAtMs', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByCompletedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'completedAtMs', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByDateKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateKey', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByDateKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateKey', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByHabitType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitType', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByHabitTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitType', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByIsDone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDone', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByIsDoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDone', Sort.desc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByXpEarned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xpEarned', Sort.asc);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QAfterSortBy> thenByXpEarnedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xpEarned', Sort.desc);
    });
  }
}

extension HabitEntryQueryWhereDistinct
    on QueryBuilder<HabitEntry, HabitEntry, QDistinct> {
  QueryBuilder<HabitEntry, HabitEntry, QDistinct> distinctByCompletedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'completedAtMs');
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QDistinct> distinctByDateKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QDistinct> distinctByHabitType(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'habitType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QDistinct> distinctByIsDone() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDone');
    });
  }

  QueryBuilder<HabitEntry, HabitEntry, QDistinct> distinctByXpEarned() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'xpEarned');
    });
  }
}

extension HabitEntryQueryProperty
    on QueryBuilder<HabitEntry, HabitEntry, QQueryProperty> {
  QueryBuilder<HabitEntry, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<HabitEntry, int?, QQueryOperations> completedAtMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'completedAtMs');
    });
  }

  QueryBuilder<HabitEntry, String, QQueryOperations> dateKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateKey');
    });
  }

  QueryBuilder<HabitEntry, String, QQueryOperations> habitTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'habitType');
    });
  }

  QueryBuilder<HabitEntry, bool, QQueryOperations> isDoneProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDone');
    });
  }

  QueryBuilder<HabitEntry, int, QQueryOperations> xpEarnedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'xpEarned');
    });
  }
}
