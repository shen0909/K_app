import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kapp/pages/ai_qus/ai_qus_view.dart';
import 'package:kapp/pages/home/home_view.dart';
import 'package:kapp/pages/order/order_view.dart';
import 'package:kapp/pages/setting/setting_view.dart';
import 'main_tab_logic.dart';

/// 主框架页面
class MainTabPage extends StatelessWidget {
  MainTabPage({Key? key}) : super(key: key);

  final MainTabLogic logic = Get.put(MainTabLogic());


  final List<Widget Function()> _pageBuilders = [
    () => HomePage(),
    () => OrderPage(),
    () => AiQusPage(),
    () => SettingPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
      body: PageView.builder(
        controller: logic.pageController,
        onPageChanged: logic.onPageChanged,
        itemCount: logic.pageCount,
        itemBuilder: (context, index) {
          // 懒加载：只有访问过的页面才会被创建
          if (logic.isPageVisited(index)) {
            return _KeepAlivePage(
              child: logic.getOrCreatePage(index, _pageBuilders[index]),
            );
          } else {
            // 未访问的页面返回空白占位
            return const SizedBox.shrink();
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: logic.currentIndex.value,
        onTap: logic.changeTab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4A90E2),
        unselectedItemColor: const Color(0xFF999999),
        selectedFontSize: 12.sp,
        unselectedFontSize: 12.sp,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined, size: 24.w),
            activeIcon: Icon(Icons.home, size: 24.w),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article_outlined, size: 24.w),
            activeIcon: Icon(Icons.article, size: 24.w),
            label: '订阅',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.construction_outlined, size: 24.w),
            activeIcon: Icon(Icons.construction, size: 24.w),
            label: '工具',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined, size: 24.w),
            activeIcon: Icon(Icons.settings, size: 24.w),
            label: '设置',
          ),
        ],
      ),
    ));
  }
}

/// 保持页面状态的包装器
/// 使用 AutomaticKeepAliveClientMixin 确保页面切换时不被销毁
class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // 必须调用，保持状态的关键
    return widget.child;
  }
}

/// 工具页面（临时占位）
class ToolsPage extends StatelessWidget {
  const ToolsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('工具'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80.w,
              color: Color(0xFFCCCCCC),
            ),
            SizedBox(height: 20.h),
            Text(
              '工具页面',
              style: TextStyle(
                fontSize: 18.sp,
                color: Color(0xFF666666),
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              '功能开发中...',
              style: TextStyle(
                fontSize: 14.sp,
                color: Color(0xFF999999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
