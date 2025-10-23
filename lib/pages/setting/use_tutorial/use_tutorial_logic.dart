import 'package:get/get.dart';
import 'package:kapp/utils/toast_util.dart';

import '../../../cache/business_cache_service.dart';
import '../../../utils/dialog_utils.dart';
import 'use_tutorial_state.dart';

class UseTutorialLogic extends GetxController {
  final UseTutorialState state = UseTutorialState();

  @override
  void onReady() {
    // TODO: implement onReady
    super.onReady();
    getTutorialContent();
  }

  @override
  void onClose() {
    // TODO: implement onClose
    super.onClose();
  }

  Future<void> getTutorialContent() async {
    DialogUtils.showLoading();
    final result = await BusinessCacheService.instance.getTutorialContentWithCache();
    DialogUtils.hideLoading();
    if(result != null) {
      state.tutorialContent.value = result['content'];
    }
  }
}
