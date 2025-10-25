/// 热点新闻数据模型
class HotNewsModel {
  /// 新闻唯一标识
  String uuid;

  /// 新闻标题
  String title;

  /// 新闻来源/媒体
  String medium;

  /// 发布时间
  String publishTime;

  /// 是否已读
  bool isRead;

  HotNewsModel({
    required this.uuid,
    required this.title,
    required this.medium,
    required this.publishTime,
    required this.isRead,
  });

  factory HotNewsModel.fromJson(Map<String, dynamic> json) => HotNewsModel(
        uuid: json["uuid"] ?? "",
        title: json["title"] ?? "",
        medium: json["medium"] ?? "",
        publishTime: json["publish_time"] ?? "",
        isRead: json["is_read"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "uuid": uuid,
        "title": title,
        "medium": medium,
        "publish_time": publishTime,
        "is_read": isRead,
      };
}
