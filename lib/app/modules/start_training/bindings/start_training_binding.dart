import 'package:get/get.dart';

import '../../../data/providers/storage_provider.dart';
import '../../../data/repository/database_repository.dart';
import '../controllers/start_training_controller.dart';

class StartTrainingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StartTrainingController>(
      () => StartTrainingController(
        repository: DatabaseRepository(storage: StorageProvider()),
      ),
      fenix: true,
    );
  }
}
