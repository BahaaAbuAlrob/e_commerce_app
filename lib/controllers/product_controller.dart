import 'package:get/get.dart';
import '../data/models/product_model.dart';
import '../data/remote/api_service.dart';

class ProductController extends GetxController {
  var isLoading = true.obs;
  var productList = <ProductModel>[].obs;

  @override
  void onInit() {
    fetchProducts();
    super.onInit();
  }

  void fetchProducts() async {
    try {
      isLoading(true);
      var products = await ApiService.fetchProducts();
      if (products.isNotEmpty) {
        productList.assignAll(products);
      }
    } finally {
      isLoading(false);
    }
  }
}
