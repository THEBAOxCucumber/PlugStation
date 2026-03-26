import 'package:flutter/material.dart';
import 'order.dart';
import 'paycash.dart';

class PaymentPage extends StatelessWidget {
  final String name;
  final String docId;
  final double finalPrice;
  final String image; // ตัวอย่างรูปสินค้า

  const PaymentPage({
    super.key,
    required this.name,
    required this.docId,
    required this.finalPrice,
    required this.image,
  });

  void _payCash(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => OrderPage(
              docId: docId,
              name: name,
              price: finalPrice.toStringAsFixed(2),
              image: image,
            ),
      ),
    );
  }

  void _payPromptPay(BuildContext context) {
    // โชว์ dialog แทนการจ่ายจริง
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('พร้อมเพย์'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('สินค้า: $name', style: const TextStyle(fontSize: 18)),
                Text(
                  'ยอดชำระ: ${finalPrice.toStringAsFixed(2)} บาท',
                  style: const TextStyle(fontSize: 18),
                ),
                const Image(image: AssetImage('images/S__62676994.jpg')),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // ปิด QR dialog ก่อน
                  // แสดง dialog ชำระสำเร็จ
                  showDialog(
                    context: context,
                    builder:
                        (_) => AlertDialog(
                          title: const Text('ชำระเงินสำเร็จ'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // แสดงรูปสินค้าที่ซื้อ
                              Image.asset(
                                image,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'คุณได้ซื้อ: $name',
                                style: const TextStyle(fontSize: 18),
                              ),
                              Text(
                                'ยอดชำระ: ${finalPrice.toStringAsFixed(2)} บาท',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed:
                                  () => Navigator.popUntil(
                                    context,
                                    (route) => route.isFirst,
                                  ),
                              child: const Text("ตกลง"),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFB03052),
                              ),
                            ),
                          ],
                        ),
                  );
                },
                child: const Text('เสร็จสิ้น'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB03052),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'เลือกวิธีชำระเงิน',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFB03052),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // แสดงรูปสินค้า
            Image.asset(image, height: 300, fit: BoxFit.cover),

            const SizedBox(height: 20),
            Text('สินค้า: $name', style: const TextStyle(fontSize: 18)),
            Text(
              'ราคาที่ต้องชำระ: ${finalPrice.toStringAsFixed(2)} บาท',
              style: const TextStyle(fontSize: 18, color: Colors.red),
            ),
            const SizedBox(height: 40),

            // ปุ่มเงินสด
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 48, 176, 106),
                foregroundColor: Colors.white, // สีตัวอักษร
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => CashInputPage(
                          name: name,
                          price: finalPrice,
                          image: image,
                        ),
                  ),
                );
              },
              child: const Text('ชำระด้วยเงินสด'),
            ),

            const SizedBox(height: 20),

            // ปุ่มพร้อมเพย์
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 48, 103, 176),
                foregroundColor: Colors.white, // สีตัวอักษร
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () => _payPromptPay(context),
              child: const Text('ชำระด้วยพร้อมเพย์'),
            ),
          ],
        ),
      ),
    );
  }
}
