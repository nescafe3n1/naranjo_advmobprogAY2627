import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/product.dart';
import '../widgets/custom_text.dart';

// Enhancement 2: Add details page when clicked the card
class ProductDetail extends StatelessWidget {
  final Product product;

  const ProductDetail({super.key, required this.product});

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
                errorBuilder: (_, _, _) => Icon(Icons.image, size: 48.sp),
              ),
            ),
            SizedBox(height: 12.h),
            CustomText(
              text: product.title,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),
            CustomText(
              text: '\$${product.price.toStringAsFixed(2)}',
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
            SizedBox(height: 12.h),
            CustomText(text: product.description, fontSize: 14.sp),
            SizedBox(height: 12.h),
            CustomText(text: 'Category: ${product.category}', fontSize: 12.sp),
            SizedBox(height: 8.h),
            CustomText(text: 'Stock: ${product.stock}', fontSize: 12.sp),
          ],
        ),
      ),
    );
  }
}
