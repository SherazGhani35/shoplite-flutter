import 'package:shoplite/features/products/domain/entities/product.dart';

// Builds a Product where only the fields under test change.
Product buildProduct({
  int priceCents = 999,
  double discountPercentage = 10.48,
  AvailabilityStatus availabilityStatus = AvailabilityStatus.inStock,
}) {
  return Product(
    id: 1,
    title: 'Test product',
    description: 'Description',
    category: 'beauty',
    priceCents: priceCents,
    discountPercentage: discountPercentage,
    rating: 4.5,
    stock: 10,
    brand: null,
    availabilityStatus: availabilityStatus,
    thumbnail: 'thumb.png',
    images: const [],
    shippingInformation: 'Ships in 1 week',
    warrantyInformation: '1 year warranty',
    returnPolicy: '30 days return policy',
    reviews: const [],
  );
}
