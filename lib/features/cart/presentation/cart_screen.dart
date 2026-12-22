import 'package:material_ui/material_ui.dart';

/// Placeholder for the Cart tab. The real screen comes in the cart feature.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: Center(child: Text('Cart'))),
    );
  }
}
