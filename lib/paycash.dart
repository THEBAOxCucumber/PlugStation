import 'package:flutter/material.dart';

class CashInputPage extends StatefulWidget {
  final String image;
  final String name;
  final double price;
  // ควรส่งราคาเป็น double เพื่อคำนวณง่าย

  const CashInputPage({
    super.key,
    required this.name,
    required this.price,
    required this.image,
  });

  @override
  State<CashInputPage> createState() => _CashInputPageState();
}

class _CashInputPageState extends State<CashInputPage> {
  double _paid = 0;

  void _addCash(double amount) {
    setState(() => _paid += amount);
  }

  void _confirm() {
    if (_paid < widget.price) {
      final short = widget.price - _paid;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เงินยังขาด ${short.toStringAsFixed(2)} บาท')),
      );
      return;
    }
    final change = _paid - widget.price;

    // แสดงผลการทอน แล้วไปหน้า OrderPage
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('ชำระเงินสดสำเร็จ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //  แสดงรูปสินค้า
                Image.asset(widget.image, height: 150, fit: BoxFit.cover),
                const SizedBox(height: 12),

                Text(
                  'สินค้า: ${widget.name}',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  'ราคาสินค้า: ${widget.price.toStringAsFixed(2)} บาท',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  'ชำระมา: ${_paid.toStringAsFixed(2)} บาท',
                  style: const TextStyle(fontSize: 16),
                ),
                const Divider(),

                Text(
                  change > 0
                      ? 'เงินทอน: ${change.toStringAsFixed(2)} บาท'
                      : 'ชำระพอดี ไม่มีเงินทอน',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color:
                        change > 0
                            ? const Color(0xFF30B061)
                            : const Color(0xFF3067B0),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed:
                    () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text("ตกลง"),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB03052),
                ),
              ),
            ],
          ),
    );
  }

  Widget _cashButton(double value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            backgroundColor: const Color(0xFFB03052),
            foregroundColor: Colors.white, // สีตัวอักษร
          ),
          onPressed: () => _addCash(value),
          child: Text(
            '${value.toInt()}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final short = widget.price - _paid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ชำระเงินสด', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFB03052),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'สินค้า: ${widget.name}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'ราคาสินค้า: ${widget.price.toStringAsFixed(2)} บาท',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            Text(
              'ยอดชำระ: ${_paid.toStringAsFixed(2)} บาท',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              short > 0
                  ? 'เงินยังขาด ${short.toStringAsFixed(2)} บาท'
                  : 'เกิน ${(-short).toStringAsFixed(2)} บาท (จะทอน)',
              style: TextStyle(
                fontSize: 16,
                color:
                    short > 0
                        ? const Color(0xFFB03030)
                        : const Color(0xFF30B061),
              ),
            ),
            const SizedBox(height: 20),

            // ปุ่มเงินสด
            Expanded(
              child: Column(
                children: [
                  for (var row in [
                    [1, 5, 10],
                    [20, 100, 500],
                    [1000],
                  ])
                    Expanded(
                      child: Row(
                        children:
                            row.map((v) => _cashButton(v.toDouble())).toList(),
                      ),
                    ),
                ],
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF30B061),
                foregroundColor: Colors.white, // สีตัวอักษร
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _confirm,
              child: const Text('ยืนยันการชำระ'),
            ),
          ],
        ),
      ),
    );
  }
}
