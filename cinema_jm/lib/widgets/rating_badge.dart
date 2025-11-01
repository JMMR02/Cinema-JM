import 'package:flutter/material.dart';

class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final bg = value >= 7.5
        ? Colors.green
        : (value >= 5 ? Colors.orange : Colors.redAccent);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: ShapeDecoration(
        color: bg.withOpacity(.15),
        shape: StadiumBorder(side: BorderSide(color: bg, width: 1)),
      ),
      child: Text(
        value.toStringAsFixed(1),
        style: TextStyle(color: bg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
