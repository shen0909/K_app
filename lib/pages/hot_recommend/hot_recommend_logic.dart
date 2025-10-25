import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:kapp/https/api_service.dart';
import 'package:kapp/models/hot_recommend_news.dart';
import 'package:kapp/routers/routers.dart';
import 'package:kapp/utils/dialog_utils.dart';
import 'hot_recommend_state.dart';

class HotRecommendLogic extends GetxController {
  final HotRecommendState state = HotRecommendState();

  @override
  void onInit() {
    super.onInit();
    loadNewsData();
  }

  /// 加载新闻数据
  Future<void> loadNewsData({bool isRefresh = false}) async {
    DialogUtils.showLoading();
    if (isRefresh) {
      state.currentPage.value = 1;
      state.hasMoreData.value = true;
    }

    if (state.isLoading.value || state.isLoadingMore.value) {
      return;
    }

    if (isRefresh) {
      state.isLoading.value = true;
    } else {
      if (!state.hasMoreData.value) {
        return;
      }
      state.isLoadingMore.value = true;
    }

    try {
      final result = await ApiService().getHotRecommendNewsList(
        currentPage: state.currentPage.value,
        pageSize: state.pageSize,
        types: state.selectedType,
      );

      if (result != null && result['code'] == 10010) {
        final responseData = result['data'];
        final response = HotRecommendNewsResponse.fromJson(responseData);

        if (isRefresh) {
          state.newsList.assignAll(response.list);
        } else {
          state.newsList.addAll(response.list);
        }

        state.totalCount.value = response.allCount;

        // 判断是否还有更多数据
        if (response.list.length < state.pageSize) {
          state.hasMoreData.value = false;
        } else {
          state.currentPage.value++;
        }

        if (kDebugMode) {
          print('✅ 成功加载${response.list.length}条新闻，总数：${response.allCount}');
        }
      } else {
        if (kDebugMode) {
          print('❌ 获取新闻列表失败: ${result?['msg']}');
        }
        Get.snackbar('提示', result?['msg'] ?? '获取数据失败');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ 加载新闻数据异常: $e');
      }
      Get.snackbar('错误', '加载数据异常');
    } finally {
      state.isLoading.value = false;
      state.isLoadingMore.value = false;
      DialogUtils.hideLoading();
    }
  }

  /// 刷新数据
  Future<void> refreshData() async {
    await loadNewsData(isRefresh: true);
  }

  /// 加载更多
  Future<void> loadMore() async {
    await loadNewsData(isRefresh: false);
  }

  /// 搜索
  void onSearch(String keyword) {
    state.searchKeyword.value = keyword;
    // TODO: 实现搜索逻辑
    if (keyword.isNotEmpty) {
      Get.snackbar('提示', '搜索功能开发中');
    }
  }

  /// 选择分类
  void selectCategory(int index) {
    // 如果点击的是当前选中的分类，不做任何操作
    if (state.selectedCategoryIndex.value == index) {
      return;
    }

    // 切换到新的分类
    state.selectedCategoryIndex.value = index;

    // 选择分类后重新加载数据
    refreshData();

    if (kDebugMode) {
      final typeName = state.selectedType;
      print('🔍 选择分类: $typeName');
    }
  }

  /// 点击新闻项
  void onNewsTap(HotRecommendNews news) {
    // 标记为已读（本地即时更新UI）
    state.markNewsAsRead(news.uuid);

    // 跳转到新闻详情页
    Get.toNamed(Routers.hotDetails, arguments: {
      'newsId': news.uuid,
      'title': news.title,
    });
  }

  /// 下载
  void onDownload() {
    // TODO: 实现下载功能
    Get.snackbar('提示', '下载功能开发中');
  }
}
