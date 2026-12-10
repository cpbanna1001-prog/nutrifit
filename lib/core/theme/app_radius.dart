import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const double badge = 10;
  static const double field = 14;
  static const double button = 14;
  static const double card = 18;
  static const double large = 24;
  static const double pill = 999;

  static BorderRadius get badgeRadius => BorderRadius.circular(badge);
  static BorderRadius get fieldRadius => BorderRadius.circular(field);
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get largeRadius => BorderRadius.circular(large);
  static BorderRadius get pillRadius => BorderRadius.circular(pill);
}
