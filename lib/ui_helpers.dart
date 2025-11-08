import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isTotal;
  final NumberFormat fmt;

  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    required this.fmt,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: isTotal ? 18 : 16,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.w500)),
          Text(fmt.format(value),
              style: TextStyle(
                  fontSize: isTotal ? 18 : 16,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}

class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  const ResponsiveRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return isWide
        ? Row(children: children)
        : Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children
          .map((w) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: w,
      ))
          .toList(),
    );
  }
}
