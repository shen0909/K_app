import 'package:get/get.dart';
import '../../models/hot_recommend_news.dart';

class HotRecommendState {
  // 搜索关键词
  RxString searchKeyword = ''.obs;

  // 选中的分类索引（默认选中第一个：0）
  RxInt selectedCategoryIndex = RxInt(0);

  // 新闻列表
  RxList<HotRecommendNews> newsList = <HotRecommendNews>[].obs;

  // 加载状态
  RxBool isLoading = false.obs;

  // 加载更多状态
  RxBool isLoadingMore = false.obs;

  // 是否还有更多数据
  RxBool hasMoreData = true.obs;

  // 当前页码
  RxInt currentPage = 1.obs;

  // 每页数量
  final int pageSize = 20;

  // 总数量
  RxInt totalCount = 0.obs;

  // 本地已读新闻UUID集合 - 用于即时UI反馈，结合服务器数据
  final RxSet<String> localReadNewsUuids = <String>{}.obs;

  // 分类列表（对应图片上的5个type）
  final List<CategoryModel> categories = [
    CategoryModel(icon: '🛡️', name: 'HAQ', type: 'HAQ'),
    CategoryModel(icon: '🚀', name: 'HKHT', type: 'HKHT'),
    CategoryModel(icon: '🔬', name: 'NSY', type: 'NSY'),
    CategoryModel(icon: '🌍', name: 'WX', type: 'WX'),
    CategoryModel(icon: '⚙️', name: 'XJZZ', type: 'XJZZ'),
  ];

  // 获取当前选中的类型（必定返回有效类型，默认第一个）
  String get selectedType {
    return categories[selectedCategoryIndex.value].type;
  }

  // 标记新闻为已读（本地即时更新）
  void markNewsAsRead(String uuid) {
    localReadNewsUuids.add(uuid);
  }

  // 检查新闻是否已读（结合服务器数据和本地状态）
  bool isNewsRead(String uuid) {
    // 首先查找新闻在列表中的服务器状态
    final newsItem = newsList.firstWhereOrNull((item) => item.uuid == uuid);
    if (newsItem != null) {
      // 如果服务器标记为已读，或者本地标记为已读，都认为是已读
      return newsItem.isRead || localReadNewsUuids.contains(uuid);
    }
    // 如果新闻不在当前列表中，只检查本地状态
    return localReadNewsUuids.contains(uuid);
  }

  // 清理本地已读状态（当服务器数据更新时）
  void syncServerReadStatus() {
    // 移除已经被服务器标记为已读的本地状态
    final serverReadUuids = newsList
        .where((item) => item.isRead)
        .map((item) => item.uuid)
        .toSet();
    localReadNewsUuids.removeWhere((uuid) => serverReadUuids.contains(uuid));
  }
}

// 分类模型
class CategoryModel {
  final String icon;
  final String name;
  final String type; // API请求用的类型值

  CategoryModel({
    required this.icon,
    required this.name,
    required this.type,
  });
}
