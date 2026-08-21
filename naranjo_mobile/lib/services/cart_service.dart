import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/cart.dart';
import '../models/product.dart';

class CartService {
  // In-memory cart cache per user so that added items persist during the app session
  static final Map<int, Cart> _userCarts = {};

  Future<List<Cart>> getAllCarts() async {
    final response = await http.get(Uri.parse('$host/carts'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List cartsJson = data['carts'] ?? [];
      return cartsJson.map((json) => Cart.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load carts');
    }
  }

  // Enhancement 3: Read the user-cart endpoint documented at:
  // https://dummyjson.com/docs/carts/#carts-user
  // https://dummyjson.com/carts/user/{userId}
  Future<Cart> getCartByUserId(int userId) async {
    if (_userCarts.containsKey(userId)) {
      return _userCarts[userId]!;
    }

    try {
      final response = await http.get(Uri.parse('$host/carts/user/$userId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List cartsJson = data['carts'] ?? [];
        if (cartsJson.isNotEmpty) {
          final cart = Cart.fromJson(cartsJson.first);
          _userCarts[userId] = cart;
          return cart;
        }
      }
    } catch (_) {}

    // If user has no existing cart on DummyJSON, create an empty cart
    final emptyCart = Cart(
      id: userId,
      products: [],
      total: 0.0,
      discountedTotal: 0.0,
      userId: userId,
      totalProducts: 0,
      totalQuantity: 0,
    );
    _userCarts[userId] = emptyCart;
    return emptyCart;
  }

  // Enhancement 3: Add a product using the documented endpoint and payload:
  // https://dummyjson.com/docs/carts/#carts-add
  // https://dummyjson.com/carts/add
  Future<Cart> addProductToCart({
    required int userId,
    required int productId,
    int quantity = 1,
    Product? product,
  }) async {
    // 1. Simulate API POST to DummyJSON
    try {
      await http.post(
        Uri.parse('$host/carts/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'products': [
            {'id': productId, 'quantity': quantity},
          ],
        }),
      );
    } catch (_) {}

    // 2. Ensure current cart for userId is loaded
    Cart currentCart;
    if (_userCarts.containsKey(userId)) {
      currentCart = _userCarts[userId]!;
    } else {
      currentCart = await getCartByUserId(userId);
    }

    final updatedProducts = List<CartProduct>.from(currentCart.products);
    final existingIndex = updatedProducts.indexWhere((p) => p.id == productId);

    if (existingIndex >= 0) {
      final existing = updatedProducts[existingIndex];
      final newQuantity = existing.quantity + quantity;
      final newTotal = existing.price * newQuantity;
      final newDiscounted =
          existing.price * (1 - existing.discountPercentage / 100) * newQuantity;

      updatedProducts[existingIndex] = CartProduct(
        id: existing.id,
        title: existing.title,
        price: existing.price,
        quantity: newQuantity,
        total: newTotal,
        discountPercentage: existing.discountPercentage,
        discountedPrice: newDiscounted,
        thumbnail: existing.thumbnail,
      );
    } else {
      final price = product?.price ?? 0.0;
      final discountPercentage = product?.discountPercentage ?? 0.0;
      final total = price * quantity;
      final discountedPrice = price * (1 - discountPercentage / 100) * quantity;

      updatedProducts.add(
        CartProduct(
          id: productId,
          title: product?.title ?? 'Product #$productId',
          price: price,
          quantity: quantity,
          total: total,
          discountPercentage: discountPercentage,
          discountedPrice: discountedPrice,
          thumbnail: product?.thumbnail ?? '',
        ),
      );
    }

    final total = updatedProducts.fold<double>(0.0, (sum, p) => sum + p.total);
    final discountedTotal =
        updatedProducts.fold<double>(0.0, (sum, p) => sum + p.discountedPrice);
    final totalQuantity =
        updatedProducts.fold<int>(0, (sum, p) => sum + p.quantity);

    final updatedCart = Cart(
      id: currentCart.id,
      products: updatedProducts,
      total: total,
      discountedTotal: discountedTotal,
      userId: userId,
      totalProducts: updatedProducts.length,
      totalQuantity: totalQuantity,
    );

    _userCarts[userId] = updatedCart;
    return updatedCart;
  }

  Future<Cart> removeProductFromCart({
    required int userId,
    required int productId,
  }) async {
    Cart currentCart;
    if (_userCarts.containsKey(userId)) {
      currentCart = _userCarts[userId]!;
    } else {
      currentCart = await getCartByUserId(userId);
    }

    final updatedProducts = List<CartProduct>.from(currentCart.products)
      ..removeWhere((p) => p.id == productId);

    final total = updatedProducts.fold<double>(0.0, (sum, p) => sum + p.total);
    final discountedTotal =
        updatedProducts.fold<double>(0.0, (sum, p) => sum + p.discountedPrice);
    final totalQuantity =
        updatedProducts.fold<int>(0, (sum, p) => sum + p.quantity);

    final updatedCart = Cart(
      id: currentCart.id,
      products: updatedProducts,
      total: total,
      discountedTotal: discountedTotal,
      userId: userId,
      totalProducts: updatedProducts.length,
      totalQuantity: totalQuantity,
    );

    _userCarts[userId] = updatedCart;
    return updatedCart;
  }
}
