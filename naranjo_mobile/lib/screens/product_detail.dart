import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';

class ProductDetail extends StatefulWidget {
  final Product product;

  const ProductDetail({super.key, required this.product});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  bool _isAdding = false;

  Product get product => widget.product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                product.thumbnail,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.image, size: 48.sp),
              ),
            ),
            SizedBox(height: 12.h),
            CustomText(
              text: product.title,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                CustomText(
                  text: '\$${product.price.toStringAsFixed(2)}',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1B738).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: const Color(0xFFF1B738), size: 16.sp),
                      SizedBox(width: 4.w),
                      CustomText(
                        text: product.rating.toStringAsFixed(1),
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            CustomText(text: product.description, fontSize: 14.sp),
            SizedBox(height: 12.h),
            CustomText(text: 'Category: ${product.category}', fontSize: 12.sp),
            SizedBox(height: 8.h),
            CustomText(text: 'Stock: ${product.stock}', fontSize: 12.sp),
            SizedBox(height: 8.h),
            CustomText(
              text: 'Rating: ${product.rating.toStringAsFixed(1)} / 5.0${product.reviews.isNotEmpty ? ' (${product.reviews.length} reviews)' : ''}',
              fontSize: 12.sp,
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isAdding ? null : _addToCart,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(_isAdding ? 'Adding...' : 'Add to cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Enhancement 3: Pass the product id and quantity to DummyJSON's add-cart endpoint with logged in user.
  Future<void> _addToCart() async {
    setState(() => _isAdding = true);
    try {
      final user = await UserService().getUser();
      final userId = user.id > 0 ? user.id : 1;
      await CartService().addProductToCart(
        userId: userId,
        productId: product.id,
        quantity: 1,
        product: product,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${product.title} added to cart')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to add product: $error')));
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }
}
