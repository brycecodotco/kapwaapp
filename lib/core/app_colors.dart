import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFFBF4EC);       // Warm soft cream
  static const surface = Color(0xFFFFFDF9);          // Crisp warm ivory card
  static const surfaceTan = Color(0xFFF2E2D2);       // Soft morena/almond tint
  static const border = Color(0xFFE6D0BC);           // Gentle sand border

  static const primaryBrown = Color(0xFF8D5524);     // Rich Kayumanggi brown
  static const caramel = Color(0xFFC68642);          // Warm caramel
  static const goldenTan = Color(0xFFE5B273);        // Lively golden-tan CTA
  static const cocoaText = Color(0xFF3E2618);        // Warm espresso body text
  static const mutedBrown = Color(0xFF7E5F4B);       // Soft label text
  static const placeholderBrown = Color(0xFFA88D77); // Light warm placeholder (not black!)

  static const successOlive = Color(0xFF4C8055);
  static const errorBrick = Color(0xFFC44D3D);
  static const infoTeal = Color(0xFF3D7D7A);
  static const tutorIndigo = Color(0xFF5D6494);

  static Color categoryColor(String category) {
    switch (category) {
      case 'Cleaning':
        return infoTeal;
      case 'Repairs':
        return caramel;
      case 'Delivery':
        return errorBrick;
      default:
        return tutorIndigo;
    }
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'Completed':
      case 'Released':
        return successOlive;
      case 'In Progress':
      case 'Accepted':
      case 'Held':
        return infoTeal;
      case 'Awaiting Confirmation':
        return caramel;
      case 'Removed':
      case 'Suspended':
        return errorBrick;
      default:
        return primaryBrown;
    }
  }
}