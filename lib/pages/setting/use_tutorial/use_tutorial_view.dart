import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kapp/styles/colors.dart';
import 'package:kapp/styles/image_resource.dart';
import 'package:kapp/widgets/custom_app_bar.dart';
import 'package:kapp/widgets/markdown_message_widget.dart';

import 'use_tutorial_logic.dart';
import 'use_tutorial_state.dart';

class UseTutorialPage extends StatelessWidget {
  UseTutorialPage({Key? key}) : super(key: key);

  final UseTutorialLogic logic = Get.put(UseTutorialLogic());
  final UseTutorialState state = Get
      .find<UseTutorialLogic>()
      .state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FYColors.color_F5F5F5,
      appBar: FYAppBar(title: '使用教程'),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 48.h,
            // width: double.infinity,
            color: FYColors.whiteColor,
            alignment: Alignment.bottomLeft,
            padding: EdgeInsets.only(left: 30.w),
            child: _buildTabItem('基础功能', 0),
          ),
          Container(
            padding: EdgeInsets.only(left: 70.w),
            alignment: Alignment.bottomLeft,
            child: CustomPaint(
              size: Size(6.w, 4.h),
              painter: _TrianglePainter(color: FYColors.color_3361FE),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: _buildBasicFunctions(),
            ),
          ),
        ],
      ),
    );
  }

  // 单个标签项
  Widget _buildTabItem(String title, int index) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            color: FYColors.color_3361FE,
          ),
        ),
        SizedBox(height: 5.h),
        Container(
          width: 80.w,
          height: 2.h,
          decoration: BoxDecoration(
            color: FYColors.color_3361FE,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(1.r),
              topRight: Radius.circular(1.r),
            ),
          ),
        ),
      ],
    );
  }

  // // 基础功能教程
  Widget _buildBasicFunctions() {
    return Obx(() {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: MarkdownMessageWidget(content: state.tutorialContent.value, isShowName: false,isAI: false,isUser: false,),
      );
    });
  }
}

// 三角形画笔
class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    // 顶点在中间底部（尖尖）
    path.moveTo(size.width / 2, size.height);
    // 左上角
    path.lineTo(0, 0);
    // 右上角
    path.lineTo(size.width, 0);
    // 闭合路径
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
