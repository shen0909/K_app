import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainTabLogic extends GetxController {
  // 当前选中的Tab索引
  final RxInt currentIndex = 0.obs;

  // PageView 控制器
  late PageController pageController;

  // 页面缓存 - 只缓存访问过的页面
  final Map<int, Widget> _pageCache = {};

  // 记录哪些页面已经被访问过
  final RxSet<int> visitedPages = <int>{0}.obs; // 首页默认访问

  // 页面总数
  final int pageCount = 4;

  @override
  void onInit() {
    super.onInit();
    // 初始化 PageController
    pageController = PageController(initialPage: 0);
  }

  /// 切换Tab（带动画）
  void changeTab(int index) {
    if (index >= 0 && index < pageCount && index != currentIndex.value) {
      currentIndex.value = index;
      visitedPages.add(index); // 标记为已访问
      // 跳转到指定页面，带动画
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// PageView 滑动时的回调
  void onPageChanged(int index) {
    currentIndex.value = index;
    visitedPages.add(index); // 标记为已访问
  }

  /// 获取或创建页面（懒加载）
  Widget getOrCreatePage(int index, Widget Function() builder) {
    return _pageCache.putIfAbsent(index, builder);
  }

  /// 检查页面是否已访问
  bool isPageVisited(int index) {
    return visitedPages.contains(index);
  }

  @override
  void onClose() {
    pageController.dispose();
    _pageCache.clear();
    visitedPages.clear();
    super.onClose();
  }
}
