import 'package:flutter/material.dart';

/// Çamaşır sayacı widget'ı
/// Ana sayfa AppBar'da hızlı gösterim için
class LaundryCounterWidget extends StatelessWidget {
  final int count;
  final int total;

  const LaundryCounterWidget({
    super.key,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Dolapında $count kıyafet çamaşırda bulunuyor. '
              '(Toplam: $total)',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: Stack(
        children: [
          const Icon(
            Icons.local_laundry_service,
            color: Colors.blue,
            size: 28,
          ),
          // Sayı göstergesi
          if (count > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Center(
                  child: Text(
                    count > 9 ? '9+' : count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
