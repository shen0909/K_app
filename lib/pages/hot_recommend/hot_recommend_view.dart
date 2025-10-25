import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kapp/widgets/custom_app_bar.dart';
import '../../models/hot_recommend_news.dart';
import '../../styles/image_resource.dart';
import 'hot_recommend_logic.dart';
import 'hot_recommend_state.dart';

class HotRecommendPage extends StatelessWidget {
  HotRecommendPage({Key? key}) : super(key: key);

  final HotRecommendLogic logic = Get.put(HotRecommendLogic());
  final HotRecommendState state = Get.find<HotRecommendLogic>().state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: FYAppBar(title: '重点态势',
        actions: [
          GestureDetector(
            onTap: () => {},
            child: Container(
              margin: EdgeInsets.only(right: 16.w),
              child: Image.asset(FYImages.download_icon,width: 24.w,height: 24.w,fit: BoxFit.contain,),

            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCategoryIcons(),
          Expanded(child: _buildNewsList()),
        ],
      ),
    );
  }

  // 构建顶部AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
        onPressed: () => Get.back(),
      ),
      title: Text(
        '重点态势',
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1A1A1A),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(Icons.download_outlined, color: Color(0xFF1A1A1A)),
          onPressed: () => logic.onDownload(),
        ),
      ],
    );
  }

  // 构建搜索栏
  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      height: 40.h,
      decoration: BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: TextField(
        onChanged: (value) => logic.onSearch(value),
        decoration: InputDecoration(
          hintText: '搜索关键词',
          hintStyle: TextStyle(
            fontSize: 14.sp,
            color: Color(0xFFA6A6A6),
          ),
          prefixIcon: Icon(
            Icons.search,
            size: 20.sp,
            color: Color(0xFF3A3A3A),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10.h),
        ),
        style: TextStyle(
          fontSize: 14.sp,
          color: Color(0xFF1A1A1A),
        ),
      ),
    );
  }

  // 构建分类图标区
  Widget _buildCategoryIcons() {
    return Obx(() => Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(state.categories.length, (index) {
              final isSelected = state.selectedCategoryIndex.value == index;
              return GestureDetector(
                onTap: () => logic.selectCategory(index),
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    color: isSelected ? Color(0xFF3361FE) : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? Color(0xFF3361FE) : Color(0xFFE6E6E6),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: _getCategoryIcon(index, isSelected),
                  ),
                ),
              );
            }),
          ),
        ));
  }

  // 获取分类图标
  Widget _getCategoryIcon(int index, bool isSelected) {
    final iconColor = isSelected ? Colors.white : Color(0xFF3A3A3A);
    final icons = [
      Icons.security_outlined,
      Icons.rocket_launch_outlined,
      Icons.biotech_outlined,
      Icons.public_outlined,
      Icons.settings_outlined,
    ];

    return Icon(
      icons[index],
      size: 28.sp,
      color: iconColor,
    );
  }

  // 构建新闻列表
  Widget _buildNewsList() {
    return Obx(() {
      if (state.isLoading.value && state.newsList.isEmpty) {
        return Center(child: CircularProgressIndicator());
      }

      if (state.newsList.isEmpty && !state.isLoading.value) {
        return RefreshIndicator(
          onRefresh: () => logic.refreshData(),
          child: ListView(
            children: [
              SizedBox(height: 100.h),
              Center(
                child: Text(
                  '暂无数据',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Color(0xFFA6A6A6),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => logic.refreshData(),
        child: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification notification) {
            if (notification is ScrollEndNotification &&
                notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 100) {
              // 距离底部100像素时开始加载
              logic.loadMore();
            }
            return false;
          },
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: state.newsList.length + 1, // +1 用于底部加载指示器
            itemBuilder: (context, index) {
              if (index == state.newsList.length) {
                // 底部加载指示器
                return _buildLoadMoreIndicator();
              }
              final news = state.newsList[index];
              return _buildNewsItem(news, index);
            },
          ),
        ),
      );
    });
  }

  // 底部加载指示器
  Widget _buildLoadMoreIndicator() {
    return Obx(() {
      if (state.isLoadingMore.value) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 16.w,
                height: 16.w,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8.w),
              Text(
                '加载中...',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Color(0xFFA6A6A6),
                ),
              ),
            ],
          ),
        );
      } else if (!state.hasMoreData.value && state.newsList.isNotEmpty) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          alignment: Alignment.center,
          child: Text(
            '没有更多数据了',
            style: TextStyle(
              fontSize: 14.sp,
              color: Color(0xFFA6A6A6),
            ),
          ),
        );
      }
      return SizedBox(height: 16.h);
    });
  }

  // 构建新闻项
  Widget _buildNewsItem(HotRecommendNews news, int index) {
    return Obx(() {
      // 检查当前新闻是否已读
      bool isRead = state.isNewsRead(news.uuid);

      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Stack(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => logic.onNewsTap(news),
                borderRadius: BorderRadius.circular(8.r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 彩色圆点指示器
                      Container(
                        width: 6.w,
                        height: 6.w,
                        margin: EdgeInsets.only(top: 6.h, right: 8.w),
                        decoration: BoxDecoration(
                          color: _getColorByIndex(index),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // 新闻内容
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 标题
                            Text(
                              news.title,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w400,
                                color: isRead ? Color(0xFFA6A6A6) : Color(0xFF1A1A1A),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            // 来源和时间
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.folder_outlined,
                                      size: 14.sp,
                                      color: Color(0xFFA6A6A6),
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      news.medium,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Color(0xFFA6A6A6),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 14.sp,
                                      color: Color(0xFFA6A6A6),
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      news.publishTime,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Color(0xFFA6A6A6),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 已读图标
            if (isRead)
              Positioned(
                right: 0,
                top: 0,
                child: Image.asset(
                  FYImages.hotIsRead,
                  width: 64.w,
                  height: 64.w,
                  fit: BoxFit.fitWidth,
                ),
              )
          ],
        ),
      );
    });
  }

  // 根据索引获取颜色
  Color _getColorByIndex(int index) {
    final colors = [
      Color(0xFF3361FE), // 蓝色
      Color(0xFFFF4757), // 红色
      Color(0xFF1A1A1A), // 黑色
      Color(0xFF00D9FF), // 青色
      Color(0xFF00C48C), // 绿色
    ];
    return colors[index % colors.length];
  }
}
