import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Which Gemini model the app talks to. The customer can switch it from
/// the sidebar — if one model stops answering, another one is one tap away.
class ModelController extends GetxController {
  static const defaultModel = 'gemini-3.5-flash-lite';

  /// Model id -> short label shown in the picker.
  static const models = {
    'gemini-3.5-flash-lite': 'Flash Lite',
    'gemini-3-flash-preview': 'Flash Preview',
    'gemini-3.5-flash': 'Flash',
  };

  final _box = GetStorage();
  final selectedModel = defaultModel.obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _box.read<String>('gemini_model');
    if (saved != null && models.containsKey(saved)) {
      selectedModel.value = saved;
    }
  }

  void selectModel(String id) {
    selectedModel.value = id;
    _box.write('gemini_model', id);
  }
}
