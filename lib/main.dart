import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Product Billing System',
      home: ProductBillingScreen(),
    );
  }
}

class ProductBillingScreen extends StatefulWidget {
  const ProductBillingScreen({super.key});
  @override
  State<ProductBillingScreen> createState() => _ProductBillingScreenState();
}

class _ProductBillingScreenState extends State<ProductBillingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _productPriceController = TextEditingController();
  final _quantityController = TextEditingController();

  List<Map<String, dynamic>> products = [];
  double totalBeforeGST = 0.0;
  double gstAmount = 0.0;
  double totalAfterGST = 0.0;

  void _addProduct() {
    if (_formKey.currentState!.validate()) {
      String name = _productNameController.text;
      double price = double.parse(_productPriceController.text);
      int qty = int.parse(_quantityController.text);
      double subtotal = price * qty;

      setState(() {
        products.add({  "name": name, "price": price, "qty": qty, "subtotal": subtotal});

        _calculateBill();
        _productNameController.clear();
        _productPriceController.clear();
        _quantityController.clear();
      });
    }
  }

  void _calculateBill() {
    totalBeforeGST = products.fold(0.0, (sum, item) => sum + item["subtotal"]);
    if (totalBeforeGST > 1000) {
      gstAmount = totalBeforeGST * 0.05;
    } else {
      gstAmount = 0.0;
    }

    totalAfterGST = totalBeforeGST + gstAmount;
  }
  Map<String, dynamic>? getHighestPricedProduct() {
    if (products.isEmpty) return null;
    products.sort((a, b) => b["subtotal"].compareTo(a["subtotal"]));
    return products.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Billing System"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _productNameController,
                    decoration: const InputDecoration(
                      labelText: "Product Name",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Enter product name";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: _productPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Product Price",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Enter price";
                      }
                      if (double.tryParse(value) == null ||
                          double.parse(value) <= 0) {
                        return "Enter valid price > 0";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Quantity",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Enter quantity";
                      }
                      if (int.tryParse(value) == null ||
                          int.parse(value) <= 0) {
                        return "Enter valid quantity > 0";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white,
                    ),
                    onPressed: _addProduct,
                    child: const Text("Add Product"),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Card(
                    child: ListTile(
                      title: Text(product["name"]),
                      subtitle: Text("Price: ₹${product["price"]} ${product["qty"]} = ₹${product["subtotal"]}"),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Text("Total Before GST: ₹$totalBeforeGST", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            Text("GST Amount: ₹$gstAmount", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            Text("Total After GST: ₹$totalAfterGST", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            SizedBox(height: 10)
          ],
        ),
      ),
    );
  }
}