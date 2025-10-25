import 'dart:convert';

/// 新闻详情模型
class NewsDetail {
  final String uuid;
  final String title;
  final String medium;
  final String googleKeyword;
  final String summary;
  final String recommend;
  final String sourceUrl;
  final Entity entity;
  final String originContent;
  final String translatedContent;
  final String publishTime;

  NewsDetail({
    required this.uuid,
    required this.title,
    required this.medium,
    required this.googleKeyword,
    required this.summary,
    required this.recommend,
    required this.sourceUrl,
    required this.entity,
    required this.originContent,
    required this.translatedContent,
    required this.publishTime,
  });

  factory NewsDetail.fromJson(Map<String, dynamic> json) {
    // 安全地处理entity字段
    Entity entityObj;
    if (json['entity'] is Map<String, dynamic>) {
      entityObj = Entity.fromJson(json['entity']);
    } else if (json['entity'] is String && json['entity'].isNotEmpty) {
      try {
        Map<String, dynamic> entityMap = jsonDecode(json['entity']);
        entityObj = Entity.fromJson(entityMap);
      } catch (e) {
        // 解析失败，使用空Entity
        entityObj = Entity(
          time: [],
          region: [],
          character: [],
          country: [],
          organizationStructure: [],
        );
      }
    } else {
      entityObj = Entity(
        time: [],
        region: [],
        character: [],
        country: [],
        organizationStructure: [],
      );
    }

    return NewsDetail(
      uuid: json['uuid']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      medium: json['medium']?.toString() ?? '',
      googleKeyword: json['google_keyword']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      recommend: json['recommend']?.toString() ?? '',
      sourceUrl: json['source_url']?.toString() ?? '',
      entity: entityObj,
      originContent: json['origin_content']?.toString() ?? '',
      translatedContent: json['translated_content']?.toString() ?? '',
      publishTime: json['publish_time']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'title': title,
        'medium': medium,
        'google_keyword': googleKeyword,
        'summary': summary,
        'recommend': recommend,
        'source_url': sourceUrl,
        'entity': entity.toJson(),
        'origin_content': originContent,
        'translated_content': translatedContent,
        'publish_time': publishTime,
      };
}

/// 实体信息模型
class Entity {
  final List<String> time; // 时间
  final List<String> region; // 地点
  final List<String> character; // 人物
  final List<String> country; // 国家地区
  final List<String> organizationStructure; // 组织机构

  Entity({
    required this.time,
    required this.region,
    required this.character,
    required this.country,
    required this.organizationStructure,
  });

  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      time: _parseStringList(json['time']),
      region: _parseStringList(json['region']),
      character: _parseStringList(json['character']),
      country: _parseStringList(json['country']),
      organizationStructure: _parseStringList(json['organization_structure']),
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time,
        'region': region,
        'character': character,
        'country': country,
        'organization_structure': organizationStructure,
      };

  /// 安全解析字符串列表
  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    } else if (value is String && value.isNotEmpty) {
      // 如果是字符串，尝试按逗号分割
      return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [];
  }
}
