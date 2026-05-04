// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reward_item.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetRewardItemCollection on Isar {
  IsarCollection<RewardItem> get rewardItems => this.collection();
}

const RewardItemSchema = CollectionSchema(
  name: r'RewardItem',
  id: -9024942011895637038,
  properties: {
    r'costXp': PropertySchema(
      id: 0,
      name: r'costXp',
      type: IsarType.long,
    ),
    r'createdAtMs': PropertySchema(
      id: 1,
      name: r'createdAtMs',
      type: IsarType.long,
    ),
    r'isRedeemed': PropertySchema(
      id: 2,
      name: r'isRedeemed',
      type: IsarType.bool,
    ),
    r'name': PropertySchema(
      id: 3,
      name: r'name',
      type: IsarType.string,
    )
  },
  estimateSize: _rewardItemEstimateSize,
  serialize: _rewardItemSerialize,
  deserialize: _rewardItemDeserialize,
  deserializeProp: _rewardItemDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _rewardItemGetId,
  getLinks: _rewardItemGetLinks,
  attach: _rewardItemAttach,
  version: '3.1.0+1',
);

int _rewardItemEstimateSize(
  RewardItem object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _rewardItemSerialize(
  RewardItem object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.costXp);
  writer.writeLong(offsets[1], object.createdAtMs);
  writer.writeBool(offsets[2], object.isRedeemed);
  writer.writeString(offsets[3], object.name);
}

RewardItem _rewardItemDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RewardItem();
  object.costXp = reader.readLong(offsets[0]);
  object.createdAtMs = reader.readLong(offsets[1]);
  object.id = id;
  object.isRedeemed = reader.readBool(offsets[2]);
  object.name = reader.readString(offsets[3]);
  return object;
}

P _rewardItemDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _rewardItemGetId(RewardItem object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _rewardItemGetLinks(RewardItem object) {
  return [];
}

void _rewardItemAttach(IsarCollection<dynamic> col, Id id, RewardItem object) {
  object.id = id;
}

extension RewardItemQueryWhereSort
    on QueryBuilder<RewardItem, RewardItem, QWhere> {
  QueryBuilder<RewardItem, RewardItem, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension RewardItemQueryWhere
    on QueryBuilder<RewardItem, RewardItem, QWhereClause> {
  QueryBuilder<RewardItem, RewardItem, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<RewardItem, RewardItem, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterWhereClause> idBetween(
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
}

extension RewardItemQueryFilter
    on QueryBuilder<RewardItem, RewardItem, QFilterCondition> {
  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> costXpEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'costXp',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> costXpGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'costXp',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> costXpLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'costXp',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> costXpBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'costXp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition>
      createdAtMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition>
      createdAtMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition>
      createdAtMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAtMs',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition>
      createdAtMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAtMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> idBetween(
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

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> isRedeemedEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isRedeemed',
        value: value,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }
}

extension RewardItemQueryObject
    on QueryBuilder<RewardItem, RewardItem, QFilterCondition> {}

extension RewardItemQueryLinks
    on QueryBuilder<RewardItem, RewardItem, QFilterCondition> {}

extension RewardItemQuerySortBy
    on QueryBuilder<RewardItem, RewardItem, QSortBy> {
  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByCostXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costXp', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByCostXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costXp', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByCreatedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtMs', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByCreatedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtMs', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByIsRedeemed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRedeemed', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByIsRedeemedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRedeemed', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }
}

extension RewardItemQuerySortThenBy
    on QueryBuilder<RewardItem, RewardItem, QSortThenBy> {
  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByCostXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costXp', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByCostXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'costXp', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByCreatedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtMs', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByCreatedAtMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtMs', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByIsRedeemed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRedeemed', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByIsRedeemedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRedeemed', Sort.desc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<RewardItem, RewardItem, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }
}

extension RewardItemQueryWhereDistinct
    on QueryBuilder<RewardItem, RewardItem, QDistinct> {
  QueryBuilder<RewardItem, RewardItem, QDistinct> distinctByCostXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'costXp');
    });
  }

  QueryBuilder<RewardItem, RewardItem, QDistinct> distinctByCreatedAtMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAtMs');
    });
  }

  QueryBuilder<RewardItem, RewardItem, QDistinct> distinctByIsRedeemed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isRedeemed');
    });
  }

  QueryBuilder<RewardItem, RewardItem, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }
}

extension RewardItemQueryProperty
    on QueryBuilder<RewardItem, RewardItem, QQueryProperty> {
  QueryBuilder<RewardItem, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RewardItem, int, QQueryOperations> costXpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'costXp');
    });
  }

  QueryBuilder<RewardItem, int, QQueryOperations> createdAtMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAtMs');
    });
  }

  QueryBuilder<RewardItem, bool, QQueryOperations> isRedeemedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isRedeemed');
    });
  }

  QueryBuilder<RewardItem, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }
}
