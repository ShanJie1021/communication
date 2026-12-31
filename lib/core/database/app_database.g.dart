// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ScenariosTable extends Scenarios
    with TableInfo<$ScenariosTable, ScenarioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScenariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: const Constant('message-circle'),
  );
  static const VerificationMeta _accentColorMeta = const VerificationMeta(
    'accentColor',
  );
  @override
  late final GeneratedColumn<String> accentColor = GeneratedColumn<String>(
    'accent_color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#4F7CFF'),
  );
  static const VerificationMeta _rubricJsonMeta = const VerificationMeta(
    'rubricJson',
  );
  @override
  late final GeneratedColumn<String> rubricJson = GeneratedColumn<String>(
    'rubric_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _promptTemplateMeta = const VerificationMeta(
    'promptTemplate',
  );
  @override
  late final GeneratedColumn<String> promptTemplate = GeneratedColumn<String>(
    'prompt_template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultPromptTemplateMeta =
      const VerificationMeta('defaultPromptTemplate');
  @override
  late final GeneratedColumn<String> defaultPromptTemplate =
      GeneratedColumn<String>(
        'default_prompt_template',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _realtimeSystemPromptMeta =
      const VerificationMeta('realtimeSystemPrompt');
  @override
  late final GeneratedColumn<String> realtimeSystemPrompt =
      GeneratedColumn<String>(
        'realtime_system_prompt',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _promptVersionMeta = const VerificationMeta(
    'promptVersion',
  );
  @override
  late final GeneratedColumn<int> promptVersion = GeneratedColumn<int>(
    'prompt_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _samplePromptsJsonMeta = const VerificationMeta(
    'samplePromptsJson',
  );
  @override
  late final GeneratedColumn<String> samplePromptsJson =
      GeneratedColumn<String>(
        'sample_prompts_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _isPresetMeta = const VerificationMeta(
    'isPreset',
  );
  @override
  late final GeneratedColumn<int> isPreset = GeneratedColumn<int>(
    'is_preset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<int> isArchived = GeneratedColumn<int>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    description,
    iconKey,
    accentColor,
    rubricJson,
    promptTemplate,
    defaultPromptTemplate,
    realtimeSystemPrompt,
    promptVersion,
    samplePromptsJson,
    isPreset,
    isArchived,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scenarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScenarioRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('accent_color')) {
      context.handle(
        _accentColorMeta,
        accentColor.isAcceptableOrUnknown(
          data['accent_color']!,
          _accentColorMeta,
        ),
      );
    }
    if (data.containsKey('rubric_json')) {
      context.handle(
        _rubricJsonMeta,
        rubricJson.isAcceptableOrUnknown(data['rubric_json']!, _rubricJsonMeta),
      );
    }
    if (data.containsKey('prompt_template')) {
      context.handle(
        _promptTemplateMeta,
        promptTemplate.isAcceptableOrUnknown(
          data['prompt_template']!,
          _promptTemplateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_promptTemplateMeta);
    }
    if (data.containsKey('default_prompt_template')) {
      context.handle(
        _defaultPromptTemplateMeta,
        defaultPromptTemplate.isAcceptableOrUnknown(
          data['default_prompt_template']!,
          _defaultPromptTemplateMeta,
        ),
      );
    }
    if (data.containsKey('realtime_system_prompt')) {
      context.handle(
        _realtimeSystemPromptMeta,
        realtimeSystemPrompt.isAcceptableOrUnknown(
          data['realtime_system_prompt']!,
          _realtimeSystemPromptMeta,
        ),
      );
    }
    if (data.containsKey('prompt_version')) {
      context.handle(
        _promptVersionMeta,
        promptVersion.isAcceptableOrUnknown(
          data['prompt_version']!,
          _promptVersionMeta,
        ),
      );
    }
    if (data.containsKey('sample_prompts_json')) {
      context.handle(
        _samplePromptsJsonMeta,
        samplePromptsJson.isAcceptableOrUnknown(
          data['sample_prompts_json']!,
          _samplePromptsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_preset')) {
      context.handle(
        _isPresetMeta,
        isPreset.isAcceptableOrUnknown(data['is_preset']!, _isPresetMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScenarioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScenarioRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      accentColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_color'],
      )!,
      rubricJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rubric_json'],
      )!,
      promptTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_template'],
      )!,
      defaultPromptTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_prompt_template'],
      )!,
      realtimeSystemPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}realtime_system_prompt'],
      )!,
      promptVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prompt_version'],
      )!,
      samplePromptsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_prompts_json'],
      )!,
      isPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_preset'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_archived'],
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
    );
  }

  @override
  $ScenariosTable createAlias(String alias) {
    return $ScenariosTable(attachedDatabase, alias);
  }
}

class ScenarioRow extends DataClass implements Insertable<ScenarioRow> {
  final String id;
  final String code;
  final String name;
  final String description;
  final String iconKey;
  final String accentColor;
  final String rubricJson;
  final String promptTemplate;
  final String defaultPromptTemplate;
  final String realtimeSystemPrompt;
  final int promptVersion;
  final String samplePromptsJson;
  final int isPreset;
  final int isArchived;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  const ScenarioRow({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.accentColor,
    required this.rubricJson,
    required this.promptTemplate,
    required this.defaultPromptTemplate,
    required this.realtimeSystemPrompt,
    required this.promptVersion,
    required this.samplePromptsJson,
    required this.isPreset,
    required this.isArchived,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['icon_key'] = Variable<String>(iconKey);
    map['accent_color'] = Variable<String>(accentColor);
    map['rubric_json'] = Variable<String>(rubricJson);
    map['prompt_template'] = Variable<String>(promptTemplate);
    map['default_prompt_template'] = Variable<String>(defaultPromptTemplate);
    map['realtime_system_prompt'] = Variable<String>(realtimeSystemPrompt);
    map['prompt_version'] = Variable<int>(promptVersion);
    map['sample_prompts_json'] = Variable<String>(samplePromptsJson);
    map['is_preset'] = Variable<int>(isPreset);
    map['is_archived'] = Variable<int>(isArchived);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ScenariosCompanion toCompanion(bool nullToAbsent) {
    return ScenariosCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      description: Value(description),
      iconKey: Value(iconKey),
      accentColor: Value(accentColor),
      rubricJson: Value(rubricJson),
      promptTemplate: Value(promptTemplate),
      defaultPromptTemplate: Value(defaultPromptTemplate),
      realtimeSystemPrompt: Value(realtimeSystemPrompt),
      promptVersion: Value(promptVersion),
      samplePromptsJson: Value(samplePromptsJson),
      isPreset: Value(isPreset),
      isArchived: Value(isArchived),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScenarioRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScenarioRow(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      accentColor: serializer.fromJson<String>(json['accentColor']),
      rubricJson: serializer.fromJson<String>(json['rubricJson']),
      promptTemplate: serializer.fromJson<String>(json['promptTemplate']),
      defaultPromptTemplate: serializer.fromJson<String>(
        json['defaultPromptTemplate'],
      ),
      realtimeSystemPrompt: serializer.fromJson<String>(
        json['realtimeSystemPrompt'],
      ),
      promptVersion: serializer.fromJson<int>(json['promptVersion']),
      samplePromptsJson: serializer.fromJson<String>(json['samplePromptsJson']),
      isPreset: serializer.fromJson<int>(json['isPreset']),
      isArchived: serializer.fromJson<int>(json['isArchived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'iconKey': serializer.toJson<String>(iconKey),
      'accentColor': serializer.toJson<String>(accentColor),
      'rubricJson': serializer.toJson<String>(rubricJson),
      'promptTemplate': serializer.toJson<String>(promptTemplate),
      'defaultPromptTemplate': serializer.toJson<String>(defaultPromptTemplate),
      'realtimeSystemPrompt': serializer.toJson<String>(realtimeSystemPrompt),
      'promptVersion': serializer.toJson<int>(promptVersion),
      'samplePromptsJson': serializer.toJson<String>(samplePromptsJson),
      'isPreset': serializer.toJson<int>(isPreset),
      'isArchived': serializer.toJson<int>(isArchived),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ScenarioRow copyWith({
    String? id,
    String? code,
    String? name,
    String? description,
    String? iconKey,
    String? accentColor,
    String? rubricJson,
    String? promptTemplate,
    String? defaultPromptTemplate,
    String? realtimeSystemPrompt,
    int? promptVersion,
    String? samplePromptsJson,
    int? isPreset,
    int? isArchived,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) => ScenarioRow(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    description: description ?? this.description,
    iconKey: iconKey ?? this.iconKey,
    accentColor: accentColor ?? this.accentColor,
    rubricJson: rubricJson ?? this.rubricJson,
    promptTemplate: promptTemplate ?? this.promptTemplate,
    defaultPromptTemplate: defaultPromptTemplate ?? this.defaultPromptTemplate,
    realtimeSystemPrompt: realtimeSystemPrompt ?? this.realtimeSystemPrompt,
    promptVersion: promptVersion ?? this.promptVersion,
    samplePromptsJson: samplePromptsJson ?? this.samplePromptsJson,
    isPreset: isPreset ?? this.isPreset,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ScenarioRow copyWithCompanion(ScenariosCompanion data) {
    return ScenarioRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      accentColor: data.accentColor.present
          ? data.accentColor.value
          : this.accentColor,
      rubricJson: data.rubricJson.present
          ? data.rubricJson.value
          : this.rubricJson,
      promptTemplate: data.promptTemplate.present
          ? data.promptTemplate.value
          : this.promptTemplate,
      defaultPromptTemplate: data.defaultPromptTemplate.present
          ? data.defaultPromptTemplate.value
          : this.defaultPromptTemplate,
      realtimeSystemPrompt: data.realtimeSystemPrompt.present
          ? data.realtimeSystemPrompt.value
          : this.realtimeSystemPrompt,
      promptVersion: data.promptVersion.present
          ? data.promptVersion.value
          : this.promptVersion,
      samplePromptsJson: data.samplePromptsJson.present
          ? data.samplePromptsJson.value
          : this.samplePromptsJson,
      isPreset: data.isPreset.present ? data.isPreset.value : this.isPreset,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScenarioRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('accentColor: $accentColor, ')
          ..write('rubricJson: $rubricJson, ')
          ..write('promptTemplate: $promptTemplate, ')
          ..write('defaultPromptTemplate: $defaultPromptTemplate, ')
          ..write('realtimeSystemPrompt: $realtimeSystemPrompt, ')
          ..write('promptVersion: $promptVersion, ')
          ..write('samplePromptsJson: $samplePromptsJson, ')
          ..write('isPreset: $isPreset, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    description,
    iconKey,
    accentColor,
    rubricJson,
    promptTemplate,
    defaultPromptTemplate,
    realtimeSystemPrompt,
    promptVersion,
    samplePromptsJson,
    isPreset,
    isArchived,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScenarioRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.description == this.description &&
          other.iconKey == this.iconKey &&
          other.accentColor == this.accentColor &&
          other.rubricJson == this.rubricJson &&
          other.promptTemplate == this.promptTemplate &&
          other.defaultPromptTemplate == this.defaultPromptTemplate &&
          other.realtimeSystemPrompt == this.realtimeSystemPrompt &&
          other.promptVersion == this.promptVersion &&
          other.samplePromptsJson == this.samplePromptsJson &&
          other.isPreset == this.isPreset &&
          other.isArchived == this.isArchived &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ScenariosCompanion extends UpdateCompanion<ScenarioRow> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> description;
  final Value<String> iconKey;
  final Value<String> accentColor;
  final Value<String> rubricJson;
  final Value<String> promptTemplate;
  final Value<String> defaultPromptTemplate;
  final Value<String> realtimeSystemPrompt;
  final Value<int> promptVersion;
  final Value<String> samplePromptsJson;
  final Value<int> isPreset;
  final Value<int> isArchived;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ScenariosCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.accentColor = const Value.absent(),
    this.rubricJson = const Value.absent(),
    this.promptTemplate = const Value.absent(),
    this.defaultPromptTemplate = const Value.absent(),
    this.realtimeSystemPrompt = const Value.absent(),
    this.promptVersion = const Value.absent(),
    this.samplePromptsJson = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScenariosCompanion.insert({
    required String id,
    required String code,
    required String name,
    this.description = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.accentColor = const Value.absent(),
    this.rubricJson = const Value.absent(),
    required String promptTemplate,
    this.defaultPromptTemplate = const Value.absent(),
    this.realtimeSystemPrompt = const Value.absent(),
    this.promptVersion = const Value.absent(),
    this.samplePromptsJson = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       promptTemplate = Value(promptTemplate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ScenarioRow> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? iconKey,
    Expression<String>? accentColor,
    Expression<String>? rubricJson,
    Expression<String>? promptTemplate,
    Expression<String>? defaultPromptTemplate,
    Expression<String>? realtimeSystemPrompt,
    Expression<int>? promptVersion,
    Expression<String>? samplePromptsJson,
    Expression<int>? isPreset,
    Expression<int>? isArchived,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (iconKey != null) 'icon_key': iconKey,
      if (accentColor != null) 'accent_color': accentColor,
      if (rubricJson != null) 'rubric_json': rubricJson,
      if (promptTemplate != null) 'prompt_template': promptTemplate,
      if (defaultPromptTemplate != null)
        'default_prompt_template': defaultPromptTemplate,
      if (realtimeSystemPrompt != null)
        'realtime_system_prompt': realtimeSystemPrompt,
      if (promptVersion != null) 'prompt_version': promptVersion,
      if (samplePromptsJson != null) 'sample_prompts_json': samplePromptsJson,
      if (isPreset != null) 'is_preset': isPreset,
      if (isArchived != null) 'is_archived': isArchived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScenariosCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String>? description,
    Value<String>? iconKey,
    Value<String>? accentColor,
    Value<String>? rubricJson,
    Value<String>? promptTemplate,
    Value<String>? defaultPromptTemplate,
    Value<String>? realtimeSystemPrompt,
    Value<int>? promptVersion,
    Value<String>? samplePromptsJson,
    Value<int>? isPreset,
    Value<int>? isArchived,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ScenariosCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      accentColor: accentColor ?? this.accentColor,
      rubricJson: rubricJson ?? this.rubricJson,
      promptTemplate: promptTemplate ?? this.promptTemplate,
      defaultPromptTemplate:
          defaultPromptTemplate ?? this.defaultPromptTemplate,
      realtimeSystemPrompt: realtimeSystemPrompt ?? this.realtimeSystemPrompt,
      promptVersion: promptVersion ?? this.promptVersion,
      samplePromptsJson: samplePromptsJson ?? this.samplePromptsJson,
      isPreset: isPreset ?? this.isPreset,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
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
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (accentColor.present) {
      map['accent_color'] = Variable<String>(accentColor.value);
    }
    if (rubricJson.present) {
      map['rubric_json'] = Variable<String>(rubricJson.value);
    }
    if (promptTemplate.present) {
      map['prompt_template'] = Variable<String>(promptTemplate.value);
    }
    if (defaultPromptTemplate.present) {
      map['default_prompt_template'] = Variable<String>(
        defaultPromptTemplate.value,
      );
    }
    if (realtimeSystemPrompt.present) {
      map['realtime_system_prompt'] = Variable<String>(
        realtimeSystemPrompt.value,
      );
    }
    if (promptVersion.present) {
      map['prompt_version'] = Variable<int>(promptVersion.value);
    }
    if (samplePromptsJson.present) {
      map['sample_prompts_json'] = Variable<String>(samplePromptsJson.value);
    }
    if (isPreset.present) {
      map['is_preset'] = Variable<int>(isPreset.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<int>(isArchived.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScenariosCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('accentColor: $accentColor, ')
          ..write('rubricJson: $rubricJson, ')
          ..write('promptTemplate: $promptTemplate, ')
          ..write('defaultPromptTemplate: $defaultPromptTemplate, ')
          ..write('realtimeSystemPrompt: $realtimeSystemPrompt, ')
          ..write('promptVersion: $promptVersion, ')
          ..write('samplePromptsJson: $samplePromptsJson, ')
          ..write('isPreset: $isPreset, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScenarioPromptRevisionsTable extends ScenarioPromptRevisions
    with TableInfo<$ScenarioPromptRevisionsTable, PromptRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScenarioPromptRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scenarioIdMeta = const VerificationMeta(
    'scenarioId',
  );
  @override
  late final GeneratedColumn<String> scenarioId = GeneratedColumn<String>(
    'scenario_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scenarios (id)',
    ),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptTemplateMeta = const VerificationMeta(
    'promptTemplate',
  );
  @override
  late final GeneratedColumn<String> promptTemplate = GeneratedColumn<String>(
    'prompt_template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rubricJsonMeta = const VerificationMeta(
    'rubricJson',
  );
  @override
  late final GeneratedColumn<String> rubricJson = GeneratedColumn<String>(
    'rubric_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeNoteMeta = const VerificationMeta(
    'changeNote',
  );
  @override
  late final GeneratedColumn<String> changeNote = GeneratedColumn<String>(
    'change_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scenarioId,
    version,
    promptTemplate,
    rubricJson,
    changeNote,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scenario_prompt_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PromptRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scenario_id')) {
      context.handle(
        _scenarioIdMeta,
        scenarioId.isAcceptableOrUnknown(data['scenario_id']!, _scenarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scenarioIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('prompt_template')) {
      context.handle(
        _promptTemplateMeta,
        promptTemplate.isAcceptableOrUnknown(
          data['prompt_template']!,
          _promptTemplateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_promptTemplateMeta);
    }
    if (data.containsKey('rubric_json')) {
      context.handle(
        _rubricJsonMeta,
        rubricJson.isAcceptableOrUnknown(data['rubric_json']!, _rubricJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rubricJsonMeta);
    }
    if (data.containsKey('change_note')) {
      context.handle(
        _changeNoteMeta,
        changeNote.isAcceptableOrUnknown(data['change_note']!, _changeNoteMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PromptRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PromptRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scenarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scenario_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      promptTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_template'],
      )!,
      rubricJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rubric_json'],
      )!,
      changeNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ScenarioPromptRevisionsTable createAlias(String alias) {
    return $ScenarioPromptRevisionsTable(attachedDatabase, alias);
  }
}

class PromptRevisionRow extends DataClass
    implements Insertable<PromptRevisionRow> {
  final String id;
  final String scenarioId;
  final int version;
  final String promptTemplate;
  final String rubricJson;
  final String changeNote;
  final int createdAt;
  const PromptRevisionRow({
    required this.id,
    required this.scenarioId,
    required this.version,
    required this.promptTemplate,
    required this.rubricJson,
    required this.changeNote,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scenario_id'] = Variable<String>(scenarioId);
    map['version'] = Variable<int>(version);
    map['prompt_template'] = Variable<String>(promptTemplate);
    map['rubric_json'] = Variable<String>(rubricJson);
    map['change_note'] = Variable<String>(changeNote);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ScenarioPromptRevisionsCompanion toCompanion(bool nullToAbsent) {
    return ScenarioPromptRevisionsCompanion(
      id: Value(id),
      scenarioId: Value(scenarioId),
      version: Value(version),
      promptTemplate: Value(promptTemplate),
      rubricJson: Value(rubricJson),
      changeNote: Value(changeNote),
      createdAt: Value(createdAt),
    );
  }

  factory PromptRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PromptRevisionRow(
      id: serializer.fromJson<String>(json['id']),
      scenarioId: serializer.fromJson<String>(json['scenarioId']),
      version: serializer.fromJson<int>(json['version']),
      promptTemplate: serializer.fromJson<String>(json['promptTemplate']),
      rubricJson: serializer.fromJson<String>(json['rubricJson']),
      changeNote: serializer.fromJson<String>(json['changeNote']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scenarioId': serializer.toJson<String>(scenarioId),
      'version': serializer.toJson<int>(version),
      'promptTemplate': serializer.toJson<String>(promptTemplate),
      'rubricJson': serializer.toJson<String>(rubricJson),
      'changeNote': serializer.toJson<String>(changeNote),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  PromptRevisionRow copyWith({
    String? id,
    String? scenarioId,
    int? version,
    String? promptTemplate,
    String? rubricJson,
    String? changeNote,
    int? createdAt,
  }) => PromptRevisionRow(
    id: id ?? this.id,
    scenarioId: scenarioId ?? this.scenarioId,
    version: version ?? this.version,
    promptTemplate: promptTemplate ?? this.promptTemplate,
    rubricJson: rubricJson ?? this.rubricJson,
    changeNote: changeNote ?? this.changeNote,
    createdAt: createdAt ?? this.createdAt,
  );
  PromptRevisionRow copyWithCompanion(ScenarioPromptRevisionsCompanion data) {
    return PromptRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      scenarioId: data.scenarioId.present
          ? data.scenarioId.value
          : this.scenarioId,
      version: data.version.present ? data.version.value : this.version,
      promptTemplate: data.promptTemplate.present
          ? data.promptTemplate.value
          : this.promptTemplate,
      rubricJson: data.rubricJson.present
          ? data.rubricJson.value
          : this.rubricJson,
      changeNote: data.changeNote.present
          ? data.changeNote.value
          : this.changeNote,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PromptRevisionRow(')
          ..write('id: $id, ')
          ..write('scenarioId: $scenarioId, ')
          ..write('version: $version, ')
          ..write('promptTemplate: $promptTemplate, ')
          ..write('rubricJson: $rubricJson, ')
          ..write('changeNote: $changeNote, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scenarioId,
    version,
    promptTemplate,
    rubricJson,
    changeNote,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PromptRevisionRow &&
          other.id == this.id &&
          other.scenarioId == this.scenarioId &&
          other.version == this.version &&
          other.promptTemplate == this.promptTemplate &&
          other.rubricJson == this.rubricJson &&
          other.changeNote == this.changeNote &&
          other.createdAt == this.createdAt);
}

class ScenarioPromptRevisionsCompanion
    extends UpdateCompanion<PromptRevisionRow> {
  final Value<String> id;
  final Value<String> scenarioId;
  final Value<int> version;
  final Value<String> promptTemplate;
  final Value<String> rubricJson;
  final Value<String> changeNote;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ScenarioPromptRevisionsCompanion({
    this.id = const Value.absent(),
    this.scenarioId = const Value.absent(),
    this.version = const Value.absent(),
    this.promptTemplate = const Value.absent(),
    this.rubricJson = const Value.absent(),
    this.changeNote = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScenarioPromptRevisionsCompanion.insert({
    required String id,
    required String scenarioId,
    required int version,
    required String promptTemplate,
    required String rubricJson,
    this.changeNote = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scenarioId = Value(scenarioId),
       version = Value(version),
       promptTemplate = Value(promptTemplate),
       rubricJson = Value(rubricJson),
       createdAt = Value(createdAt);
  static Insertable<PromptRevisionRow> custom({
    Expression<String>? id,
    Expression<String>? scenarioId,
    Expression<int>? version,
    Expression<String>? promptTemplate,
    Expression<String>? rubricJson,
    Expression<String>? changeNote,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scenarioId != null) 'scenario_id': scenarioId,
      if (version != null) 'version': version,
      if (promptTemplate != null) 'prompt_template': promptTemplate,
      if (rubricJson != null) 'rubric_json': rubricJson,
      if (changeNote != null) 'change_note': changeNote,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScenarioPromptRevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? scenarioId,
    Value<int>? version,
    Value<String>? promptTemplate,
    Value<String>? rubricJson,
    Value<String>? changeNote,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ScenarioPromptRevisionsCompanion(
      id: id ?? this.id,
      scenarioId: scenarioId ?? this.scenarioId,
      version: version ?? this.version,
      promptTemplate: promptTemplate ?? this.promptTemplate,
      rubricJson: rubricJson ?? this.rubricJson,
      changeNote: changeNote ?? this.changeNote,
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
    if (scenarioId.present) {
      map['scenario_id'] = Variable<String>(scenarioId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (promptTemplate.present) {
      map['prompt_template'] = Variable<String>(promptTemplate.value);
    }
    if (rubricJson.present) {
      map['rubric_json'] = Variable<String>(rubricJson.value);
    }
    if (changeNote.present) {
      map['change_note'] = Variable<String>(changeNote.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScenarioPromptRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('scenarioId: $scenarioId, ')
          ..write('version: $version, ')
          ..write('promptTemplate: $promptTemplate, ')
          ..write('rubricJson: $rubricJson, ')
          ..write('changeNote: $changeNote, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PracticeSessionsTable extends PracticeSessions
    with TableInfo<$PracticeSessionsTable, PracticeSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scenarioIdMeta = const VerificationMeta(
    'scenarioId',
  );
  @override
  late final GeneratedColumn<String> scenarioId = GeneratedColumn<String>(
    'scenario_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scenarios (id)',
    ),
  );
  static const VerificationMeta _sessionModeMeta = const VerificationMeta(
    'sessionMode',
  );
  @override
  late final GeneratedColumn<String> sessionMode = GeneratedColumn<String>(
    'session_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('monologue_record'),
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('review'),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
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
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _promptUsedMeta = const VerificationMeta(
    'promptUsed',
  );
  @override
  late final GeneratedColumn<String> promptUsed = GeneratedColumn<String>(
    'prompt_used',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _customNoteMeta = const VerificationMeta(
    'customNote',
  );
  @override
  late final GeneratedColumn<String> customNote = GeneratedColumn<String>(
    'custom_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioRefMeta = const VerificationMeta(
    'audioRef',
  );
  @override
  late final GeneratedColumn<String> audioRef = GeneratedColumn<String>(
    'audio_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioMimeMeta = const VerificationMeta(
    'audioMime',
  );
  @override
  late final GeneratedColumn<String> audioMime = GeneratedColumn<String>(
    'audio_mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    scenarioId,
    sessionMode,
    purpose,
    sourceType,
    status,
    title,
    promptUsed,
    customNote,
    audioRef,
    audioMime,
    durationMs,
    fileSizeBytes,
    errorMessage,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PracticeSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scenario_id')) {
      context.handle(
        _scenarioIdMeta,
        scenarioId.isAcceptableOrUnknown(data['scenario_id']!, _scenarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scenarioIdMeta);
    }
    if (data.containsKey('session_mode')) {
      context.handle(
        _sessionModeMeta,
        sessionMode.isAcceptableOrUnknown(
          data['session_mode']!,
          _sessionModeMeta,
        ),
      );
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('prompt_used')) {
      context.handle(
        _promptUsedMeta,
        promptUsed.isAcceptableOrUnknown(data['prompt_used']!, _promptUsedMeta),
      );
    }
    if (data.containsKey('custom_note')) {
      context.handle(
        _customNoteMeta,
        customNote.isAcceptableOrUnknown(data['custom_note']!, _customNoteMeta),
      );
    }
    if (data.containsKey('audio_ref')) {
      context.handle(
        _audioRefMeta,
        audioRef.isAcceptableOrUnknown(data['audio_ref']!, _audioRefMeta),
      );
    }
    if (data.containsKey('audio_mime')) {
      context.handle(
        _audioMimeMeta,
        audioMime.isAcceptableOrUnknown(data['audio_mime']!, _audioMimeMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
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
  PracticeSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scenarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scenario_id'],
      )!,
      sessionMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_mode'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      promptUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_used'],
      )!,
      customNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_note'],
      )!,
      audioRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_ref'],
      )!,
      audioMime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_mime'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      )!,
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
  $PracticeSessionsTable createAlias(String alias) {
    return $PracticeSessionsTable(attachedDatabase, alias);
  }
}

class PracticeSessionRow extends DataClass
    implements Insertable<PracticeSessionRow> {
  final String id;
  final String scenarioId;
  final String sessionMode;

  /// 本次用途：review = 复盘已发生的沟通，pretrain = 为重要沟通做预训练。
  final String purpose;
  final String sourceType;
  final String status;
  final String title;
  final String promptUsed;
  final String customNote;
  final String audioRef;
  final String audioMime;
  final int durationMs;
  final int fileSizeBytes;
  final String errorMessage;
  final int createdAt;
  final int updatedAt;
  const PracticeSessionRow({
    required this.id,
    required this.scenarioId,
    required this.sessionMode,
    required this.purpose,
    required this.sourceType,
    required this.status,
    required this.title,
    required this.promptUsed,
    required this.customNote,
    required this.audioRef,
    required this.audioMime,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scenario_id'] = Variable<String>(scenarioId);
    map['session_mode'] = Variable<String>(sessionMode);
    map['purpose'] = Variable<String>(purpose);
    map['source_type'] = Variable<String>(sourceType);
    map['status'] = Variable<String>(status);
    map['title'] = Variable<String>(title);
    map['prompt_used'] = Variable<String>(promptUsed);
    map['custom_note'] = Variable<String>(customNote);
    map['audio_ref'] = Variable<String>(audioRef);
    map['audio_mime'] = Variable<String>(audioMime);
    map['duration_ms'] = Variable<int>(durationMs);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['error_message'] = Variable<String>(errorMessage);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PracticeSessionsCompanion toCompanion(bool nullToAbsent) {
    return PracticeSessionsCompanion(
      id: Value(id),
      scenarioId: Value(scenarioId),
      sessionMode: Value(sessionMode),
      purpose: Value(purpose),
      sourceType: Value(sourceType),
      status: Value(status),
      title: Value(title),
      promptUsed: Value(promptUsed),
      customNote: Value(customNote),
      audioRef: Value(audioRef),
      audioMime: Value(audioMime),
      durationMs: Value(durationMs),
      fileSizeBytes: Value(fileSizeBytes),
      errorMessage: Value(errorMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PracticeSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeSessionRow(
      id: serializer.fromJson<String>(json['id']),
      scenarioId: serializer.fromJson<String>(json['scenarioId']),
      sessionMode: serializer.fromJson<String>(json['sessionMode']),
      purpose: serializer.fromJson<String>(json['purpose']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      status: serializer.fromJson<String>(json['status']),
      title: serializer.fromJson<String>(json['title']),
      promptUsed: serializer.fromJson<String>(json['promptUsed']),
      customNote: serializer.fromJson<String>(json['customNote']),
      audioRef: serializer.fromJson<String>(json['audioRef']),
      audioMime: serializer.fromJson<String>(json['audioMime']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      errorMessage: serializer.fromJson<String>(json['errorMessage']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scenarioId': serializer.toJson<String>(scenarioId),
      'sessionMode': serializer.toJson<String>(sessionMode),
      'purpose': serializer.toJson<String>(purpose),
      'sourceType': serializer.toJson<String>(sourceType),
      'status': serializer.toJson<String>(status),
      'title': serializer.toJson<String>(title),
      'promptUsed': serializer.toJson<String>(promptUsed),
      'customNote': serializer.toJson<String>(customNote),
      'audioRef': serializer.toJson<String>(audioRef),
      'audioMime': serializer.toJson<String>(audioMime),
      'durationMs': serializer.toJson<int>(durationMs),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'errorMessage': serializer.toJson<String>(errorMessage),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PracticeSessionRow copyWith({
    String? id,
    String? scenarioId,
    String? sessionMode,
    String? purpose,
    String? sourceType,
    String? status,
    String? title,
    String? promptUsed,
    String? customNote,
    String? audioRef,
    String? audioMime,
    int? durationMs,
    int? fileSizeBytes,
    String? errorMessage,
    int? createdAt,
    int? updatedAt,
  }) => PracticeSessionRow(
    id: id ?? this.id,
    scenarioId: scenarioId ?? this.scenarioId,
    sessionMode: sessionMode ?? this.sessionMode,
    purpose: purpose ?? this.purpose,
    sourceType: sourceType ?? this.sourceType,
    status: status ?? this.status,
    title: title ?? this.title,
    promptUsed: promptUsed ?? this.promptUsed,
    customNote: customNote ?? this.customNote,
    audioRef: audioRef ?? this.audioRef,
    audioMime: audioMime ?? this.audioMime,
    durationMs: durationMs ?? this.durationMs,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    errorMessage: errorMessage ?? this.errorMessage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PracticeSessionRow copyWithCompanion(PracticeSessionsCompanion data) {
    return PracticeSessionRow(
      id: data.id.present ? data.id.value : this.id,
      scenarioId: data.scenarioId.present
          ? data.scenarioId.value
          : this.scenarioId,
      sessionMode: data.sessionMode.present
          ? data.sessionMode.value
          : this.sessionMode,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      status: data.status.present ? data.status.value : this.status,
      title: data.title.present ? data.title.value : this.title,
      promptUsed: data.promptUsed.present
          ? data.promptUsed.value
          : this.promptUsed,
      customNote: data.customNote.present
          ? data.customNote.value
          : this.customNote,
      audioRef: data.audioRef.present ? data.audioRef.value : this.audioRef,
      audioMime: data.audioMime.present ? data.audioMime.value : this.audioMime,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeSessionRow(')
          ..write('id: $id, ')
          ..write('scenarioId: $scenarioId, ')
          ..write('sessionMode: $sessionMode, ')
          ..write('purpose: $purpose, ')
          ..write('sourceType: $sourceType, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('promptUsed: $promptUsed, ')
          ..write('customNote: $customNote, ')
          ..write('audioRef: $audioRef, ')
          ..write('audioMime: $audioMime, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scenarioId,
    sessionMode,
    purpose,
    sourceType,
    status,
    title,
    promptUsed,
    customNote,
    audioRef,
    audioMime,
    durationMs,
    fileSizeBytes,
    errorMessage,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeSessionRow &&
          other.id == this.id &&
          other.scenarioId == this.scenarioId &&
          other.sessionMode == this.sessionMode &&
          other.purpose == this.purpose &&
          other.sourceType == this.sourceType &&
          other.status == this.status &&
          other.title == this.title &&
          other.promptUsed == this.promptUsed &&
          other.customNote == this.customNote &&
          other.audioRef == this.audioRef &&
          other.audioMime == this.audioMime &&
          other.durationMs == this.durationMs &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.errorMessage == this.errorMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PracticeSessionsCompanion extends UpdateCompanion<PracticeSessionRow> {
  final Value<String> id;
  final Value<String> scenarioId;
  final Value<String> sessionMode;
  final Value<String> purpose;
  final Value<String> sourceType;
  final Value<String> status;
  final Value<String> title;
  final Value<String> promptUsed;
  final Value<String> customNote;
  final Value<String> audioRef;
  final Value<String> audioMime;
  final Value<int> durationMs;
  final Value<int> fileSizeBytes;
  final Value<String> errorMessage;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PracticeSessionsCompanion({
    this.id = const Value.absent(),
    this.scenarioId = const Value.absent(),
    this.sessionMode = const Value.absent(),
    this.purpose = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.promptUsed = const Value.absent(),
    this.customNote = const Value.absent(),
    this.audioRef = const Value.absent(),
    this.audioMime = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PracticeSessionsCompanion.insert({
    required String id,
    required String scenarioId,
    this.sessionMode = const Value.absent(),
    this.purpose = const Value.absent(),
    required String sourceType,
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.promptUsed = const Value.absent(),
    this.customNote = const Value.absent(),
    this.audioRef = const Value.absent(),
    this.audioMime = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.errorMessage = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scenarioId = Value(scenarioId),
       sourceType = Value(sourceType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PracticeSessionRow> custom({
    Expression<String>? id,
    Expression<String>? scenarioId,
    Expression<String>? sessionMode,
    Expression<String>? purpose,
    Expression<String>? sourceType,
    Expression<String>? status,
    Expression<String>? title,
    Expression<String>? promptUsed,
    Expression<String>? customNote,
    Expression<String>? audioRef,
    Expression<String>? audioMime,
    Expression<int>? durationMs,
    Expression<int>? fileSizeBytes,
    Expression<String>? errorMessage,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scenarioId != null) 'scenario_id': scenarioId,
      if (sessionMode != null) 'session_mode': sessionMode,
      if (purpose != null) 'purpose': purpose,
      if (sourceType != null) 'source_type': sourceType,
      if (status != null) 'status': status,
      if (title != null) 'title': title,
      if (promptUsed != null) 'prompt_used': promptUsed,
      if (customNote != null) 'custom_note': customNote,
      if (audioRef != null) 'audio_ref': audioRef,
      if (audioMime != null) 'audio_mime': audioMime,
      if (durationMs != null) 'duration_ms': durationMs,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (errorMessage != null) 'error_message': errorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PracticeSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? scenarioId,
    Value<String>? sessionMode,
    Value<String>? purpose,
    Value<String>? sourceType,
    Value<String>? status,
    Value<String>? title,
    Value<String>? promptUsed,
    Value<String>? customNote,
    Value<String>? audioRef,
    Value<String>? audioMime,
    Value<int>? durationMs,
    Value<int>? fileSizeBytes,
    Value<String>? errorMessage,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PracticeSessionsCompanion(
      id: id ?? this.id,
      scenarioId: scenarioId ?? this.scenarioId,
      sessionMode: sessionMode ?? this.sessionMode,
      purpose: purpose ?? this.purpose,
      sourceType: sourceType ?? this.sourceType,
      status: status ?? this.status,
      title: title ?? this.title,
      promptUsed: promptUsed ?? this.promptUsed,
      customNote: customNote ?? this.customNote,
      audioRef: audioRef ?? this.audioRef,
      audioMime: audioMime ?? this.audioMime,
      durationMs: durationMs ?? this.durationMs,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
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
    if (scenarioId.present) {
      map['scenario_id'] = Variable<String>(scenarioId.value);
    }
    if (sessionMode.present) {
      map['session_mode'] = Variable<String>(sessionMode.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (promptUsed.present) {
      map['prompt_used'] = Variable<String>(promptUsed.value);
    }
    if (customNote.present) {
      map['custom_note'] = Variable<String>(customNote.value);
    }
    if (audioRef.present) {
      map['audio_ref'] = Variable<String>(audioRef.value);
    }
    if (audioMime.present) {
      map['audio_mime'] = Variable<String>(audioMime.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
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
    return (StringBuffer('PracticeSessionsCompanion(')
          ..write('id: $id, ')
          ..write('scenarioId: $scenarioId, ')
          ..write('sessionMode: $sessionMode, ')
          ..write('purpose: $purpose, ')
          ..write('sourceType: $sourceType, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('promptUsed: $promptUsed, ')
          ..write('customNote: $customNote, ')
          ..write('audioRef: $audioRef, ')
          ..write('audioMime: $audioMime, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalysisResultsTable extends AnalysisResults
    with TableInfo<$AnalysisResultsTable, AnalysisResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES practice_sessions (id)',
    ),
  );
  static const VerificationMeta _promptVersionUsedMeta = const VerificationMeta(
    'promptVersionUsed',
  );
  @override
  late final GeneratedColumn<int> promptVersionUsed = GeneratedColumn<int>(
    'prompt_version_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _promptSnapshotMeta = const VerificationMeta(
    'promptSnapshot',
  );
  @override
  late final GeneratedColumn<String> promptSnapshot = GeneratedColumn<String>(
    'prompt_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isLatestMeta = const VerificationMeta(
    'isLatest',
  );
  @override
  late final GeneratedColumn<int> isLatest = GeneratedColumn<int>(
    'is_latest',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('openai'),
  );
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _overallScoreMeta = const VerificationMeta(
    'overallScore',
  );
  @override
  late final GeneratedColumn<int> overallScore = GeneratedColumn<int>(
    'overall_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dimensionScoresJsonMeta =
      const VerificationMeta('dimensionScoresJson');
  @override
  late final GeneratedColumn<String> dimensionScoresJson =
      GeneratedColumn<String>(
        'dimension_scores_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _strengthsJsonMeta = const VerificationMeta(
    'strengthsJson',
  );
  @override
  late final GeneratedColumn<String> strengthsJson = GeneratedColumn<String>(
    'strengths_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _issuesJsonMeta = const VerificationMeta(
    'issuesJson',
  );
  @override
  late final GeneratedColumn<String> issuesJson = GeneratedColumn<String>(
    'issues_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _rewrittenSampleMeta = const VerificationMeta(
    'rewrittenSample',
  );
  @override
  late final GeneratedColumn<String> rewrittenSample = GeneratedColumn<String>(
    'rewritten_sample',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _actionItemsJsonMeta = const VerificationMeta(
    'actionItemsJson',
  );
  @override
  late final GeneratedColumn<String> actionItemsJson = GeneratedColumn<String>(
    'action_items_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _rawResponseMeta = const VerificationMeta(
    'rawResponse',
  );
  @override
  late final GeneratedColumn<String> rawResponse = GeneratedColumn<String>(
    'raw_response',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latencyMsMeta = const VerificationMeta(
    'latencyMs',
  );
  @override
  late final GeneratedColumn<int> latencyMs = GeneratedColumn<int>(
    'latency_ms',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    promptVersionUsed,
    promptSnapshot,
    isLatest,
    provider,
    modelName,
    overallScore,
    summary,
    transcript,
    dimensionScoresJson,
    strengthsJson,
    issuesJson,
    rewrittenSample,
    actionItemsJson,
    rawResponse,
    latencyMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('prompt_version_used')) {
      context.handle(
        _promptVersionUsedMeta,
        promptVersionUsed.isAcceptableOrUnknown(
          data['prompt_version_used']!,
          _promptVersionUsedMeta,
        ),
      );
    }
    if (data.containsKey('prompt_snapshot')) {
      context.handle(
        _promptSnapshotMeta,
        promptSnapshot.isAcceptableOrUnknown(
          data['prompt_snapshot']!,
          _promptSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('is_latest')) {
      context.handle(
        _isLatestMeta,
        isLatest.isAcceptableOrUnknown(data['is_latest']!, _isLatestMeta),
      );
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
      );
    }
    if (data.containsKey('overall_score')) {
      context.handle(
        _overallScoreMeta,
        overallScore.isAcceptableOrUnknown(
          data['overall_score']!,
          _overallScoreMeta,
        ),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('dimension_scores_json')) {
      context.handle(
        _dimensionScoresJsonMeta,
        dimensionScoresJson.isAcceptableOrUnknown(
          data['dimension_scores_json']!,
          _dimensionScoresJsonMeta,
        ),
      );
    }
    if (data.containsKey('strengths_json')) {
      context.handle(
        _strengthsJsonMeta,
        strengthsJson.isAcceptableOrUnknown(
          data['strengths_json']!,
          _strengthsJsonMeta,
        ),
      );
    }
    if (data.containsKey('issues_json')) {
      context.handle(
        _issuesJsonMeta,
        issuesJson.isAcceptableOrUnknown(data['issues_json']!, _issuesJsonMeta),
      );
    }
    if (data.containsKey('rewritten_sample')) {
      context.handle(
        _rewrittenSampleMeta,
        rewrittenSample.isAcceptableOrUnknown(
          data['rewritten_sample']!,
          _rewrittenSampleMeta,
        ),
      );
    }
    if (data.containsKey('action_items_json')) {
      context.handle(
        _actionItemsJsonMeta,
        actionItemsJson.isAcceptableOrUnknown(
          data['action_items_json']!,
          _actionItemsJsonMeta,
        ),
      );
    }
    if (data.containsKey('raw_response')) {
      context.handle(
        _rawResponseMeta,
        rawResponse.isAcceptableOrUnknown(
          data['raw_response']!,
          _rawResponseMeta,
        ),
      );
    }
    if (data.containsKey('latency_ms')) {
      context.handle(
        _latencyMsMeta,
        latencyMs.isAcceptableOrUnknown(data['latency_ms']!, _latencyMsMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalysisResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      promptVersionUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prompt_version_used'],
      )!,
      promptSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_snapshot'],
      )!,
      isLatest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_latest'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      )!,
      overallScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}overall_score'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      dimensionScoresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimension_scores_json'],
      )!,
      strengthsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strengths_json'],
      )!,
      issuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issues_json'],
      )!,
      rewrittenSample: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rewritten_sample'],
      )!,
      actionItemsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_items_json'],
      )!,
      rawResponse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_response'],
      )!,
      latencyMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latency_ms'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AnalysisResultsTable createAlias(String alias) {
    return $AnalysisResultsTable(attachedDatabase, alias);
  }
}

class AnalysisResultRow extends DataClass
    implements Insertable<AnalysisResultRow> {
  final String id;
  final String sessionId;
  final int promptVersionUsed;
  final String promptSnapshot;
  final int isLatest;
  final String provider;
  final String modelName;
  final int overallScore;
  final String summary;
  final String transcript;
  final String dimensionScoresJson;
  final String strengthsJson;
  final String issuesJson;
  final String rewrittenSample;
  final String actionItemsJson;
  final String rawResponse;
  final int latencyMs;
  final int createdAt;
  const AnalysisResultRow({
    required this.id,
    required this.sessionId,
    required this.promptVersionUsed,
    required this.promptSnapshot,
    required this.isLatest,
    required this.provider,
    required this.modelName,
    required this.overallScore,
    required this.summary,
    required this.transcript,
    required this.dimensionScoresJson,
    required this.strengthsJson,
    required this.issuesJson,
    required this.rewrittenSample,
    required this.actionItemsJson,
    required this.rawResponse,
    required this.latencyMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['prompt_version_used'] = Variable<int>(promptVersionUsed);
    map['prompt_snapshot'] = Variable<String>(promptSnapshot);
    map['is_latest'] = Variable<int>(isLatest);
    map['provider'] = Variable<String>(provider);
    map['model_name'] = Variable<String>(modelName);
    map['overall_score'] = Variable<int>(overallScore);
    map['summary'] = Variable<String>(summary);
    map['transcript'] = Variable<String>(transcript);
    map['dimension_scores_json'] = Variable<String>(dimensionScoresJson);
    map['strengths_json'] = Variable<String>(strengthsJson);
    map['issues_json'] = Variable<String>(issuesJson);
    map['rewritten_sample'] = Variable<String>(rewrittenSample);
    map['action_items_json'] = Variable<String>(actionItemsJson);
    map['raw_response'] = Variable<String>(rawResponse);
    map['latency_ms'] = Variable<int>(latencyMs);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AnalysisResultsCompanion toCompanion(bool nullToAbsent) {
    return AnalysisResultsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      promptVersionUsed: Value(promptVersionUsed),
      promptSnapshot: Value(promptSnapshot),
      isLatest: Value(isLatest),
      provider: Value(provider),
      modelName: Value(modelName),
      overallScore: Value(overallScore),
      summary: Value(summary),
      transcript: Value(transcript),
      dimensionScoresJson: Value(dimensionScoresJson),
      strengthsJson: Value(strengthsJson),
      issuesJson: Value(issuesJson),
      rewrittenSample: Value(rewrittenSample),
      actionItemsJson: Value(actionItemsJson),
      rawResponse: Value(rawResponse),
      latencyMs: Value(latencyMs),
      createdAt: Value(createdAt),
    );
  }

  factory AnalysisResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisResultRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      promptVersionUsed: serializer.fromJson<int>(json['promptVersionUsed']),
      promptSnapshot: serializer.fromJson<String>(json['promptSnapshot']),
      isLatest: serializer.fromJson<int>(json['isLatest']),
      provider: serializer.fromJson<String>(json['provider']),
      modelName: serializer.fromJson<String>(json['modelName']),
      overallScore: serializer.fromJson<int>(json['overallScore']),
      summary: serializer.fromJson<String>(json['summary']),
      transcript: serializer.fromJson<String>(json['transcript']),
      dimensionScoresJson: serializer.fromJson<String>(
        json['dimensionScoresJson'],
      ),
      strengthsJson: serializer.fromJson<String>(json['strengthsJson']),
      issuesJson: serializer.fromJson<String>(json['issuesJson']),
      rewrittenSample: serializer.fromJson<String>(json['rewrittenSample']),
      actionItemsJson: serializer.fromJson<String>(json['actionItemsJson']),
      rawResponse: serializer.fromJson<String>(json['rawResponse']),
      latencyMs: serializer.fromJson<int>(json['latencyMs']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'promptVersionUsed': serializer.toJson<int>(promptVersionUsed),
      'promptSnapshot': serializer.toJson<String>(promptSnapshot),
      'isLatest': serializer.toJson<int>(isLatest),
      'provider': serializer.toJson<String>(provider),
      'modelName': serializer.toJson<String>(modelName),
      'overallScore': serializer.toJson<int>(overallScore),
      'summary': serializer.toJson<String>(summary),
      'transcript': serializer.toJson<String>(transcript),
      'dimensionScoresJson': serializer.toJson<String>(dimensionScoresJson),
      'strengthsJson': serializer.toJson<String>(strengthsJson),
      'issuesJson': serializer.toJson<String>(issuesJson),
      'rewrittenSample': serializer.toJson<String>(rewrittenSample),
      'actionItemsJson': serializer.toJson<String>(actionItemsJson),
      'rawResponse': serializer.toJson<String>(rawResponse),
      'latencyMs': serializer.toJson<int>(latencyMs),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AnalysisResultRow copyWith({
    String? id,
    String? sessionId,
    int? promptVersionUsed,
    String? promptSnapshot,
    int? isLatest,
    String? provider,
    String? modelName,
    int? overallScore,
    String? summary,
    String? transcript,
    String? dimensionScoresJson,
    String? strengthsJson,
    String? issuesJson,
    String? rewrittenSample,
    String? actionItemsJson,
    String? rawResponse,
    int? latencyMs,
    int? createdAt,
  }) => AnalysisResultRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    promptVersionUsed: promptVersionUsed ?? this.promptVersionUsed,
    promptSnapshot: promptSnapshot ?? this.promptSnapshot,
    isLatest: isLatest ?? this.isLatest,
    provider: provider ?? this.provider,
    modelName: modelName ?? this.modelName,
    overallScore: overallScore ?? this.overallScore,
    summary: summary ?? this.summary,
    transcript: transcript ?? this.transcript,
    dimensionScoresJson: dimensionScoresJson ?? this.dimensionScoresJson,
    strengthsJson: strengthsJson ?? this.strengthsJson,
    issuesJson: issuesJson ?? this.issuesJson,
    rewrittenSample: rewrittenSample ?? this.rewrittenSample,
    actionItemsJson: actionItemsJson ?? this.actionItemsJson,
    rawResponse: rawResponse ?? this.rawResponse,
    latencyMs: latencyMs ?? this.latencyMs,
    createdAt: createdAt ?? this.createdAt,
  );
  AnalysisResultRow copyWithCompanion(AnalysisResultsCompanion data) {
    return AnalysisResultRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      promptVersionUsed: data.promptVersionUsed.present
          ? data.promptVersionUsed.value
          : this.promptVersionUsed,
      promptSnapshot: data.promptSnapshot.present
          ? data.promptSnapshot.value
          : this.promptSnapshot,
      isLatest: data.isLatest.present ? data.isLatest.value : this.isLatest,
      provider: data.provider.present ? data.provider.value : this.provider,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
      overallScore: data.overallScore.present
          ? data.overallScore.value
          : this.overallScore,
      summary: data.summary.present ? data.summary.value : this.summary,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      dimensionScoresJson: data.dimensionScoresJson.present
          ? data.dimensionScoresJson.value
          : this.dimensionScoresJson,
      strengthsJson: data.strengthsJson.present
          ? data.strengthsJson.value
          : this.strengthsJson,
      issuesJson: data.issuesJson.present
          ? data.issuesJson.value
          : this.issuesJson,
      rewrittenSample: data.rewrittenSample.present
          ? data.rewrittenSample.value
          : this.rewrittenSample,
      actionItemsJson: data.actionItemsJson.present
          ? data.actionItemsJson.value
          : this.actionItemsJson,
      rawResponse: data.rawResponse.present
          ? data.rawResponse.value
          : this.rawResponse,
      latencyMs: data.latencyMs.present ? data.latencyMs.value : this.latencyMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisResultRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('promptVersionUsed: $promptVersionUsed, ')
          ..write('promptSnapshot: $promptSnapshot, ')
          ..write('isLatest: $isLatest, ')
          ..write('provider: $provider, ')
          ..write('modelName: $modelName, ')
          ..write('overallScore: $overallScore, ')
          ..write('summary: $summary, ')
          ..write('transcript: $transcript, ')
          ..write('dimensionScoresJson: $dimensionScoresJson, ')
          ..write('strengthsJson: $strengthsJson, ')
          ..write('issuesJson: $issuesJson, ')
          ..write('rewrittenSample: $rewrittenSample, ')
          ..write('actionItemsJson: $actionItemsJson, ')
          ..write('rawResponse: $rawResponse, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    promptVersionUsed,
    promptSnapshot,
    isLatest,
    provider,
    modelName,
    overallScore,
    summary,
    transcript,
    dimensionScoresJson,
    strengthsJson,
    issuesJson,
    rewrittenSample,
    actionItemsJson,
    rawResponse,
    latencyMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisResultRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.promptVersionUsed == this.promptVersionUsed &&
          other.promptSnapshot == this.promptSnapshot &&
          other.isLatest == this.isLatest &&
          other.provider == this.provider &&
          other.modelName == this.modelName &&
          other.overallScore == this.overallScore &&
          other.summary == this.summary &&
          other.transcript == this.transcript &&
          other.dimensionScoresJson == this.dimensionScoresJson &&
          other.strengthsJson == this.strengthsJson &&
          other.issuesJson == this.issuesJson &&
          other.rewrittenSample == this.rewrittenSample &&
          other.actionItemsJson == this.actionItemsJson &&
          other.rawResponse == this.rawResponse &&
          other.latencyMs == this.latencyMs &&
          other.createdAt == this.createdAt);
}

class AnalysisResultsCompanion extends UpdateCompanion<AnalysisResultRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> promptVersionUsed;
  final Value<String> promptSnapshot;
  final Value<int> isLatest;
  final Value<String> provider;
  final Value<String> modelName;
  final Value<int> overallScore;
  final Value<String> summary;
  final Value<String> transcript;
  final Value<String> dimensionScoresJson;
  final Value<String> strengthsJson;
  final Value<String> issuesJson;
  final Value<String> rewrittenSample;
  final Value<String> actionItemsJson;
  final Value<String> rawResponse;
  final Value<int> latencyMs;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AnalysisResultsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.promptVersionUsed = const Value.absent(),
    this.promptSnapshot = const Value.absent(),
    this.isLatest = const Value.absent(),
    this.provider = const Value.absent(),
    this.modelName = const Value.absent(),
    this.overallScore = const Value.absent(),
    this.summary = const Value.absent(),
    this.transcript = const Value.absent(),
    this.dimensionScoresJson = const Value.absent(),
    this.strengthsJson = const Value.absent(),
    this.issuesJson = const Value.absent(),
    this.rewrittenSample = const Value.absent(),
    this.actionItemsJson = const Value.absent(),
    this.rawResponse = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnalysisResultsCompanion.insert({
    required String id,
    required String sessionId,
    this.promptVersionUsed = const Value.absent(),
    this.promptSnapshot = const Value.absent(),
    this.isLatest = const Value.absent(),
    this.provider = const Value.absent(),
    this.modelName = const Value.absent(),
    this.overallScore = const Value.absent(),
    this.summary = const Value.absent(),
    this.transcript = const Value.absent(),
    this.dimensionScoresJson = const Value.absent(),
    this.strengthsJson = const Value.absent(),
    this.issuesJson = const Value.absent(),
    this.rewrittenSample = const Value.absent(),
    this.actionItemsJson = const Value.absent(),
    this.rawResponse = const Value.absent(),
    this.latencyMs = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       createdAt = Value(createdAt);
  static Insertable<AnalysisResultRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? promptVersionUsed,
    Expression<String>? promptSnapshot,
    Expression<int>? isLatest,
    Expression<String>? provider,
    Expression<String>? modelName,
    Expression<int>? overallScore,
    Expression<String>? summary,
    Expression<String>? transcript,
    Expression<String>? dimensionScoresJson,
    Expression<String>? strengthsJson,
    Expression<String>? issuesJson,
    Expression<String>? rewrittenSample,
    Expression<String>? actionItemsJson,
    Expression<String>? rawResponse,
    Expression<int>? latencyMs,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (promptVersionUsed != null) 'prompt_version_used': promptVersionUsed,
      if (promptSnapshot != null) 'prompt_snapshot': promptSnapshot,
      if (isLatest != null) 'is_latest': isLatest,
      if (provider != null) 'provider': provider,
      if (modelName != null) 'model_name': modelName,
      if (overallScore != null) 'overall_score': overallScore,
      if (summary != null) 'summary': summary,
      if (transcript != null) 'transcript': transcript,
      if (dimensionScoresJson != null)
        'dimension_scores_json': dimensionScoresJson,
      if (strengthsJson != null) 'strengths_json': strengthsJson,
      if (issuesJson != null) 'issues_json': issuesJson,
      if (rewrittenSample != null) 'rewritten_sample': rewrittenSample,
      if (actionItemsJson != null) 'action_items_json': actionItemsJson,
      if (rawResponse != null) 'raw_response': rawResponse,
      if (latencyMs != null) 'latency_ms': latencyMs,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnalysisResultsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? promptVersionUsed,
    Value<String>? promptSnapshot,
    Value<int>? isLatest,
    Value<String>? provider,
    Value<String>? modelName,
    Value<int>? overallScore,
    Value<String>? summary,
    Value<String>? transcript,
    Value<String>? dimensionScoresJson,
    Value<String>? strengthsJson,
    Value<String>? issuesJson,
    Value<String>? rewrittenSample,
    Value<String>? actionItemsJson,
    Value<String>? rawResponse,
    Value<int>? latencyMs,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AnalysisResultsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      promptVersionUsed: promptVersionUsed ?? this.promptVersionUsed,
      promptSnapshot: promptSnapshot ?? this.promptSnapshot,
      isLatest: isLatest ?? this.isLatest,
      provider: provider ?? this.provider,
      modelName: modelName ?? this.modelName,
      overallScore: overallScore ?? this.overallScore,
      summary: summary ?? this.summary,
      transcript: transcript ?? this.transcript,
      dimensionScoresJson: dimensionScoresJson ?? this.dimensionScoresJson,
      strengthsJson: strengthsJson ?? this.strengthsJson,
      issuesJson: issuesJson ?? this.issuesJson,
      rewrittenSample: rewrittenSample ?? this.rewrittenSample,
      actionItemsJson: actionItemsJson ?? this.actionItemsJson,
      rawResponse: rawResponse ?? this.rawResponse,
      latencyMs: latencyMs ?? this.latencyMs,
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
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (promptVersionUsed.present) {
      map['prompt_version_used'] = Variable<int>(promptVersionUsed.value);
    }
    if (promptSnapshot.present) {
      map['prompt_snapshot'] = Variable<String>(promptSnapshot.value);
    }
    if (isLatest.present) {
      map['is_latest'] = Variable<int>(isLatest.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (overallScore.present) {
      map['overall_score'] = Variable<int>(overallScore.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (dimensionScoresJson.present) {
      map['dimension_scores_json'] = Variable<String>(
        dimensionScoresJson.value,
      );
    }
    if (strengthsJson.present) {
      map['strengths_json'] = Variable<String>(strengthsJson.value);
    }
    if (issuesJson.present) {
      map['issues_json'] = Variable<String>(issuesJson.value);
    }
    if (rewrittenSample.present) {
      map['rewritten_sample'] = Variable<String>(rewrittenSample.value);
    }
    if (actionItemsJson.present) {
      map['action_items_json'] = Variable<String>(actionItemsJson.value);
    }
    if (rawResponse.present) {
      map['raw_response'] = Variable<String>(rawResponse.value);
    }
    if (latencyMs.present) {
      map['latency_ms'] = Variable<int>(latencyMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisResultsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('promptVersionUsed: $promptVersionUsed, ')
          ..write('promptSnapshot: $promptSnapshot, ')
          ..write('isLatest: $isLatest, ')
          ..write('provider: $provider, ')
          ..write('modelName: $modelName, ')
          ..write('overallScore: $overallScore, ')
          ..write('summary: $summary, ')
          ..write('transcript: $transcript, ')
          ..write('dimensionScoresJson: $dimensionScoresJson, ')
          ..write('strengthsJson: $strengthsJson, ')
          ..write('issuesJson: $issuesJson, ')
          ..write('rewrittenSample: $rewrittenSample, ')
          ..write('actionItemsJson: $actionItemsJson, ')
          ..write('rawResponse: $rawResponse, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FollowUpMessagesTable extends FollowUpMessages
    with TableInfo<$FollowUpMessagesTable, FollowUpMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FollowUpMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES practice_sessions (id)',
    ),
  );
  static const VerificationMeta _resultIdMeta = const VerificationMeta(
    'resultId',
  );
  @override
  late final GeneratedColumn<String> resultId = GeneratedColumn<String>(
    'result_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_results (id)',
    ),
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
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    resultId,
    role,
    content,
    modelName,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'follow_up_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<FollowUpMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('result_id')) {
      context.handle(
        _resultIdMeta,
        resultId.isAcceptableOrUnknown(data['result_id']!, _resultIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resultIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FollowUpMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FollowUpMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      resultId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FollowUpMessagesTable createAlias(String alias) {
    return $FollowUpMessagesTable(attachedDatabase, alias);
  }
}

class FollowUpMessageRow extends DataClass
    implements Insertable<FollowUpMessageRow> {
  final String id;
  final String sessionId;
  final String resultId;

  /// user = 用户追问，assistant = 大模型回复。
  final String role;
  final String content;
  final String modelName;
  final int createdAt;
  const FollowUpMessageRow({
    required this.id,
    required this.sessionId,
    required this.resultId,
    required this.role,
    required this.content,
    required this.modelName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['result_id'] = Variable<String>(resultId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['model_name'] = Variable<String>(modelName);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  FollowUpMessagesCompanion toCompanion(bool nullToAbsent) {
    return FollowUpMessagesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      resultId: Value(resultId),
      role: Value(role),
      content: Value(content),
      modelName: Value(modelName),
      createdAt: Value(createdAt),
    );
  }

  factory FollowUpMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FollowUpMessageRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      resultId: serializer.fromJson<String>(json['resultId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      modelName: serializer.fromJson<String>(json['modelName']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'resultId': serializer.toJson<String>(resultId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'modelName': serializer.toJson<String>(modelName),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  FollowUpMessageRow copyWith({
    String? id,
    String? sessionId,
    String? resultId,
    String? role,
    String? content,
    String? modelName,
    int? createdAt,
  }) => FollowUpMessageRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    resultId: resultId ?? this.resultId,
    role: role ?? this.role,
    content: content ?? this.content,
    modelName: modelName ?? this.modelName,
    createdAt: createdAt ?? this.createdAt,
  );
  FollowUpMessageRow copyWithCompanion(FollowUpMessagesCompanion data) {
    return FollowUpMessageRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      resultId: data.resultId.present ? data.resultId.value : this.resultId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FollowUpMessageRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('resultId: $resultId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('modelName: $modelName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, resultId, role, content, modelName, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FollowUpMessageRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.resultId == this.resultId &&
          other.role == this.role &&
          other.content == this.content &&
          other.modelName == this.modelName &&
          other.createdAt == this.createdAt);
}

class FollowUpMessagesCompanion extends UpdateCompanion<FollowUpMessageRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> resultId;
  final Value<String> role;
  final Value<String> content;
  final Value<String> modelName;
  final Value<int> createdAt;
  final Value<int> rowid;
  const FollowUpMessagesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.resultId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.modelName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FollowUpMessagesCompanion.insert({
    required String id,
    required String sessionId,
    required String resultId,
    required String role,
    required String content,
    this.modelName = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       resultId = Value(resultId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<FollowUpMessageRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? resultId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? modelName,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (resultId != null) 'result_id': resultId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (modelName != null) 'model_name': modelName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FollowUpMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? resultId,
    Value<String>? role,
    Value<String>? content,
    Value<String>? modelName,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return FollowUpMessagesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      resultId: resultId ?? this.resultId,
      role: role ?? this.role,
      content: content ?? this.content,
      modelName: modelName ?? this.modelName,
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
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (resultId.present) {
      map['result_id'] = Variable<String>(resultId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FollowUpMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('resultId: $resultId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('modelName: $modelName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConversationTurnsTable extends ConversationTurns
    with TableInfo<$ConversationTurnsTable, ConversationTurnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationTurnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES practice_sessions (id)',
    ),
  );
  static const VerificationMeta _turnIndexMeta = const VerificationMeta(
    'turnIndex',
  );
  @override
  late final GeneratedColumn<int> turnIndex = GeneratedColumn<int>(
    'turn_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioRefMeta = const VerificationMeta(
    'audioRef',
  );
  @override
  late final GeneratedColumn<String> audioRef = GeneratedColumn<String>(
    'audio_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _turnFeedbackJsonMeta = const VerificationMeta(
    'turnFeedbackJson',
  );
  @override
  late final GeneratedColumn<String> turnFeedbackJson = GeneratedColumn<String>(
    'turn_feedback_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    turnIndex,
    role,
    transcript,
    audioRef,
    startMs,
    endMs,
    turnFeedbackJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversation_turns';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConversationTurnRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('turn_index')) {
      context.handle(
        _turnIndexMeta,
        turnIndex.isAcceptableOrUnknown(data['turn_index']!, _turnIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_turnIndexMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('audio_ref')) {
      context.handle(
        _audioRefMeta,
        audioRef.isAcceptableOrUnknown(data['audio_ref']!, _audioRefMeta),
      );
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    }
    if (data.containsKey('turn_feedback_json')) {
      context.handle(
        _turnFeedbackJsonMeta,
        turnFeedbackJson.isAcceptableOrUnknown(
          data['turn_feedback_json']!,
          _turnFeedbackJsonMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConversationTurnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConversationTurnRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      turnIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}turn_index'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      audioRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_ref'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
      turnFeedbackJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}turn_feedback_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ConversationTurnsTable createAlias(String alias) {
    return $ConversationTurnsTable(attachedDatabase, alias);
  }
}

class ConversationTurnRow extends DataClass
    implements Insertable<ConversationTurnRow> {
  final String id;
  final String sessionId;
  final int turnIndex;
  final String role;
  final String transcript;
  final String audioRef;
  final int startMs;
  final int endMs;
  final String turnFeedbackJson;
  final int createdAt;
  const ConversationTurnRow({
    required this.id,
    required this.sessionId,
    required this.turnIndex,
    required this.role,
    required this.transcript,
    required this.audioRef,
    required this.startMs,
    required this.endMs,
    required this.turnFeedbackJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['turn_index'] = Variable<int>(turnIndex);
    map['role'] = Variable<String>(role);
    map['transcript'] = Variable<String>(transcript);
    map['audio_ref'] = Variable<String>(audioRef);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    map['turn_feedback_json'] = Variable<String>(turnFeedbackJson);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ConversationTurnsCompanion toCompanion(bool nullToAbsent) {
    return ConversationTurnsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      turnIndex: Value(turnIndex),
      role: Value(role),
      transcript: Value(transcript),
      audioRef: Value(audioRef),
      startMs: Value(startMs),
      endMs: Value(endMs),
      turnFeedbackJson: Value(turnFeedbackJson),
      createdAt: Value(createdAt),
    );
  }

  factory ConversationTurnRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConversationTurnRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      turnIndex: serializer.fromJson<int>(json['turnIndex']),
      role: serializer.fromJson<String>(json['role']),
      transcript: serializer.fromJson<String>(json['transcript']),
      audioRef: serializer.fromJson<String>(json['audioRef']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
      turnFeedbackJson: serializer.fromJson<String>(json['turnFeedbackJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'turnIndex': serializer.toJson<int>(turnIndex),
      'role': serializer.toJson<String>(role),
      'transcript': serializer.toJson<String>(transcript),
      'audioRef': serializer.toJson<String>(audioRef),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
      'turnFeedbackJson': serializer.toJson<String>(turnFeedbackJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ConversationTurnRow copyWith({
    String? id,
    String? sessionId,
    int? turnIndex,
    String? role,
    String? transcript,
    String? audioRef,
    int? startMs,
    int? endMs,
    String? turnFeedbackJson,
    int? createdAt,
  }) => ConversationTurnRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    turnIndex: turnIndex ?? this.turnIndex,
    role: role ?? this.role,
    transcript: transcript ?? this.transcript,
    audioRef: audioRef ?? this.audioRef,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
    turnFeedbackJson: turnFeedbackJson ?? this.turnFeedbackJson,
    createdAt: createdAt ?? this.createdAt,
  );
  ConversationTurnRow copyWithCompanion(ConversationTurnsCompanion data) {
    return ConversationTurnRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      turnIndex: data.turnIndex.present ? data.turnIndex.value : this.turnIndex,
      role: data.role.present ? data.role.value : this.role,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      audioRef: data.audioRef.present ? data.audioRef.value : this.audioRef,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
      turnFeedbackJson: data.turnFeedbackJson.present
          ? data.turnFeedbackJson.value
          : this.turnFeedbackJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConversationTurnRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('turnIndex: $turnIndex, ')
          ..write('role: $role, ')
          ..write('transcript: $transcript, ')
          ..write('audioRef: $audioRef, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('turnFeedbackJson: $turnFeedbackJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    turnIndex,
    role,
    transcript,
    audioRef,
    startMs,
    endMs,
    turnFeedbackJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConversationTurnRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.turnIndex == this.turnIndex &&
          other.role == this.role &&
          other.transcript == this.transcript &&
          other.audioRef == this.audioRef &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs &&
          other.turnFeedbackJson == this.turnFeedbackJson &&
          other.createdAt == this.createdAt);
}

class ConversationTurnsCompanion extends UpdateCompanion<ConversationTurnRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> turnIndex;
  final Value<String> role;
  final Value<String> transcript;
  final Value<String> audioRef;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<String> turnFeedbackJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ConversationTurnsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.turnIndex = const Value.absent(),
    this.role = const Value.absent(),
    this.transcript = const Value.absent(),
    this.audioRef = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.turnFeedbackJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationTurnsCompanion.insert({
    required String id,
    required String sessionId,
    required int turnIndex,
    required String role,
    this.transcript = const Value.absent(),
    this.audioRef = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.turnFeedbackJson = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       turnIndex = Value(turnIndex),
       role = Value(role),
       createdAt = Value(createdAt);
  static Insertable<ConversationTurnRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? turnIndex,
    Expression<String>? role,
    Expression<String>? transcript,
    Expression<String>? audioRef,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<String>? turnFeedbackJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (turnIndex != null) 'turn_index': turnIndex,
      if (role != null) 'role': role,
      if (transcript != null) 'transcript': transcript,
      if (audioRef != null) 'audio_ref': audioRef,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (turnFeedbackJson != null) 'turn_feedback_json': turnFeedbackJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationTurnsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? turnIndex,
    Value<String>? role,
    Value<String>? transcript,
    Value<String>? audioRef,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<String>? turnFeedbackJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ConversationTurnsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      turnIndex: turnIndex ?? this.turnIndex,
      role: role ?? this.role,
      transcript: transcript ?? this.transcript,
      audioRef: audioRef ?? this.audioRef,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      turnFeedbackJson: turnFeedbackJson ?? this.turnFeedbackJson,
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
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (turnIndex.present) {
      map['turn_index'] = Variable<int>(turnIndex.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (audioRef.present) {
      map['audio_ref'] = Variable<String>(audioRef.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (turnFeedbackJson.present) {
      map['turn_feedback_json'] = Variable<String>(turnFeedbackJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationTurnsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('turnIndex: $turnIndex, ')
          ..write('role: $role, ')
          ..write('transcript: $transcript, ')
          ..write('audioRef: $audioRef, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('turnFeedbackJson: $turnFeedbackJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioBlobsTable extends AudioBlobs
    with TableInfo<$AudioBlobsTable, AudioBlobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioBlobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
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
  @override
  List<GeneratedColumn> get $columns => [
    key,
    mimeType,
    bytes,
    sizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_blobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioBlobRow> instance, {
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
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AudioBlobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioBlobRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AudioBlobsTable createAlias(String alias) {
    return $AudioBlobsTable(attachedDatabase, alias);
  }
}

class AudioBlobRow extends DataClass implements Insertable<AudioBlobRow> {
  final String key;
  final String mimeType;
  final Uint8List bytes;
  final int sizeBytes;
  final int createdAt;
  const AudioBlobRow({
    required this.key,
    required this.mimeType,
    required this.bytes,
    required this.sizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['mime_type'] = Variable<String>(mimeType);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AudioBlobsCompanion toCompanion(bool nullToAbsent) {
    return AudioBlobsCompanion(
      key: Value(key),
      mimeType: Value(mimeType),
      bytes: Value(bytes),
      sizeBytes: Value(sizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory AudioBlobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioBlobRow(
      key: serializer.fromJson<String>(json['key']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'mimeType': serializer.toJson<String>(mimeType),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AudioBlobRow copyWith({
    String? key,
    String? mimeType,
    Uint8List? bytes,
    int? sizeBytes,
    int? createdAt,
  }) => AudioBlobRow(
    key: key ?? this.key,
    mimeType: mimeType ?? this.mimeType,
    bytes: bytes ?? this.bytes,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  AudioBlobRow copyWithCompanion(AudioBlobsCompanion data) {
    return AudioBlobRow(
      key: data.key.present ? data.key.value : this.key,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioBlobRow(')
          ..write('key: $key, ')
          ..write('mimeType: $mimeType, ')
          ..write('bytes: $bytes, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    key,
    mimeType,
    $driftBlobEquality.hash(bytes),
    sizeBytes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioBlobRow &&
          other.key == this.key &&
          other.mimeType == this.mimeType &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt);
}

class AudioBlobsCompanion extends UpdateCompanion<AudioBlobRow> {
  final Value<String> key;
  final Value<String> mimeType;
  final Value<Uint8List> bytes;
  final Value<int> sizeBytes;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AudioBlobsCompanion({
    this.key = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.bytes = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioBlobsCompanion.insert({
    required String key,
    this.mimeType = const Value.absent(),
    required Uint8List bytes,
    this.sizeBytes = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       bytes = Value(bytes),
       createdAt = Value(createdAt);
  static Insertable<AudioBlobRow> custom({
    Expression<String>? key,
    Expression<String>? mimeType,
    Expression<Uint8List>? bytes,
    Expression<int>? sizeBytes,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (mimeType != null) 'mime_type': mimeType,
      if (bytes != null) 'bytes': bytes,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioBlobsCompanion copyWith({
    Value<String>? key,
    Value<String>? mimeType,
    Value<Uint8List>? bytes,
    Value<int>? sizeBytes,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AudioBlobsCompanion(
      key: key ?? this.key,
      mimeType: mimeType ?? this.mimeType,
      bytes: bytes ?? this.bytes,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioBlobsCompanion(')
          ..write('key: $key, ')
          ..write('mimeType: $mimeType, ')
          ..write('bytes: $bytes, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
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
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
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
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String valueJson;
  final int updatedAt;
  const AppSettingRow({
    required this.key,
    required this.valueJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? valueJson, int? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        valueJson: valueJson ?? this.valueJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String valueJson,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ScenariosTable scenarios = $ScenariosTable(this);
  late final $ScenarioPromptRevisionsTable scenarioPromptRevisions =
      $ScenarioPromptRevisionsTable(this);
  late final $PracticeSessionsTable practiceSessions = $PracticeSessionsTable(
    this,
  );
  late final $AnalysisResultsTable analysisResults = $AnalysisResultsTable(
    this,
  );
  late final $FollowUpMessagesTable followUpMessages = $FollowUpMessagesTable(
    this,
  );
  late final $ConversationTurnsTable conversationTurns =
      $ConversationTurnsTable(this);
  late final $AudioBlobsTable audioBlobs = $AudioBlobsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    scenarios,
    scenarioPromptRevisions,
    practiceSessions,
    analysisResults,
    followUpMessages,
    conversationTurns,
    audioBlobs,
    appSettings,
  ];
}

typedef $$ScenariosTableCreateCompanionBuilder = ScenariosCompanion Function({
  required String id,
  required String code,
  required String name,
  Value<String> description,
  Value<String> iconKey,
  Value<String> accentColor,
  Value<String> rubricJson,
  required String promptTemplate,
  Value<String> defaultPromptTemplate,
  Value<String> realtimeSystemPrompt,
  Value<int> promptVersion,
  Value<String> samplePromptsJson,
  Value<int> isPreset,
  Value<int> isArchived,
  Value<int> sortOrder,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$ScenariosTableUpdateCompanionBuilder = ScenariosCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<String> description,
  Value<String> iconKey,
  Value<String> accentColor,
  Value<String> rubricJson,
  Value<String> promptTemplate,
  Value<String> defaultPromptTemplate,
  Value<String> realtimeSystemPrompt,
  Value<int> promptVersion,
  Value<String> samplePromptsJson,
  Value<int> isPreset,
  Value<int> isArchived,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$ScenariosTableReferences
    extends BaseReferences<_$AppDatabase, $ScenariosTable, ScenarioRow> {
  $$ScenariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $ScenarioPromptRevisionsTable,
    List<PromptRevisionRow>
  >
  _scenarioPromptRevisionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scenarioPromptRevisions,
        aliasName: 'scenarios__id__scenario_prompt_revisions__scenario_id',
      );

  $$ScenarioPromptRevisionsTableProcessedTableManager
  get scenarioPromptRevisionsRefs {
    final manager = $$ScenarioPromptRevisionsTableTableManager(
      $_db,
      $_db.scenarioPromptRevisions,
    ).filter((f) => f.scenarioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scenarioPromptRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PracticeSessionsTable, List<PracticeSessionRow>>
  _practiceSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.practiceSessions,
    aliasName: 'scenarios__id__practice_sessions__scenario_id',
  );

  $$PracticeSessionsTableProcessedTableManager get practiceSessionsRefs {
    final manager = $$PracticeSessionsTableTableManager(
      $_db,
      $_db.practiceSessions,
    ).filter((f) => f.scenarioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _practiceSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ScenariosTableFilterComposer
    extends Composer<_$AppDatabase, $ScenariosTable> {
  $$ScenariosTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentColor => $composableBuilder(
    column: $table.accentColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultPromptTemplate => $composableBuilder(
    column: $table.defaultPromptTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realtimeSystemPrompt => $composableBuilder(
    column: $table.realtimeSystemPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get promptVersion => $composableBuilder(
    column: $table.promptVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get samplePromptsJson => $composableBuilder(
    column: $table.samplePromptsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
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

  Expression<bool> scenarioPromptRevisionsRefs(
    Expression<bool> Function($$ScenarioPromptRevisionsTableFilterComposer f) f,
  ) {
    final $$ScenarioPromptRevisionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scenarioPromptRevisions,
          getReferencedColumn: (t) => t.scenarioId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScenarioPromptRevisionsTableFilterComposer(
                $db: $db,
                $table: $db.scenarioPromptRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> practiceSessionsRefs(
    Expression<bool> Function($$PracticeSessionsTableFilterComposer f) f,
  ) {
    final $$PracticeSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.scenarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableFilterComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ScenariosTableOrderingComposer
    extends Composer<_$AppDatabase, $ScenariosTable> {
  $$ScenariosTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentColor => $composableBuilder(
    column: $table.accentColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultPromptTemplate => $composableBuilder(
    column: $table.defaultPromptTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realtimeSystemPrompt => $composableBuilder(
    column: $table.realtimeSystemPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get promptVersion => $composableBuilder(
    column: $table.promptVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get samplePromptsJson => $composableBuilder(
    column: $table.samplePromptsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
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
}

class $$ScenariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScenariosTable> {
  $$ScenariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get accentColor => $composableBuilder(
    column: $table.accentColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultPromptTemplate => $composableBuilder(
    column: $table.defaultPromptTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get realtimeSystemPrompt => $composableBuilder(
    column: $table.realtimeSystemPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get promptVersion => $composableBuilder(
    column: $table.promptVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get samplePromptsJson => $composableBuilder(
    column: $table.samplePromptsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isPreset =>
      $composableBuilder(column: $table.isPreset, builder: (column) => column);

  GeneratedColumn<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> scenarioPromptRevisionsRefs<T extends Object>(
    Expression<T> Function($$ScenarioPromptRevisionsTableAnnotationComposer a)
    f,
  ) {
    final $$ScenarioPromptRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scenarioPromptRevisions,
          getReferencedColumn: (t) => t.scenarioId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScenarioPromptRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scenarioPromptRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> practiceSessionsRefs<T extends Object>(
    Expression<T> Function($$PracticeSessionsTableAnnotationComposer a) f,
  ) {
    final $$PracticeSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.scenarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ScenariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScenariosTable,
          ScenarioRow,
          $$ScenariosTableFilterComposer,
          $$ScenariosTableOrderingComposer,
          $$ScenariosTableAnnotationComposer,
          $$ScenariosTableCreateCompanionBuilder,
          $$ScenariosTableUpdateCompanionBuilder,
          (ScenarioRow, $$ScenariosTableReferences),
          ScenarioRow,
          PrefetchHooks Function({
            bool scenarioPromptRevisionsRefs,
            bool practiceSessionsRefs,
          })
        > {
  $$ScenariosTableTableManager(_$AppDatabase db, $ScenariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScenariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScenariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScenariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> accentColor = const Value.absent(),
                Value<String> rubricJson = const Value.absent(),
                Value<String> promptTemplate = const Value.absent(),
                Value<String> defaultPromptTemplate = const Value.absent(),
                Value<String> realtimeSystemPrompt = const Value.absent(),
                Value<int> promptVersion = const Value.absent(),
                Value<String> samplePromptsJson = const Value.absent(),
                Value<int> isPreset = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScenariosCompanion(
                id: id,
                code: code,
                name: name,
                description: description,
                iconKey: iconKey,
                accentColor: accentColor,
                rubricJson: rubricJson,
                promptTemplate: promptTemplate,
                defaultPromptTemplate: defaultPromptTemplate,
                realtimeSystemPrompt: realtimeSystemPrompt,
                promptVersion: promptVersion,
                samplePromptsJson: samplePromptsJson,
                isPreset: isPreset,
                isArchived: isArchived,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                Value<String> description = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> accentColor = const Value.absent(),
                Value<String> rubricJson = const Value.absent(),
                required String promptTemplate,
                Value<String> defaultPromptTemplate = const Value.absent(),
                Value<String> realtimeSystemPrompt = const Value.absent(),
                Value<int> promptVersion = const Value.absent(),
                Value<String> samplePromptsJson = const Value.absent(),
                Value<int> isPreset = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ScenariosCompanion.insert(
                id: id,
                code: code,
                name: name,
                description: description,
                iconKey: iconKey,
                accentColor: accentColor,
                rubricJson: rubricJson,
                promptTemplate: promptTemplate,
                defaultPromptTemplate: defaultPromptTemplate,
                realtimeSystemPrompt: realtimeSystemPrompt,
                promptVersion: promptVersion,
                samplePromptsJson: samplePromptsJson,
                isPreset: isPreset,
                isArchived: isArchived,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScenariosTable, ScenarioRow>(table),
                  $$ScenariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scenarioPromptRevisionsRefs = false,
                practiceSessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scenarioPromptRevisionsRefs) db.scenarioPromptRevisions,
                    if (practiceSessionsRefs) db.practiceSessions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scenarioPromptRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ScenarioRow,
                          $ScenariosTable,
                          PromptRevisionRow,
                          $ScenarioPromptRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ScenariosTableReferences
                              ._scenarioPromptRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScenariosTableReferences(
                                db,
                                table,
                                p0,
                              ).scenarioPromptRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'scenario_id',
                          typedResults: items,
                        ),
                      if (practiceSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ScenarioRow,
                          $ScenariosTable,
                          PracticeSessionRow,
                          $PracticeSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ScenariosTableReferences
                              ._practiceSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScenariosTableReferences(
                                db,
                                table,
                                p0,
                              ).practiceSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'scenario_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ScenariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScenariosTable,
      ScenarioRow,
      $$ScenariosTableFilterComposer,
      $$ScenariosTableOrderingComposer,
      $$ScenariosTableAnnotationComposer,
      $$ScenariosTableCreateCompanionBuilder,
      $$ScenariosTableUpdateCompanionBuilder,
      (ScenarioRow, $$ScenariosTableReferences),
      ScenarioRow,
      PrefetchHooks Function({
        bool scenarioPromptRevisionsRefs,
        bool practiceSessionsRefs,
      })
    >;
typedef $$ScenarioPromptRevisionsTableCreateCompanionBuilder =
    ScenarioPromptRevisionsCompanion Function({
      required String id,
      required String scenarioId,
      required int version,
      required String promptTemplate,
      required String rubricJson,
      Value<String> changeNote,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ScenarioPromptRevisionsTableUpdateCompanionBuilder =
    ScenarioPromptRevisionsCompanion Function({
      Value<String> id,
      Value<String> scenarioId,
      Value<int> version,
      Value<String> promptTemplate,
      Value<String> rubricJson,
      Value<String> changeNote,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$ScenarioPromptRevisionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScenarioPromptRevisionsTable,
          PromptRevisionRow
        > {
  $$ScenarioPromptRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScenariosTable _scenarioIdTable(_$AppDatabase db) => db.scenarios
      .createAlias('scenario_prompt_revisions__scenario_id__scenarios__id');

  $$ScenariosTableProcessedTableManager get scenarioId {
    final $_column = $_itemColumn<String>('scenario_id')!;

    final manager = $$ScenariosTableTableManager(
      $_db,
      $_db.scenarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scenarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScenarioPromptRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $ScenarioPromptRevisionsTable> {
  $$ScenarioPromptRevisionsTableFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeNote => $composableBuilder(
    column: $table.changeNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ScenariosTableFilterComposer get scenarioId {
    final $$ScenariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scenarioId,
      referencedTable: $db.scenarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenariosTableFilterComposer(
            $db: $db,
            $table: $db.scenarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScenarioPromptRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScenarioPromptRevisionsTable> {
  $$ScenarioPromptRevisionsTableOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeNote => $composableBuilder(
    column: $table.changeNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScenariosTableOrderingComposer get scenarioId {
    final $$ScenariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scenarioId,
      referencedTable: $db.scenarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenariosTableOrderingComposer(
            $db: $db,
            $table: $db.scenarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScenarioPromptRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScenarioPromptRevisionsTable> {
  $$ScenarioPromptRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get changeNote => $composableBuilder(
    column: $table.changeNote,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ScenariosTableAnnotationComposer get scenarioId {
    final $$ScenariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scenarioId,
      referencedTable: $db.scenarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenariosTableAnnotationComposer(
            $db: $db,
            $table: $db.scenarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScenarioPromptRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScenarioPromptRevisionsTable,
          PromptRevisionRow,
          $$ScenarioPromptRevisionsTableFilterComposer,
          $$ScenarioPromptRevisionsTableOrderingComposer,
          $$ScenarioPromptRevisionsTableAnnotationComposer,
          $$ScenarioPromptRevisionsTableCreateCompanionBuilder,
          $$ScenarioPromptRevisionsTableUpdateCompanionBuilder,
          (PromptRevisionRow, $$ScenarioPromptRevisionsTableReferences),
          PromptRevisionRow,
          PrefetchHooks Function({bool scenarioId})
        > {
  $$ScenarioPromptRevisionsTableTableManager(
    _$AppDatabase db,
    $ScenarioPromptRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScenarioPromptRevisionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScenarioPromptRevisionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScenarioPromptRevisionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scenarioId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> promptTemplate = const Value.absent(),
                Value<String> rubricJson = const Value.absent(),
                Value<String> changeNote = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScenarioPromptRevisionsCompanion(
                id: id,
                scenarioId: scenarioId,
                version: version,
                promptTemplate: promptTemplate,
                rubricJson: rubricJson,
                changeNote: changeNote,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scenarioId,
                required int version,
                required String promptTemplate,
                required String rubricJson,
                Value<String> changeNote = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ScenarioPromptRevisionsCompanion.insert(
                id: id,
                scenarioId: scenarioId,
                version: version,
                promptTemplate: promptTemplate,
                rubricJson: rubricJson,
                changeNote: changeNote,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScenarioPromptRevisionsTable, PromptRevisionRow>(
                    table,
                  ),
                  $$ScenarioPromptRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scenarioId = false}) {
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
                    if (scenarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.scenarioId,
                        referencedTable:
                            $$ScenarioPromptRevisionsTableReferences
                                ._scenarioIdTable(db),
                        referencedColumn:
                            $$ScenarioPromptRevisionsTableReferences
                                ._scenarioIdTable(db)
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

typedef $$ScenarioPromptRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScenarioPromptRevisionsTable,
      PromptRevisionRow,
      $$ScenarioPromptRevisionsTableFilterComposer,
      $$ScenarioPromptRevisionsTableOrderingComposer,
      $$ScenarioPromptRevisionsTableAnnotationComposer,
      $$ScenarioPromptRevisionsTableCreateCompanionBuilder,
      $$ScenarioPromptRevisionsTableUpdateCompanionBuilder,
      (PromptRevisionRow, $$ScenarioPromptRevisionsTableReferences),
      PromptRevisionRow,
      PrefetchHooks Function({bool scenarioId})
    >;
typedef $$PracticeSessionsTableCreateCompanionBuilder =
    PracticeSessionsCompanion Function({
      required String id,
      required String scenarioId,
      Value<String> sessionMode,
      Value<String> purpose,
      required String sourceType,
      Value<String> status,
      Value<String> title,
      Value<String> promptUsed,
      Value<String> customNote,
      Value<String> audioRef,
      Value<String> audioMime,
      Value<int> durationMs,
      Value<int> fileSizeBytes,
      Value<String> errorMessage,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$PracticeSessionsTableUpdateCompanionBuilder =
    PracticeSessionsCompanion Function({
      Value<String> id,
      Value<String> scenarioId,
      Value<String> sessionMode,
      Value<String> purpose,
      Value<String> sourceType,
      Value<String> status,
      Value<String> title,
      Value<String> promptUsed,
      Value<String> customNote,
      Value<String> audioRef,
      Value<String> audioMime,
      Value<int> durationMs,
      Value<int> fileSizeBytes,
      Value<String> errorMessage,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$PracticeSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PracticeSessionsTable,
          PracticeSessionRow
        > {
  $$PracticeSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScenariosTable _scenarioIdTable(_$AppDatabase db) =>
      db.scenarios.createAlias('practice_sessions__scenario_id__scenarios__id');

  $$ScenariosTableProcessedTableManager get scenarioId {
    final $_column = $_itemColumn<String>('scenario_id')!;

    final manager = $$ScenariosTableTableManager(
      $_db,
      $_db.scenarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scenarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AnalysisResultsTable, List<AnalysisResultRow>>
  _analysisResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisResults,
    aliasName: 'practice_sessions__id__analysis_results__session_id',
  );

  $$AnalysisResultsTableProcessedTableManager get analysisResultsRefs {
    final manager = $$AnalysisResultsTableTableManager(
      $_db,
      $_db.analysisResults,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _analysisResultsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FollowUpMessagesTable, List<FollowUpMessageRow>>
  _followUpMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.followUpMessages,
    aliasName: 'practice_sessions__id__follow_up_messages__session_id',
  );

  $$FollowUpMessagesTableProcessedTableManager get followUpMessagesRefs {
    final manager = $$FollowUpMessagesTableTableManager(
      $_db,
      $_db.followUpMessages,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _followUpMessagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConversationTurnsTable, List<ConversationTurnRow>>
  _conversationTurnsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.conversationTurns,
        aliasName: 'practice_sessions__id__conversation_turns__session_id',
      );

  $$ConversationTurnsTableProcessedTableManager get conversationTurnsRefs {
    final manager = $$ConversationTurnsTableTableManager(
      $_db,
      $_db.conversationTurns,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _conversationTurnsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PracticeSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableFilterComposer({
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

  ColumnFilters<String> get sessionMode => $composableBuilder(
    column: $table.sessionMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptUsed => $composableBuilder(
    column: $table.promptUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customNote => $composableBuilder(
    column: $table.customNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioMime => $composableBuilder(
    column: $table.audioMime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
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

  $$ScenariosTableFilterComposer get scenarioId {
    final $$ScenariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scenarioId,
      referencedTable: $db.scenarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenariosTableFilterComposer(
            $db: $db,
            $table: $db.scenarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> analysisResultsRefs(
    Expression<bool> Function($$AnalysisResultsTableFilterComposer f) f,
  ) {
    final $$AnalysisResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableFilterComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> followUpMessagesRefs(
    Expression<bool> Function($$FollowUpMessagesTableFilterComposer f) f,
  ) {
    final $$FollowUpMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.followUpMessages,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FollowUpMessagesTableFilterComposer(
            $db: $db,
            $table: $db.followUpMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> conversationTurnsRefs(
    Expression<bool> Function($$ConversationTurnsTableFilterComposer f) f,
  ) {
    final $$ConversationTurnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conversationTurns,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationTurnsTableFilterComposer(
            $db: $db,
            $table: $db.conversationTurns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PracticeSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionMode => $composableBuilder(
    column: $table.sessionMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptUsed => $composableBuilder(
    column: $table.promptUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customNote => $composableBuilder(
    column: $table.customNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioMime => $composableBuilder(
    column: $table.audioMime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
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

  $$ScenariosTableOrderingComposer get scenarioId {
    final $$ScenariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scenarioId,
      referencedTable: $db.scenarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenariosTableOrderingComposer(
            $db: $db,
            $table: $db.scenarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PracticeSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionMode => $composableBuilder(
    column: $table.sessionMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get promptUsed => $composableBuilder(
    column: $table.promptUsed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customNote => $composableBuilder(
    column: $table.customNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioRef =>
      $composableBuilder(column: $table.audioRef, builder: (column) => column);

  GeneratedColumn<String> get audioMime =>
      $composableBuilder(column: $table.audioMime, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ScenariosTableAnnotationComposer get scenarioId {
    final $$ScenariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scenarioId,
      referencedTable: $db.scenarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenariosTableAnnotationComposer(
            $db: $db,
            $table: $db.scenarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> analysisResultsRefs<T extends Object>(
    Expression<T> Function($$AnalysisResultsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> followUpMessagesRefs<T extends Object>(
    Expression<T> Function($$FollowUpMessagesTableAnnotationComposer a) f,
  ) {
    final $$FollowUpMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.followUpMessages,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FollowUpMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.followUpMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> conversationTurnsRefs<T extends Object>(
    Expression<T> Function($$ConversationTurnsTableAnnotationComposer a) f,
  ) {
    final $$ConversationTurnsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.conversationTurns,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConversationTurnsTableAnnotationComposer(
                $db: $db,
                $table: $db.conversationTurns,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PracticeSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PracticeSessionsTable,
          PracticeSessionRow,
          $$PracticeSessionsTableFilterComposer,
          $$PracticeSessionsTableOrderingComposer,
          $$PracticeSessionsTableAnnotationComposer,
          $$PracticeSessionsTableCreateCompanionBuilder,
          $$PracticeSessionsTableUpdateCompanionBuilder,
          (PracticeSessionRow, $$PracticeSessionsTableReferences),
          PracticeSessionRow,
          PrefetchHooks Function({
            bool scenarioId,
            bool analysisResultsRefs,
            bool followUpMessagesRefs,
            bool conversationTurnsRefs,
          })
        > {
  $$PracticeSessionsTableTableManager(
    _$AppDatabase db,
    $PracticeSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scenarioId = const Value.absent(),
                Value<String> sessionMode = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> promptUsed = const Value.absent(),
                Value<String> customNote = const Value.absent(),
                Value<String> audioRef = const Value.absent(),
                Value<String> audioMime = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> errorMessage = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PracticeSessionsCompanion(
                id: id,
                scenarioId: scenarioId,
                sessionMode: sessionMode,
                purpose: purpose,
                sourceType: sourceType,
                status: status,
                title: title,
                promptUsed: promptUsed,
                customNote: customNote,
                audioRef: audioRef,
                audioMime: audioMime,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scenarioId,
                Value<String> sessionMode = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                required String sourceType,
                Value<String> status = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> promptUsed = const Value.absent(),
                Value<String> customNote = const Value.absent(),
                Value<String> audioRef = const Value.absent(),
                Value<String> audioMime = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> errorMessage = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PracticeSessionsCompanion.insert(
                id: id,
                scenarioId: scenarioId,
                sessionMode: sessionMode,
                purpose: purpose,
                sourceType: sourceType,
                status: status,
                title: title,
                promptUsed: promptUsed,
                customNote: customNote,
                audioRef: audioRef,
                audioMime: audioMime,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PracticeSessionsTable, PracticeSessionRow>(
                    table,
                  ),
                  $$PracticeSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scenarioId = false,
                analysisResultsRefs = false,
                followUpMessagesRefs = false,
                conversationTurnsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (analysisResultsRefs) db.analysisResults,
                    if (followUpMessagesRefs) db.followUpMessages,
                    if (conversationTurnsRefs) db.conversationTurns,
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
                        if (scenarioId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.scenarioId,
                            referencedTable: $$PracticeSessionsTableReferences
                                ._scenarioIdTable(db),
                            referencedColumn: $$PracticeSessionsTableReferences
                                ._scenarioIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (analysisResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          PracticeSessionRow,
                          $PracticeSessionsTable,
                          AnalysisResultRow,
                          $AnalysisResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PracticeSessionsTableReferences
                              ._analysisResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PracticeSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (followUpMessagesRefs)
                        await $_getPrefetchedDataByColumns<
                          PracticeSessionRow,
                          $PracticeSessionsTable,
                          FollowUpMessageRow,
                          $FollowUpMessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PracticeSessionsTableReferences
                              ._followUpMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PracticeSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).followUpMessagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (conversationTurnsRefs)
                        await $_getPrefetchedDataByColumns<
                          PracticeSessionRow,
                          $PracticeSessionsTable,
                          ConversationTurnRow,
                          $ConversationTurnsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PracticeSessionsTableReferences
                              ._conversationTurnsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PracticeSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).conversationTurnsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PracticeSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PracticeSessionsTable,
      PracticeSessionRow,
      $$PracticeSessionsTableFilterComposer,
      $$PracticeSessionsTableOrderingComposer,
      $$PracticeSessionsTableAnnotationComposer,
      $$PracticeSessionsTableCreateCompanionBuilder,
      $$PracticeSessionsTableUpdateCompanionBuilder,
      (PracticeSessionRow, $$PracticeSessionsTableReferences),
      PracticeSessionRow,
      PrefetchHooks Function({
        bool scenarioId,
        bool analysisResultsRefs,
        bool followUpMessagesRefs,
        bool conversationTurnsRefs,
      })
    >;
typedef $$AnalysisResultsTableCreateCompanionBuilder =
    AnalysisResultsCompanion Function({
      required String id,
      required String sessionId,
      Value<int> promptVersionUsed,
      Value<String> promptSnapshot,
      Value<int> isLatest,
      Value<String> provider,
      Value<String> modelName,
      Value<int> overallScore,
      Value<String> summary,
      Value<String> transcript,
      Value<String> dimensionScoresJson,
      Value<String> strengthsJson,
      Value<String> issuesJson,
      Value<String> rewrittenSample,
      Value<String> actionItemsJson,
      Value<String> rawResponse,
      Value<int> latencyMs,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$AnalysisResultsTableUpdateCompanionBuilder =
    AnalysisResultsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> promptVersionUsed,
      Value<String> promptSnapshot,
      Value<int> isLatest,
      Value<String> provider,
      Value<String> modelName,
      Value<int> overallScore,
      Value<String> summary,
      Value<String> transcript,
      Value<String> dimensionScoresJson,
      Value<String> strengthsJson,
      Value<String> issuesJson,
      Value<String> rewrittenSample,
      Value<String> actionItemsJson,
      Value<String> rawResponse,
      Value<int> latencyMs,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$AnalysisResultsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AnalysisResultsTable,
          AnalysisResultRow
        > {
  $$AnalysisResultsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PracticeSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .practiceSessions
      .createAlias('analysis_results__session_id__practice_sessions__id');

  $$PracticeSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$PracticeSessionsTableTableManager(
      $_db,
      $_db.practiceSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FollowUpMessagesTable, List<FollowUpMessageRow>>
  _followUpMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.followUpMessages,
    aliasName: 'analysis_results__id__follow_up_messages__result_id',
  );

  $$FollowUpMessagesTableProcessedTableManager get followUpMessagesRefs {
    final manager = $$FollowUpMessagesTableTableManager(
      $_db,
      $_db.followUpMessages,
    ).filter((f) => f.resultId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _followUpMessagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AnalysisResultsTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTable> {
  $$AnalysisResultsTableFilterComposer({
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

  ColumnFilters<int> get promptVersionUsed => $composableBuilder(
    column: $table.promptVersionUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptSnapshot => $composableBuilder(
    column: $table.promptSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isLatest => $composableBuilder(
    column: $table.isLatest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get overallScore => $composableBuilder(
    column: $table.overallScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimensionScoresJson => $composableBuilder(
    column: $table.dimensionScoresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strengthsJson => $composableBuilder(
    column: $table.strengthsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issuesJson => $composableBuilder(
    column: $table.issuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewrittenSample => $composableBuilder(
    column: $table.rewrittenSample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionItemsJson => $composableBuilder(
    column: $table.actionItemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawResponse => $composableBuilder(
    column: $table.rawResponse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PracticeSessionsTableFilterComposer get sessionId {
    final $$PracticeSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableFilterComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> followUpMessagesRefs(
    Expression<bool> Function($$FollowUpMessagesTableFilterComposer f) f,
  ) {
    final $$FollowUpMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.followUpMessages,
      getReferencedColumn: (t) => t.resultId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FollowUpMessagesTableFilterComposer(
            $db: $db,
            $table: $db.followUpMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnalysisResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTable> {
  $$AnalysisResultsTableOrderingComposer({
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

  ColumnOrderings<int> get promptVersionUsed => $composableBuilder(
    column: $table.promptVersionUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptSnapshot => $composableBuilder(
    column: $table.promptSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isLatest => $composableBuilder(
    column: $table.isLatest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get overallScore => $composableBuilder(
    column: $table.overallScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimensionScoresJson => $composableBuilder(
    column: $table.dimensionScoresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strengthsJson => $composableBuilder(
    column: $table.strengthsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issuesJson => $composableBuilder(
    column: $table.issuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewrittenSample => $composableBuilder(
    column: $table.rewrittenSample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionItemsJson => $composableBuilder(
    column: $table.actionItemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawResponse => $composableBuilder(
    column: $table.rawResponse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PracticeSessionsTableOrderingComposer get sessionId {
    final $$PracticeSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTable> {
  $$AnalysisResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get promptVersionUsed => $composableBuilder(
    column: $table.promptVersionUsed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get promptSnapshot => $composableBuilder(
    column: $table.promptSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isLatest =>
      $composableBuilder(column: $table.isLatest, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  GeneratedColumn<int> get overallScore => $composableBuilder(
    column: $table.overallScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dimensionScoresJson => $composableBuilder(
    column: $table.dimensionScoresJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get strengthsJson => $composableBuilder(
    column: $table.strengthsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get issuesJson => $composableBuilder(
    column: $table.issuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rewrittenSample => $composableBuilder(
    column: $table.rewrittenSample,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actionItemsJson => $composableBuilder(
    column: $table.actionItemsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawResponse => $composableBuilder(
    column: $table.rawResponse,
    builder: (column) => column,
  );

  GeneratedColumn<int> get latencyMs =>
      $composableBuilder(column: $table.latencyMs, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PracticeSessionsTableAnnotationComposer get sessionId {
    final $$PracticeSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> followUpMessagesRefs<T extends Object>(
    Expression<T> Function($$FollowUpMessagesTableAnnotationComposer a) f,
  ) {
    final $$FollowUpMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.followUpMessages,
      getReferencedColumn: (t) => t.resultId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FollowUpMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.followUpMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnalysisResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisResultsTable,
          AnalysisResultRow,
          $$AnalysisResultsTableFilterComposer,
          $$AnalysisResultsTableOrderingComposer,
          $$AnalysisResultsTableAnnotationComposer,
          $$AnalysisResultsTableCreateCompanionBuilder,
          $$AnalysisResultsTableUpdateCompanionBuilder,
          (AnalysisResultRow, $$AnalysisResultsTableReferences),
          AnalysisResultRow,
          PrefetchHooks Function({bool sessionId, bool followUpMessagesRefs})
        > {
  $$AnalysisResultsTableTableManager(
    _$AppDatabase db,
    $AnalysisResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysisResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> promptVersionUsed = const Value.absent(),
                Value<String> promptSnapshot = const Value.absent(),
                Value<int> isLatest = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<int> overallScore = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String> dimensionScoresJson = const Value.absent(),
                Value<String> strengthsJson = const Value.absent(),
                Value<String> issuesJson = const Value.absent(),
                Value<String> rewrittenSample = const Value.absent(),
                Value<String> actionItemsJson = const Value.absent(),
                Value<String> rawResponse = const Value.absent(),
                Value<int> latencyMs = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnalysisResultsCompanion(
                id: id,
                sessionId: sessionId,
                promptVersionUsed: promptVersionUsed,
                promptSnapshot: promptSnapshot,
                isLatest: isLatest,
                provider: provider,
                modelName: modelName,
                overallScore: overallScore,
                summary: summary,
                transcript: transcript,
                dimensionScoresJson: dimensionScoresJson,
                strengthsJson: strengthsJson,
                issuesJson: issuesJson,
                rewrittenSample: rewrittenSample,
                actionItemsJson: actionItemsJson,
                rawResponse: rawResponse,
                latencyMs: latencyMs,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                Value<int> promptVersionUsed = const Value.absent(),
                Value<String> promptSnapshot = const Value.absent(),
                Value<int> isLatest = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<int> overallScore = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String> dimensionScoresJson = const Value.absent(),
                Value<String> strengthsJson = const Value.absent(),
                Value<String> issuesJson = const Value.absent(),
                Value<String> rewrittenSample = const Value.absent(),
                Value<String> actionItemsJson = const Value.absent(),
                Value<String> rawResponse = const Value.absent(),
                Value<int> latencyMs = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AnalysisResultsCompanion.insert(
                id: id,
                sessionId: sessionId,
                promptVersionUsed: promptVersionUsed,
                promptSnapshot: promptSnapshot,
                isLatest: isLatest,
                provider: provider,
                modelName: modelName,
                overallScore: overallScore,
                summary: summary,
                transcript: transcript,
                dimensionScoresJson: dimensionScoresJson,
                strengthsJson: strengthsJson,
                issuesJson: issuesJson,
                rewrittenSample: rewrittenSample,
                actionItemsJson: actionItemsJson,
                rawResponse: rawResponse,
                latencyMs: latencyMs,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalysisResultsTable, AnalysisResultRow>(table),
                  $$AnalysisResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionId = false, followUpMessagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (followUpMessagesRefs) db.followUpMessages,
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
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$AnalysisResultsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$AnalysisResultsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (followUpMessagesRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisResultRow,
                          $AnalysisResultsTable,
                          FollowUpMessageRow,
                          $FollowUpMessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisResultsTableReferences
                              ._followUpMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisResultsTableReferences(
                                db,
                                table,
                                p0,
                              ).followUpMessagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'result_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AnalysisResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisResultsTable,
      AnalysisResultRow,
      $$AnalysisResultsTableFilterComposer,
      $$AnalysisResultsTableOrderingComposer,
      $$AnalysisResultsTableAnnotationComposer,
      $$AnalysisResultsTableCreateCompanionBuilder,
      $$AnalysisResultsTableUpdateCompanionBuilder,
      (AnalysisResultRow, $$AnalysisResultsTableReferences),
      AnalysisResultRow,
      PrefetchHooks Function({bool sessionId, bool followUpMessagesRefs})
    >;
typedef $$FollowUpMessagesTableCreateCompanionBuilder =
    FollowUpMessagesCompanion Function({
      required String id,
      required String sessionId,
      required String resultId,
      required String role,
      required String content,
      Value<String> modelName,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$FollowUpMessagesTableUpdateCompanionBuilder =
    FollowUpMessagesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> resultId,
      Value<String> role,
      Value<String> content,
      Value<String> modelName,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$FollowUpMessagesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FollowUpMessagesTable,
          FollowUpMessageRow
        > {
  $$FollowUpMessagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PracticeSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .practiceSessions
      .createAlias('follow_up_messages__session_id__practice_sessions__id');

  $$PracticeSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$PracticeSessionsTableTableManager(
      $_db,
      $_db.practiceSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AnalysisResultsTable _resultIdTable(_$AppDatabase db) => db
      .analysisResults
      .createAlias('follow_up_messages__result_id__analysis_results__id');

  $$AnalysisResultsTableProcessedTableManager get resultId {
    final $_column = $_itemColumn<String>('result_id')!;

    final manager = $$AnalysisResultsTableTableManager(
      $_db,
      $_db.analysisResults,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resultIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FollowUpMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $FollowUpMessagesTable> {
  $$FollowUpMessagesTableFilterComposer({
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

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PracticeSessionsTableFilterComposer get sessionId {
    final $$PracticeSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableFilterComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnalysisResultsTableFilterComposer get resultId {
    final $$AnalysisResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resultId,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableFilterComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FollowUpMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $FollowUpMessagesTable> {
  $$FollowUpMessagesTableOrderingComposer({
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

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PracticeSessionsTableOrderingComposer get sessionId {
    final $$PracticeSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnalysisResultsTableOrderingComposer get resultId {
    final $$AnalysisResultsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resultId,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableOrderingComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FollowUpMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FollowUpMessagesTable> {
  $$FollowUpMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PracticeSessionsTableAnnotationComposer get sessionId {
    final $$PracticeSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnalysisResultsTableAnnotationComposer get resultId {
    final $$AnalysisResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resultId,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FollowUpMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FollowUpMessagesTable,
          FollowUpMessageRow,
          $$FollowUpMessagesTableFilterComposer,
          $$FollowUpMessagesTableOrderingComposer,
          $$FollowUpMessagesTableAnnotationComposer,
          $$FollowUpMessagesTableCreateCompanionBuilder,
          $$FollowUpMessagesTableUpdateCompanionBuilder,
          (FollowUpMessageRow, $$FollowUpMessagesTableReferences),
          FollowUpMessageRow,
          PrefetchHooks Function({bool sessionId, bool resultId})
        > {
  $$FollowUpMessagesTableTableManager(
    _$AppDatabase db,
    $FollowUpMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FollowUpMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FollowUpMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FollowUpMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> resultId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FollowUpMessagesCompanion(
                id: id,
                sessionId: sessionId,
                resultId: resultId,
                role: role,
                content: content,
                modelName: modelName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String resultId,
                required String role,
                required String content,
                Value<String> modelName = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FollowUpMessagesCompanion.insert(
                id: id,
                sessionId: sessionId,
                resultId: resultId,
                role: role,
                content: content,
                modelName: modelName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FollowUpMessagesTable, FollowUpMessageRow>(
                    table,
                  ),
                  $$FollowUpMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, resultId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$FollowUpMessagesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$FollowUpMessagesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (resultId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.resultId,
                        referencedTable: $$FollowUpMessagesTableReferences
                            ._resultIdTable(db),
                        referencedColumn: $$FollowUpMessagesTableReferences
                            ._resultIdTable(db)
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

typedef $$FollowUpMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FollowUpMessagesTable,
      FollowUpMessageRow,
      $$FollowUpMessagesTableFilterComposer,
      $$FollowUpMessagesTableOrderingComposer,
      $$FollowUpMessagesTableAnnotationComposer,
      $$FollowUpMessagesTableCreateCompanionBuilder,
      $$FollowUpMessagesTableUpdateCompanionBuilder,
      (FollowUpMessageRow, $$FollowUpMessagesTableReferences),
      FollowUpMessageRow,
      PrefetchHooks Function({bool sessionId, bool resultId})
    >;
typedef $$ConversationTurnsTableCreateCompanionBuilder =
    ConversationTurnsCompanion Function({
      required String id,
      required String sessionId,
      required int turnIndex,
      required String role,
      Value<String> transcript,
      Value<String> audioRef,
      Value<int> startMs,
      Value<int> endMs,
      Value<String> turnFeedbackJson,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ConversationTurnsTableUpdateCompanionBuilder =
    ConversationTurnsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> turnIndex,
      Value<String> role,
      Value<String> transcript,
      Value<String> audioRef,
      Value<int> startMs,
      Value<int> endMs,
      Value<String> turnFeedbackJson,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$ConversationTurnsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ConversationTurnsTable,
          ConversationTurnRow
        > {
  $$ConversationTurnsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PracticeSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .practiceSessions
      .createAlias('conversation_turns__session_id__practice_sessions__id');

  $$PracticeSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$PracticeSessionsTableTableManager(
      $_db,
      $_db.practiceSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConversationTurnsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversationTurnsTable> {
  $$ConversationTurnsTableFilterComposer({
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

  ColumnFilters<int> get turnIndex => $composableBuilder(
    column: $table.turnIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get turnFeedbackJson => $composableBuilder(
    column: $table.turnFeedbackJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PracticeSessionsTableFilterComposer get sessionId {
    final $$PracticeSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableFilterComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConversationTurnsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversationTurnsTable> {
  $$ConversationTurnsTableOrderingComposer({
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

  ColumnOrderings<int> get turnIndex => $composableBuilder(
    column: $table.turnIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get turnFeedbackJson => $composableBuilder(
    column: $table.turnFeedbackJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PracticeSessionsTableOrderingComposer get sessionId {
    final $$PracticeSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConversationTurnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversationTurnsTable> {
  $$ConversationTurnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get turnIndex =>
      $composableBuilder(column: $table.turnIndex, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioRef =>
      $composableBuilder(column: $table.audioRef, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);

  GeneratedColumn<String> get turnFeedbackJson => $composableBuilder(
    column: $table.turnFeedbackJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PracticeSessionsTableAnnotationComposer get sessionId {
    final $$PracticeSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.practiceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PracticeSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.practiceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConversationTurnsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversationTurnsTable,
          ConversationTurnRow,
          $$ConversationTurnsTableFilterComposer,
          $$ConversationTurnsTableOrderingComposer,
          $$ConversationTurnsTableAnnotationComposer,
          $$ConversationTurnsTableCreateCompanionBuilder,
          $$ConversationTurnsTableUpdateCompanionBuilder,
          (ConversationTurnRow, $$ConversationTurnsTableReferences),
          ConversationTurnRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$ConversationTurnsTableTableManager(
    _$AppDatabase db,
    $ConversationTurnsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationTurnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationTurnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationTurnsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> turnIndex = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String> audioRef = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<String> turnFeedbackJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationTurnsCompanion(
                id: id,
                sessionId: sessionId,
                turnIndex: turnIndex,
                role: role,
                transcript: transcript,
                audioRef: audioRef,
                startMs: startMs,
                endMs: endMs,
                turnFeedbackJson: turnFeedbackJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int turnIndex,
                required String role,
                Value<String> transcript = const Value.absent(),
                Value<String> audioRef = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<String> turnFeedbackJson = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ConversationTurnsCompanion.insert(
                id: id,
                sessionId: sessionId,
                turnIndex: turnIndex,
                role: role,
                transcript: transcript,
                audioRef: audioRef,
                startMs: startMs,
                endMs: endMs,
                turnFeedbackJson: turnFeedbackJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversationTurnsTable, ConversationTurnRow>(
                    table,
                  ),
                  $$ConversationTurnsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$ConversationTurnsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$ConversationTurnsTableReferences
                            ._sessionIdTable(db)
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

typedef $$ConversationTurnsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversationTurnsTable,
      ConversationTurnRow,
      $$ConversationTurnsTableFilterComposer,
      $$ConversationTurnsTableOrderingComposer,
      $$ConversationTurnsTableAnnotationComposer,
      $$ConversationTurnsTableCreateCompanionBuilder,
      $$ConversationTurnsTableUpdateCompanionBuilder,
      (ConversationTurnRow, $$ConversationTurnsTableReferences),
      ConversationTurnRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$AudioBlobsTableCreateCompanionBuilder = AudioBlobsCompanion Function({
  required String key,
  Value<String> mimeType,
  required Uint8List bytes,
  Value<int> sizeBytes,
  required int createdAt,
  Value<int> rowid,
});
typedef $$AudioBlobsTableUpdateCompanionBuilder = AudioBlobsCompanion Function({
  Value<String> key,
  Value<String> mimeType,
  Value<Uint8List> bytes,
  Value<int> sizeBytes,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$AudioBlobsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioBlobsTable> {
  $$AudioBlobsTableFilterComposer({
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

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioBlobsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioBlobsTable> {
  $$AudioBlobsTableOrderingComposer({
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

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioBlobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioBlobsTable> {
  $$AudioBlobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AudioBlobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioBlobsTable,
          AudioBlobRow,
          $$AudioBlobsTableFilterComposer,
          $$AudioBlobsTableOrderingComposer,
          $$AudioBlobsTableAnnotationComposer,
          $$AudioBlobsTableCreateCompanionBuilder,
          $$AudioBlobsTableUpdateCompanionBuilder,
          (
            AudioBlobRow,
            BaseReferences<_$AppDatabase, $AudioBlobsTable, AudioBlobRow>,
          ),
          AudioBlobRow,
          PrefetchHooks Function()
        > {
  $$AudioBlobsTableTableManager(_$AppDatabase db, $AudioBlobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioBlobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioBlobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioBlobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioBlobsCompanion(
                key: key,
                mimeType: mimeType,
                bytes: bytes,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String> mimeType = const Value.absent(),
                required Uint8List bytes,
                Value<int> sizeBytes = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AudioBlobsCompanion.insert(
                key: key,
                mimeType: mimeType,
                bytes: bytes,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioBlobsTable, AudioBlobRow>(table),
                  BaseReferences<_$AppDatabase, $AudioBlobsTable, AudioBlobRow>(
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

typedef $$AudioBlobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioBlobsTable,
      AudioBlobRow,
      $$AudioBlobsTableFilterComposer,
      $$AudioBlobsTableOrderingComposer,
      $$AudioBlobsTableAnnotationComposer,
      $$AudioBlobsTableCreateCompanionBuilder,
      $$AudioBlobsTableUpdateCompanionBuilder,
      (
        AudioBlobRow,
        BaseReferences<_$AppDatabase, $AudioBlobsTable, AudioBlobRow>,
      ),
      AudioBlobRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String valueJson,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> updatedAt,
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

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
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
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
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
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ScenariosTableTableManager get scenarios =>
      $$ScenariosTableTableManager(_db, _db.scenarios);
  $$ScenarioPromptRevisionsTableTableManager get scenarioPromptRevisions =>
      $$ScenarioPromptRevisionsTableTableManager(
        _db,
        _db.scenarioPromptRevisions,
      );
  $$PracticeSessionsTableTableManager get practiceSessions =>
      $$PracticeSessionsTableTableManager(_db, _db.practiceSessions);
  $$AnalysisResultsTableTableManager get analysisResults =>
      $$AnalysisResultsTableTableManager(_db, _db.analysisResults);
  $$FollowUpMessagesTableTableManager get followUpMessages =>
      $$FollowUpMessagesTableTableManager(_db, _db.followUpMessages);
  $$ConversationTurnsTableTableManager get conversationTurns =>
      $$ConversationTurnsTableTableManager(_db, _db.conversationTurns);
  $$AudioBlobsTableTableManager get audioBlobs =>
      $$AudioBlobsTableTableManager(_db, _db.audioBlobs);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
