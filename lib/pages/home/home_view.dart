import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kapp/main.dart';
import 'package:kapp/styles/colors.dart';
import 'package:kapp/styles/image_resource.dart';
import '../../models/hot_news_model.dart';
import 'home_logic.dart';
import 'home_state.dart';

class HomePage extends StatelessWidget {
  HomePage({Key? key}) : super(key: key);

  final HomeLogic logic = Get.put(HomeLogic());
  final HomeState state = Get.find<HomeLogic>().state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FYColors.color_F6F8FC,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        top: false, // 由于 Stack 中有 Positioned 覆盖顶部，这里设置为 false 可以避免顶部状态栏留白
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 215.w,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0060FF),
                      Color(0xFFF4F4F4),
                    ],
                    // stops: [0.0, 0.5],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // 16.h 的留白，让轮播图的顶部略低于屏幕顶端
                          SizedBox(height: 16.w),
                          // 轮播图区域
                          _buildHeader(),
                          SizedBox(height: 24.w),
                          // 热点推荐区域 (白色背景块)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
                            ),
                            // 确保底部留白，避免内容被 TabBar 等遮挡
                            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
                            child: _buildHotNewsSection(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 顶部轮播图区域
  Widget _buildHeader() {
    return Container(
      width: 343.w,
      height: isPad ? 288.w : 182.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(12.r)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(20.r)),
        child: Stack(
          children: [
            // 轮播图
            GetBuilder<HomeLogic>(
              builder: (controller) {
                return Obx(() {
                  final bannerCount = state.bannerList.length;
                  if (bannerCount == 0) {
                  // 没有接口数据时显示占位图
                  return SizedBox(
                    width: double.infinity,
                    child: Image.asset(
                      FYImages.bannerLoad,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Center(
                            child: Text('暂无轮播图数据'),
                          ),
                        );
                      },
                    ),
                  );
                }
                return Listener(
                    // 检测手指按下，暂停自动轮播
                    onPointerDown: (PointerDownEvent event) {
                      logic.setBannerTouchingState(true);
                    },
                    // 检测手指抬起，恢复自动轮播
                    onPointerUp: (PointerUpEvent event) {
                      logic.setBannerTouchingState(false);
                    },
                    // 检测手指取消（比如滑出屏幕），恢复自动轮播
                    onPointerCancel: (PointerCancelEvent event) {
                      logic.setBannerTouchingState(false);
                    },
                    child: PageView.builder(
                      controller: controller.pageController,
                      itemCount: bannerCount,
                      onPageChanged: (index) {
                        logic.updateBannerIndex(index);
                      },
                      itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => logic.onBannerTap(index),
                        child: Container(
                          width: double.infinity,
                          child: Stack(
                            children: [
                              _buildBannerImage(index),
                              // 文字遮罩层（渐变背景）
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: EdgeInsets.fromLTRB(15.w, 30.h, 15.w, 15.h),
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.topRight,
                                      colors: [
                                        Color(0xff85000000),
                                        Color(0xff00000000),
                                      ],
                                    ),
                                  ),
                                  child: Text(
                                    _getBannerTitle(index),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                      },
                    ),
                  );
                });
              }
            ),
            // 轮播图指示器 - 只在有接口数据时显示
            Positioned(
              bottom: 10.h,
              right: 16.w,
              child: Obx(() {
                final bannerCount = state.bannerList.length;
                // 只有当有接口数据时才显示指示器
                if (bannerCount == 0) {
                  return Container(); // 没有数据时不显示指示器
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: List.generate(bannerCount, (index) {
                    return Container(
                      width: 6.w,
                      height: 5.h,
                      margin: EdgeInsets.symmetric(horizontal: 3.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: state.currentBannerIndex.value == index
                            ? Colors.white
                            : Colors.white.withOpacity(0.45),
                      ),
                    );
                  }),
                );
              }),
            )
          ],
        )));
  }

  // 构建轮播图图片
  Widget _buildBannerImage(int index) {
    if (state.bannerList.isNotEmpty && index < state.bannerList.length) {
      final banner = state.bannerList[index];
      // 检查是否有图片URL
      if (banner.imageUrl.isNotEmpty) {
        return Container(
          color: Colors.grey,
          child: CachedNetworkImage(
            imageUrl: banner.imageUrl,
            fit: BoxFit.cover,
            width: 343.w,
            height: 183.h,
            errorWidget: (context, url, error) {
              // 网络图片加载失败，显示占位图
              return Image.asset(
                FYImages.bannerLoad,
                fit: BoxFit.cover,
                width: 343.w,
                height: 183.h,
              );
            },
            // 缓存配置
            cacheKey: 'banner_${banner.uuid}',
            maxWidthDiskCache: 800,
            maxHeightDiskCache: 600,
            memCacheWidth: 800,
            memCacheHeight: 600,
          ),
        );
      }
    }

    // 没有图片数据时，显示占位图
    return Image.asset(
      FYImages.bannerLoad,
      fit: BoxFit.cover,
      width: 343.w,
      height: 183.h,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 343.w,
          height: 183.h,
          color: Colors.grey[300],
          child: Center(
            child: Icon(Icons.image),
          ),
        );
      },
    );
  }

  // 获取轮播图标题
  String _getBannerTitle(int index) {
    // 只使用接口数据
    if (state.bannerList.isNotEmpty && index < state.bannerList.length) {
      return state.bannerList[index].title;
    }
    return '暂无标题';
  }

  // 热点推荐区域
  Widget _buildHotNewsSection() {
    return Column(
      children: [
        // 标题行
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '热点推荐',
              style: TextStyle(
                color: Color(0xFF3D3D3D),
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                height: 1.0,
              ),
            ),
            GestureDetector(
              onTap: () => logic.goHotPot(),
              child: Row(
                children: [
                  Text(
                    '查看更多',
                    style: TextStyle(
                      color: Color(0xFF2E90E7),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.14,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(Icons.arrow_forward_ios,size: 14.w,color: Color(0xFF2E90E7),)
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        // 新闻列表
        _buildNewsList(),
      ],
    );
  }

  // 新闻列表
  Widget _buildNewsList() {
    return Obx(() {
      if (state.hotNewsList.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40.h),
            child: Text(
              '暂无热点新闻',
              style: TextStyle(
                color: Color(0xFFA4A4A4),
                fontSize: 14.sp,
              ),
            ),
          ),
        );
      }

      return Column(
        children: state.hotNewsList.asMap().entries.map((entry) {
          int index = entry.key;
          var news = entry.value;
          // 根据索引分配火焰图标类型，前5条显示火焰图标
          String iconType = 'none';
          if (index < 5) {
            iconType = ['red', 'orange', 'green', 'brown', 'blue'][index];
          }
          return _buildNewsItem(news, iconType);
        }).toList(),
      );
    });
  }

  // 新闻条目
  Widget _buildNewsItem(HotNewsModel news, String iconType) {
    return Obx(() {
      // 检查当前新闻是否已读
      bool isRead = state.isNewsRead(news.uuid);

      return GestureDetector(
        onTap: () => logic.goToHotDetails(news),
        child: Stack(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFD8D8D8),
                    width: 1.w,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 火焰图标
                  if (iconType != 'none')
                    Padding(
                      padding: EdgeInsets.only(right: 8.w, top: 2.h),
                      child: CustomPaint(
                        size: Size(12.w, 15.h),
                        painter: _FlameIconPainter(iconType),
                      ),
                    ),
                  // 内容区域
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 标题
                        Text(
                          news.title,
                          style: TextStyle(
                            // 已读状态使用较浅的颜色
                            color:
                                isRead ? Color(0xFFA6A6A6) : Color(0xFF3D3D3D),
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            height: 1.54,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        // 来源和日期
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${news.medium}${' ' * 100}${news.publishTime}',
                                style: TextStyle(
                                  color: Color(0xFFA4A4A4),
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                  height: 2.4,
                                ),
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if(isRead)
              Positioned(
                right: 0,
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
}

// 火焰图标绘制器
class _FlameIconPainter extends CustomPainter {
  final String iconType;

  _FlameIconPainter(this.iconType);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 根据类型设置颜色
    switch (iconType) {
      case 'red':
        paint.color = Color(0xFFD81E06);
        break;
      case 'green':
        paint.color = Color(0xFF53D806);
        break;
      case 'brown':
        paint.color = Color(0xFFDD9B7F);
        break;
      case 'blue':
        paint.color = Color(0xFFB7C8FE);
        break;
      case 'orange':
        paint.color = Color(0xFFFF8A1D);
        break;
      default:
        paint.color = Color(0xFFD81E06);
    }

    // 绘制火焰形状路径
    final path = Path();
    path.moveTo(size.width * 0.798, size.height * 0.295);
    path.cubicTo(
      size.width * 0.922, size.height * 0.367,
      size.width, size.height * 0.482,
      size.width, size.height * 0.611,
    );
    path.cubicTo(
      size.width * 0.999, size.height * 0.829,
      size.width * 0.772, size.height * 1.003,
      size.width * 0.493, size.height,
    );
    path.cubicTo(
      size.width * 0.220, size.height * 0.997,
      0, size.height * 0.824,
      0, size.height * 0.609,
    );
    path.cubicTo(
      0, size.height * 0.492,
      size.width * 0.065, size.height * 0.388,
      size.width * 0.168, size.height * 0.316,
    );
    path.cubicTo(
      size.width * 0.187, size.height * 0.300,
      size.width * 0.216, size.height * 0.308,
      size.width * 0.228, size.height * 0.325,
    );
    path.cubicTo(
      size.width * 0.237, size.height * 0.339,
      size.width * 0.251, size.height * 0.357,
      size.width * 0.271, size.height * 0.371,
    );
    path.cubicTo(
      size.width * 0.288, size.height * 0.383,
      size.width * 0.316, size.height * 0.375,
      size.width * 0.319, size.height * 0.358,
    );
    path.cubicTo(
      size.width * 0.333, size.height * 0.280,
      size.width * 0.390, size.height * 0.097,
      size.width * 0.617, size.height * 0.003,
    );
    path.cubicTo(
      size.width * 0.641, size.height * -0.007,
      size.width * 0.669, size.height * 0.008,
      size.width * 0.667, size.height * 0.029,
    );
    path.cubicTo(
      size.width * 0.662, size.height * 0.068,
      size.width * 0.661, size.height * 0.123,
      size.width * 0.680, size.height * 0.171,
    );
    path.lineTo(size.width * 0.798, size.height * 0.295);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 箭头图标绘制器
class _ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFF2E90E7).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.028, size.height * 0.015);
    path.cubicTo(
      size.width * -0.009, size.height * 0.036,
      size.width * -0.009, size.height * 0.069,
      size.width * 0.028, size.height * 0.090,
    );
    path.lineTo(size.width * 0.769, size.height * 0.500);
    path.lineTo(size.width * 0.028, size.height * 0.910);
    path.cubicTo(
      size.width * -0.009, size.height * 0.931,
      size.width * -0.009, size.height * 0.964,
      size.width * 0.028, size.height * 0.985,
    );
    path.cubicTo(
      size.width * 0.065, size.height * 1.005,
      size.width * 0.125, size.height * 1.005,
      size.width * 0.163, size.height * 0.985,
    );
    path.lineTo(size.width * 0.972, size.height * 0.537);
    path.cubicTo(
      size.width * 1.009, size.height * 0.516,
      size.width * 1.009, size.height * 0.484,
      size.width * 0.972, size.height * 0.463,
    );
    path.lineTo(size.width * 0.163, size.height * 0.015);
    path.cubicTo(
      size.width * 0.126, size.height * -0.005,
      size.width * 0.065, size.height * -0.005,
      size.width * 0.028, size.height * 0.015,
    );
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 首页图标绘制器
class _HomeIconPainter extends CustomPainter {
  final bool isActive;
  _HomeIconPainter(this.isActive);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isActive ? Color(0xFF3080F9) : Color(0xFFBBBCBE)
      ..style = PaintingStyle.fill;

    // 绘制房屋图标
    final path = Path();
    path.moveTo(size.width * 0.035, size.height * 0.483);
    path.lineTo(size.width * 0.477, size.height * 0.089);
    path.lineTo(size.width * 0.501, size.height * 0.071);
    path.lineTo(size.width * 0.965, size.height * 0.483);
    path.lineTo(size.width * 0.501, size.height * 0.799);
    path.lineTo(size.width * 0.035, size.height * 0.483);
    path.close();

    canvas.drawPath(path, paint);

    // 绘制底部矩形
    final rect = Path();
    rect.moveTo(size.width * 0.226, size.height * 0.573);
    rect.lineTo(size.width * 0.226, size.height * 0.964);
    path.lineTo(size.width * 0.774, size.height * 0.964);
    rect.lineTo(size.width * 0.774, size.height * 0.573);
    rect.close();

    canvas.drawPath(rect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 订阅图标绘制器
class _SubscribeIconPainter extends CustomPainter {
  final bool isActive;
  _SubscribeIconPainter(this.isActive);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isActive ? Color(0xFF3080F9) : Color(0xFFBBBCBE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.1,
        size.height * 0.2,
        size.width * 0.8,
        size.height * 0.6,
      ),
      Radius.circular(4),
    );
    canvas.drawRRect(rect, paint);

    // 绘制订阅图标的细节
    paint.style = PaintingStyle.fill;
    canvas.drawLine(
      Offset(size.width * 0.3, size.height * 0.45),
      Offset(size.width * 0.7, size.height * 0.45),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.3, size.height * 0.6),
      Offset(size.width * 0.7, size.height * 0.6),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 工具图标绘制器
class _ToolIconPainter extends CustomPainter {
  final bool isActive;
  _ToolIconPainter(this.isActive);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isActive ? Color(0xFF3080F9) : Color(0xFFBBBCBE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // 绘制工具箱图标
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.15,
        size.height * 0.25,
        size.width * 0.7,
        size.height * 0.5,
      ),
      Radius.circular(4),
    );
    canvas.drawRRect(rect, paint);

    // 绘制手柄
    final handlePath = Path();
    handlePath.moveTo(size.width * 0.35, size.height * 0.25);
    handlePath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.15,
      size.width * 0.65,
      size.height * 0.25,
    );
    canvas.drawPath(handlePath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 设置图标绘制器
class _SettingIconPainter extends CustomPainter {
  final bool isActive;
  _SettingIconPainter(this.isActive);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isActive ? Color(0xFF3080F9) : Color(0xFFBBBCBE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // 绘制盾牌形状
    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.1);
    path.lineTo(size.width * 0.8, size.height * 0.25);
    path.lineTo(size.width * 0.8, size.height * 0.6);
    path.cubicTo(
      size.width * 0.8,
      size.height * 0.75,
      size.width * 0.65,
      size.height * 0.85,
      size.width * 0.5,
      size.height * 0.9,
    );
    path.cubicTo(
      size.width * 0.35,
      size.height * 0.85,
      size.width * 0.2,
      size.height * 0.75,
      size.width * 0.2,
      size.height * 0.6,
    );
    path.lineTo(size.width * 0.2, size.height * 0.25);
    path.close();

    canvas.drawPath(path, paint);

    // 绘制对勾
    paint.style = PaintingStyle.fill;
    final checkPath = Path();
    checkPath.moveTo(size.width * 0.35, size.height * 0.5);
    checkPath.lineTo(size.width * 0.45, size.height * 0.6);
    checkPath.lineTo(size.width * 0.65, size.height * 0.4);
    canvas.drawPath(checkPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
