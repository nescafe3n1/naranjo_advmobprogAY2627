import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/cart.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import 'product_detail.dart';

class CartScreen extends StatefulWidget {
  final int userId;

  const CartScreen({super.key, this.userId = 1});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<Cart> _cartFuture;
  final Map<int, int> _quantityOverrides = {};

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  @override
  void didUpdateWidget(covariant CartScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadCart();
  }

  void _loadCart() {
    _cartFuture = CartService().getCartByUserId(widget.userId);
  }

  Future<void> _refreshCart() async {
    setState(() {
      _loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshCart,
        child: FutureBuilder<Cart>(
          future: _cartFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    Center(child: Text('Error: ${snapshot.error}')),
                  ],
                ),
              );
            }

            final cart = snapshot.data;
            if (cart == null || cart.products.isEmpty) {
              return Center(
                child: ListView(
                  shrinkWrap: true,
                  children: const [
                    Center(child: Text('Your cart is empty.')),
                  ],
                ),
              );
            }

          final quantities = {
            for (final product in cart.products)
              product.id: _quantityOverrides[product.id] ?? product.quantity,
          };

          final subtotal = cart.products.fold<double>(
            0,
            (sum, product) => sum + product.price * quantities[product.id]!,
          );

          final discountedTotal = cart.products.fold<double>(
            0,
            (sum, product) =>
                sum +
                product.price *
                    (1 - product.discountPercentage / 100) *
                    quantities[product.id]!,
          );

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.only(top: 8.h, bottom: 12.h),
                      children: [
                        ...cart.products.map((cartProduct) {
                          final quantity = quantities[cartProduct.id]!;
                          return InkWell(
                            onTap: () => _openProduct(cartProduct),
                            borderRadius: BorderRadius.circular(18.r),
                            child: Container(
                              margin: EdgeInsets.only(bottom: 10.h),
                              padding: EdgeInsets.all(8.r),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.grey.shade900 : const Color(0xFFF7F3F2),
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 72.w,
                                    height: 72.h,
                                    decoration: BoxDecoration(
                                      color: isDark ? Colors.grey.shade800 : const Color(0xFFEFECEB),
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16.r),
                                      child: Image.network(
                                        cartProduct.thumbnail,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.image),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cartProduct.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        Text(
                                          '\$${cartProduct.price.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          '${(cartProduct.discountPercentage).toStringAsFixed(0)}% off',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _quantityButton(
                                        icon: Icons.add,
                                        onPressed: () => _changeQuantity(
                                          cartProduct.id,
                                          quantity + 1,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Container(
                                        width: 28.w,
                                        alignment: Alignment.center,
                                        child: Text(
                                          '$quantity',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      _quantityButton(
                                        icon: Icons.remove,
                                        onPressed: quantity > 1
                                            ? () => _changeQuantity(
                                                cartProduct.id,
                                                quantity - 1,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 4.w),
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: const Color(0xFFFF574D),
                                      size: 22.sp,
                                    ),
                                    tooltip: 'Remove from cart',
                                    onPressed: () => _removeProduct(cartProduct),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.only(top: 8.h, bottom: 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal:',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            Text(
                              '\$${subtotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total:',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '\$${discountedTotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF3C94A),
                              foregroundColor: Colors.black,
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: Text(
                              'Confirm Order',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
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
        },
      ),
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 24.w,
      height: 24.h,
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        visualDensity: VisualDensity.compact,
        iconSize: 16.sp,
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }

  void _changeQuantity(int productId, int quantity) {
    setState(() => _quantityOverrides[productId] = quantity);
  }

  Future<void> _removeProduct(CartProduct cartProduct) async {
    await CartService().removeProductFromCart(
      userId: widget.userId,
      productId: cartProduct.id,
    );
    _quantityOverrides.remove(cartProduct.id);
    if (!mounted) return;
    _refreshCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${cartProduct.title} removed from cart'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openProduct(CartProduct cartProduct) async {
    try {
      final product = await ProductService().getProductById(cartProduct.id);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetail(product: product)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open product: $error')),
      );
    }
  }
}