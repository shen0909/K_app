import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:kapp/routers/routers.dart';
import 'package:kapp/services/biometric_service.dart';
import 'package:kapp/utils/pattern_lock_util.dart';
import 'package:kapp/utils/toast_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lock_method_selection_state.dart';

class LockMethodSelectionLogic extends GetxController {
  final LockMethodSelectionState state = LockMethodSelectionState();

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }
  
  // 选择划线解锁
  void selectPatternLock() async {
    final result = await Get.toNamed(Routers.patternSetup);
    if (result == true) {
      // 设置成功，跳转到主页
      ToastUtil.showSuccess('划线解锁设置成功');
      Get.offAllNamed(Routers.mainTab);
    }
  }
  
  // 选择指纹解锁
  void selectFingerprintLock() async {
    try {
      // 检查设备是否支持指纹识别
      bool isAvailable = await BiometricService.isBiometricAvailable();
      if (!isAvailable) {
        ToastUtil.showError('您的设备不支持指纹登录');
        return;
      }
      
      // 获取可用的生物识别类型
      List<BiometricType> availableBiometrics = await BiometricService.getAvailableBiometrics();
      if (availableBiometrics.isEmpty) {
        ToastUtil.showError('未检测到可用的指纹，请先在系统设置中添加指纹');
        return;
      }
      
      bool authenticated = await BiometricService.authenticateWithBiometrics(
        reason: '请验证指纹以启用指纹解锁功能',
      );
      
      if (authenticated) {
        // 验证成功，启用指纹解锁
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('fingerprint_enabled', true);
        
        // 确保划线解锁已关闭
        await PatternLockUtil.enablePatternLock(false);
        
        ToastUtil.showSuccess('指纹解锁设置成功');
        Get.offAllNamed(Routers.mainTab);
      }
    } catch (e) {
      ToastUtil.showError(e.toString());
    }
  }
} 