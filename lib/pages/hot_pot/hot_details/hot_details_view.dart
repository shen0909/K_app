import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kapp/models/news_detail_data.dart';
import 'package:kapp/models/news_effect_company.dart';
import 'package:kapp/styles/colors.dart';
import 'package:kapp/styles/image_resource.dart';
import 'package:kapp/pages/hot_pot/hot_details/hot_details_logic.dart';
import 'package:kapp/pages/hot_pot/hot_details/hot_details_state.dart';
import 'package:kapp/utils/dialog_utils.dart';
import 'package:kapp/widgets/widgets.dart';

import '../../../widgets/custom_app_bar.dart';
import '../../../utils/datetime_utils.dart';

// 虚线绘制器
class DashedLinePainter extends CustomPainter {
  final Color color;
  
  DashedLinePainter({required this.color});
  
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    const double dashHeight = 4;
    const double dashSpace = 3;
    double startY = 0;
    
    while (startY < size.height) {
      // 绘制虚线
      canvas.drawLine(
        Offset(0, startY),
        Offset(0, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HotDetailsView extends StatelessWidget {
  HotDetailsView({Key? key}) : super(key: key);

  final HotDetailsLogic logic = Get.put(HotDetailsLogic());
  final HotDetailsState state = Get.find<HotDetailsLogic>().state;
  
  // 添加滚动控制器
  final ScrollController _horizontalScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: FYAppBar(
        title: '热点详情',
        actions: [
          GestureDetector(
            onTap: () => logic.downloadFile(),
            child: Container(
              margin: EdgeInsets.only(right: 16.w),
              child: Image.asset(FYImages.download_icon,width: 24.w,height: 24.w,fit: BoxFit.contain,),

            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: true,
        child: Obx(() {
          if (!state.hasLoadedOnce.value && state.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          // 错误状态：
          // 1) 首次加载失败：展示空态并可下拉刷新
          // 2) 非首次加载失败：保留现有数据（如果有），由顶部下拉刷新触发重载
          if (state.errorMessage.value.isNotEmpty && !state.hasLoadedOnce.value) {
            return RefreshIndicator(
              onRefresh: () => logic.fetchNewsDetail(),
              child: Center(child: _buildEmptyContent()),
            );
          }

          // 数据为空状态：仅在未加载成功过时展示空态；已加载过但空，仍可下拉刷新
          if (state.newsDetail.value.isEmpty && !state.hasLoadedOnce.value) {
            return RefreshIndicator(
              onRefresh: () => logic.fetchNewsDetail(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyContent(),
                  ),
                ],
              ),
            );
          }

          // 显示详情数据 + 下拉刷新
          return RefreshIndicator(
            onRefresh: () => logic.fetchNewsDetail(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  _buildEntityInfo(), // 新增实体信息区域
                  _buildTabBar(),
                  _buildTabContentForScrollView(), // 使用适合SingleChildScrollView的内容构建方法
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // 构建头部信息
  Widget _buildHeader() {
    // 使用类型化的数据对象
    final NewsDetail? detail = state.newsDetailData.value;

    // 如果数据为空，显示空内容
    if (detail == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Text(
            detail.title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 12.w),
          // 发布时间和媒体来源
          Text(
            "${DateTimeUtils.formatDetailTime(detail.publishTime)} | ${detail.medium}",
            style: TextStyle(
              fontSize: 14.w,
              color: Color(0xFFA6A6A6),
            ),
          ),
          SizedBox(height: 12.w),
          // 关键词标签 - 只在有关键词时显示
          if (detail.googleKeyword.isNotEmpty) ...[
            Wrap(
              spacing: 8.w,
              runSpacing: 8.w,
              children: detail.googleKeyword.split(',').map((keyword) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Color(0xFFE8F0FF),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    keyword.trim(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Color(0xFF3361FE),
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 12.w),
          ],
          // 摘要内容
          Text(
            detail.summary,
            style: TextStyle(
              fontSize: 14.w,
              color: Color(0xFF1A1A1A),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // 构建实体信息
  Widget _buildEntityInfo() {
    final NewsDetail? detail = state.newsDetailData.value;

    if (detail == null || detail.entity == null) {
      return const SizedBox.shrink();
    }
    final entity = detail.entity;

    // 检查是否所有实体信息都为空
    if (entity.time.isEmpty &&
        entity.region.isEmpty &&
        entity.character.isEmpty &&
        entity.country.isEmpty &&
        entity.organizationStructure.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 时间
          if (entity.time.isNotEmpty) ...[
            _buildEntityItem('时间', entity.time),
            SizedBox(height: 12.w),
          ],
          // 地点
          if (entity.region.isNotEmpty) ...[
            _buildEntityItem('地点', entity.region),
            SizedBox(height: 12.w),
          ],
          // 人物
          if (entity.character.isNotEmpty) ...[
            _buildEntityItem('人物', entity.character),
            SizedBox(height: 12.w),
          ],
          // 国家地区
          if (entity.country.isNotEmpty) ...[
            _buildEntityItem('国家地区', entity.country),
            SizedBox(height: 12.w),
          ],
          // 组织机构
          if (entity.organizationStructure.isNotEmpty) ...[
            _buildEntityItem('组织机构', entity.organizationStructure),
          ],
        ],
      ),
    );
  }

  // 构建实体信息项
  Widget _buildEntityItem(String label, List<String> values) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label：',
          style: TextStyle(
            fontSize: 14.sp,
            color: Color(0xFF666666),
            fontWeight: FontWeight.w500,
          ),
        ),
        values.
        Expanded(
          child: Container(
            color: Color(0xffF1F1F1),
            child: Text(
              values.join('、'),
              style: TextStyle(
                fontSize: 14.sp,
                color: Color(0xFF1A1A1A),
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 构建标签栏
  Widget _buildTabBar() {
    final tabs = ['推荐理由', '原文与译文','实体','来源'];
    return Column(
      children: [
        Divider(
          height: 8.w,
          thickness: 8.w,
          color: Color(0xFFF5F5F5),
        ),
        Container(
          padding: EdgeInsets.only(top: 6.w, bottom: 6.w),
          decoration: const BoxDecoration(color: Colors.white),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 17.w),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5FF),
                borderRadius: BorderRadius.circular(4.r),
                border: Border.all(color: const Color(0xFF3362FE)),
              ),
              child: Obx(() {
                return Row(
                  children: List.generate(tabs.length, (index) {
                    final isActive = state.activeTabIndex.value == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => logic.changeTab(index),
                        child: Container(
                          height: 36.w,
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFF345DFF) : Colors.transparent,
                          ),
                          child: Center(
                            child: Text(
                              tabs[index],
                              style: TextStyle(
                                color: isActive ? Colors.white : const Color(0xFF3361FE),
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  // 为SingleChildScrollView构建标签内容
  Widget _buildTabContentForScrollView() {
    return Obx(() {
      final index = state.activeTabIndex.value;
      final NewsDetail? detail = state.newsDetailData.value;
      
      if (detail == null) {
        return const SizedBox.shrink();
      }

      switch (index) {
        case 0:
          // 推荐理由
          if (detail.recommend.isEmpty && detail.sourceUrl.isEmpty) {
            return _buildEmptyContent();
          }
          return Padding(
            padding: EdgeInsets.only(top: 12.w, right: 16.w, left: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 推荐理由
                if (detail.recommend.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFF9E6),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: Color(0xFFFFC107),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      detail.recommend,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Color(0xFF666666),
                        height: 1.5,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.w),
                ],
              ],
            ),
          );
        case 1:
          if (detail.originContent.isEmpty &&
              detail.translatedContent.isEmpty) {
            return _buildEmptyContent();
          }
          return Padding(
            padding: EdgeInsets.only(top: 12.w, right: 16.w, left: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(bottom: 16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5FF),
                    borderRadius: BorderRadius.circular(4.r),
                    border: Border.all(color: const Color(0xFF3362FE)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children:
                        List.generate(state.translateTabs.length, (index) {
                      return translateTap(index);
                    }),
                  ),
                ),
                // 显示选择的内容
                Obx(() {
                  if (state.activeTranslateIndex.value == 0) {
                    // 原文
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: FYColors.color_F5F5F5,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        detail.originContent,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: FYColors.color_A6A6A6,
                          height: 1.5,
                        ),
                      ),
                    );
                  } else {
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: FYColors.color_F9F9F9,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        detail.translatedContent,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: FYColors.color_A6A6A6,
                          height: 1.5,
                        ),
                      ),
                    );
                  }
                }),
                SizedBox(height: 35.w),
              ],
            ),
          );
        case 2:
          if (detail.originContent.isEmpty &&
              detail.translatedContent.isEmpty) {
            return _buildEmptyContent();
          }
          return _buildEntityInfo();
        case 3:
          if (detail.sourceUrl.isEmpty) {
            return _buildEmptyContent();
          }
          return Padding(
            padding: EdgeInsets.only(top: 12.w, right: 16.w, left: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 24.w),
                Text(
                  detail.sourceUrl,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: FYColors.color_1A1A1A,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );

        default:
          return const SizedBox.shrink();
      }
    });
  }

  // 决策建议措施item
  Widget measureItem(String measure){
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          margin: EdgeInsets.only(top: 6.w),
          decoration: BoxDecoration(
            borderRadius:
            BorderRadius.circular(4.r),
            color: FYColors.color_3361FE,
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            measure,
            softWrap: true,
            style: TextStyle(
              fontSize: 14.sp,
              color: FYColors.color_A6A6A6,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget translateTap(int index) {
    final isActive = state.activeTranslateIndex.value == index;
    return
      GestureDetector(
        onTap: () => logic.changeTranslate(index),
        child: Container(
          height: 36.w,
          width: 60.w,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF345DFF) : Colors.transparent,
          ),
          child: Center(
            child: Text(
              state.translateTabs[index],
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFF3361FE),
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      );
  }

  // 构建空内容页面展示
  Widget _buildEmptyContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 100.w),
          Image.asset(
            FYImages.blank_page,
            width: 120.w,
            height: 120.w,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 16.w),
          Text(
            '暂无数据',
            style: TextStyle(
              fontSize: 14.sp,
              color: FYColors.color_A6A6A6,
            ),
          ),
        ],
      ),
    );
  }
}
