import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final RxBool hasInternet = true.obs;

  Future<ConnectivityService> init() async {
    final result = await Connectivity().checkConnectivity();
    hasInternet.value = result != ConnectivityResult.none;

    Connectivity().onConnectivityChanged.listen((result) {
      hasInternet.value = result != ConnectivityResult.none;
    });

    return this;
  }
}
