import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bill.dart';

class OrderPage extends StatefulWidget {
  final String docId;
  final String name;
  final String image;
  final String price;
  const OrderPage({
    super.key,
    required this.docId,
    required this.name,
    required this.price,
    required this.image,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  String _phone = '';
  bool _loading = false;
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  // =======  ฟังก์ชันกดปุ่ม =======
  void _onNumber(String digit) {
    if (_phone.length < 10) {
      setState(() => _phone += digit);
    }
  }

  void _onBackspace() {
    if (_phone.isNotEmpty) {
      setState(() => _phone = _phone.substring(0, _phone.length - 1));
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  double _parsePrice(String priceStr) {
    // เอาเฉพาะตัวเลขและจุด (ลบ comma ด้วย) แล้วแปลงเป็น double
    final cleaned = priceStr
        .replaceAll(',', '')
        .replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  Future<void> _submit() async {
    if (_phone.length != 10 || !_phone.startsWith('0')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณากรอกเบอร์ให้ถูกต้อง (10 หลัก และเริ่มต้นด้วย 0)'),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    final phone = _phone.trim(); // ใช้ _phone ที่กดจากปุ่ม
    final originalPrice = _parsePrice(widget.price);

    final userRef = FirebaseFirestore.instance.collection('users').doc(phone);
    final orderRef = FirebaseFirestore.instance.collection('orders').doc();

    final productRef = FirebaseFirestore.instance
        .collection('product')
        .doc(widget.docId);

    int latestScore = 0;
    double finalPrice = originalPrice;

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        final productSnap = await transaction.get(productRef);
        if (!productSnap.exists) {
          throw Exception('สินค้าไม่พบในระบบ');
        }

        int currentAmount = productSnap.data()?['amount'] ?? 0;
        int newAmount = currentAmount - 1; // ลดจำนวน 1 ชิ้น
        if (newAmount <= 0) {
          // ถ้าเหลือ 0 แจ้งเตือน
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('สินค้าเหลือ 0 ชิ้น')));
          newAmount = 0; // ป้องกันค่าติดลบ
        }

        transaction.update(productRef, {'amount': newAmount});
        int currentScore = 0;
        if (userSnap.exists) {
          final s = userSnap.data()?['score'];
          if (s is int)
            currentScore = s;
          else if (s is String)
            currentScore = int.tryParse(s) ?? 0;
        }

        int newScore = currentScore + 1;
        latestScore = newScore; // เก็บคะแนนล่าสุดหลังอัปเดต

        if (newScore >= 10) {
          finalPrice = originalPrice * 0.95; // ส่วนลด 5%
          newScore = 0; // รีเซ็ตคะแนน
        } else {
          finalPrice = originalPrice; // ราคาปกติ
        }

        transaction.set(userRef, {
          'phone': phone,
          'score': newScore,
        }, SetOptions(merge: true));
        transaction.set(orderRef, {
          'name': widget.name,
          'price': originalPrice,
          'finalPrice': finalPrice,
          'phone': phone,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      setState(() => _loading = false);

      showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              title: const Text("สั่งซื้อสำเร็จ"),
              content: Text(
                "สินค้า: ${widget.name}\n"
                "ราคาปกติ: ${originalPrice.toStringAsFixed(2)} บาท\n"
                "ราคาชำระจริง: ${finalPrice.toStringAsFixed(2)} บาท\n"
                "คะแนนสะสมล่าสุด: $latestScore\n"
                "เบอร์: $phone",
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => PaymentPage(
                              docId: widget.docId,
                              image: widget.image,
                              name: widget.name,
                              finalPrice: finalPrice,
                            ), // ส่งราคาที่หักส่วนลดแล้ว
                      ),
                    );
                  },

                  child: const Text("ตกลง"),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFB03052),
                  ),
                ),
              ],
            ),
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("เกิดข้อผิดพลาด: $e")));
    }
  }

  Widget _buildKey(
    String text, {
    Color? color,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Colors.grey[200],
            foregroundColor: textColor ?? Colors.black, // ใช้ textColor ถ้ามี
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: onTap,
          child: Text(text, style: const TextStyle(fontSize: 20)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'สั่งซื้อสินค้า',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFB03052),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "สินค้า: ${widget.name}",
              style: const TextStyle(fontSize: 18),
            ),
            // Text("ราคา: ${finalPrice}", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),

            // === กล่องแสดงเบอร์ที่กด ===
            Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _phone.isEmpty ? 'กรุณากดเบอร์โทร' : _phone,
                style: const TextStyle(fontSize: 24, letterSpacing: 2),
              ),
            ),

            const SizedBox(height: 20),

            // === แถวปุ่มตัวเลข ===
            Expanded(
              child: Column(
                children: [
                  for (var row in [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                    ['⌫', '0', 'ยืนยัน'],
                  ])
                    Expanded(
                      child: Row(
                        children:
                            row.map((key) {
                              if (key == '⌫') {
                                return _buildKey('⌫', onTap: _onBackspace);
                              } else if (key == 'ยืนยัน') {
                                return _buildKey(
                                  'ยืนยัน',
                                  color: const Color(0xFFB03052),
                                  textColor: Colors.white,
                                  onTap: _loading ? null : _submit,
                                );
                              } else {
                                return _buildKey(
                                  key,
                                  onTap: () => _onNumber(key),
                                );
                              }
                            }).toList(),
                      ),
                    ),
                ],
              ),
            ),
            if (_loading) const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
