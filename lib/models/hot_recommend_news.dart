/// 重点态势新闻模型
class HotRecommendNews {
  final String uuid;
  final String title;
  final String medium;
  final String publishTime;
  final bool isRead;

  HotRecommendNews({
    required this.uuid,
    required this.title,
    required this.medium,
    required this.publishTime,
    required this.isRead,
  });

  factory HotRecommendNews.fromJson(Map<String, dynamic> json) {
    return HotRecommendNews(
      uuid: json['uuid'] ?? '',
      title: json['title'] ?? '',
      medium: json['medium'] ?? '',
      publishTime: json['publish_time'] ?? '',
      isRead: json['is_read'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
      'medium': medium,
      'publish_time': publishTime,
      'is_read': isRead,
    };
  }
}

/// 重点态势新闻列表响应
class HotRecommendNewsResponse {
  final int allCount;
  final List<HotRecommendNews> list;

  HotRecommendNewsResponse({
    required this.allCount,
    required this.list,
  });

  factory HotRecommendNewsResponse.fromJson(Map<String, dynamic> json) {
    final listData = json['list'] as List<dynamic>? ?? [];
    final newsList = listData
        .map((item) => HotRecommendNews.fromJson(item as Map<String, dynamic>))
        .toList();

    return HotRecommendNewsResponse(
      allCount: json['all_count'] ?? 0,
      list: newsList,
    );
  }
}
