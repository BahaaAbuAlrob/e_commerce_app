import 'package:get/get.dart';
import '../data/models/cart_model.dart';
import '../data/local/db_helper.dart';

class CartController extends GetxController {
  var cartItems = <CartModel>[].obs;
  var totalPrice = 0.0.obs;

  final DbHelper _dbHelper = DbHelper();

  @override
  void onInit() {
    getCartItems();
    super.onInit();
  }

  void getCartItems() async {
    final items = await _dbHelper.getAllProducts();
    cartItems.assignAll(items);
    calculateTotal();
  }

  void addToCart(CartModel item) async {
    int index = cartItems.indexWhere((element) => element.title == item.title);
    if (index >= 0) {
      cartItems[index].quantity++;
      await _dbHelper.updateQuantity(cartItems[index]);
    } else {
      int id = await _dbHelper.insertProduct(item);
      item.id = id;
      cartItems.add(item);
    }
    getCartItems();
  }

  void deleteFromCart(int id) async {
    await _dbHelper.deleteProduct(id);
    getCartItems();
  }

  void updateQuantity(CartModel item, int newQuantity) async {
    if (newQuantity <= 0) {
      deleteFromCart(item.id!);
    } else {
      item.quantity = newQuantity;
      await _dbHelper.updateQuantity(item);
      getCartItems();
    }
  }

  void calculateTotal() {
    double total = 0.0;
    for (var item in cartItems) {
      total += item.price * item.quantity;
    }
    totalPrice.value = total;
  }
}
