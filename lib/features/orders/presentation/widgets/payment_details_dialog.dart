import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for TextInputFormatter
import 'package:mini_order_management_app/features/orders/data/models/order_item.dart';
import 'package:mini_order_management_app/features/orders/data/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_order_management_app/features/orders/presentation/providers/order_list_notifier.dart';

class PaymentDetailsDialog extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> selectedItems;

  const PaymentDetailsDialog({super.key, required this.selectedItems});

  @override
  ConsumerState<PaymentDetailsDialog> createState() =>
      _PaymentDetailsDialogState();
}

class _PaymentDetailsDialogState extends ConsumerState<PaymentDetailsDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _tipController = TextEditingController();

  @override
  void dispose() {
    _discountController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  Widget _buildPaymentOption(IconData icon, String label) {
    return Container(
      width: 60, // Fixed width for all options
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 5),
          Text(label),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double baseAmount = widget.selectedItems.fold(
      0.0,
      (sum, item) =>
          sum + (int.parse(item['price'].replaceAll('₹', '')) * item['qty']),
    );

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Payment Details',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: const Text(
                      'Dine In',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                  Row(
                    children: [
                      const Text('Credit'),
                      Checkbox(value: false, onChanged: (value) {}),
                    ],
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8.0),
                ),
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Amount Payable',
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    Text(
                      '₹${baseAmount.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Select Payment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPaymentOption(Icons.money, 'Cash'),
                  _buildPaymentOption(Icons.credit_card, 'Card'),
                  _buildPaymentOption(Icons.phone_android, 'UPI'),
                  _buildPaymentOption(Icons.credit_card_outlined, 'Credit'),
                  _buildPaymentOption(Icons.account_balance, 'Paytm'),
                  _buildPaymentOption(Icons.more_horiz, 'Other'),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Item(s)'),
                  Text(widget.selectedItems.length.toString()),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Qty'),
                  Text(
                    widget.selectedItems
                        .fold(0, (sum, item) => sum + item['qty'] as int)
                        .toString(),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('IGST (2.5%)'),
                  Text('₹${(baseAmount * 0.025).toStringAsFixed(2)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('SCST (2.5%)'),
                  Text('₹${(baseAmount * 0.025).toStringAsFixed(2)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tax'),
                  Text('₹${(baseAmount * 0.05).toStringAsFixed(2)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Add Discount %'),
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      controller: _discountController,
                      decoration: InputDecoration(
                        hintText: '₹0.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        errorStyle: const TextStyle(color: Colors.red),
                      ),
                      textAlign: TextAlign.right,
                      keyboardType:
                          TextInputType.number, // Ensure numeric input
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'^[0-9.]*')),
                      ], // Allow only numbers and a decimal point
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (double.tryParse(value) == null) {
                            return 'Invalid';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Add Tip/Clarity'),
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      controller: _tipController,
                      decoration: InputDecoration(
                        hintText: '₹0.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        errorStyle: const TextStyle(color: Colors.red),
                      ),
                      textAlign: TextAlign.right,
                      keyboardType:
                          TextInputType.number, // Ensure numeric input
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'^[0-9.]*')),
                      ], // Allow only numbers and a decimal point
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (double.tryParse(value) == null) {
                            return 'Invalid';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.grey, thickness: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Grand Total'),
                  Text('₹${(baseAmount * 1.05).toStringAsFixed(2)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Complimentary Bill'),
                  Checkbox(value: false, onChanged: (value) {}),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newOrder = Order(
                customerName: 'Test Customer',
                orderId: DateTime.now().millisecondsSinceEpoch.toString(),
                orderStatus: 'Pending',
                total: baseAmount * 1.05,
                dateTime: DateTime.now(),
                items: widget.selectedItems
                    .map(
                      (item) => OrderItem(
                        name: item['name'],
                        quantity: item['qty'],
                        price: double.parse(item['price'].replaceAll('₹', '')),
                      ),
                    )
                    .toList(),
              );
              ref.read(orderListProvider.notifier).addOrder(newOrder);
              Navigator.of(context).pop();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF5A623),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          child: const Text('Pay', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}
