import 'package:flutter/material.dart';
import 'package:zeymora/utils/enums.dart';

class AppConfig {
  static const appName = "Zeymora";
  static const bundleId = "com.zemyora.user";
  static const designWidth = 402;
  static const designHeight = 874;

  static final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
  GlobalKey bottomNavigationKey = GlobalKey();
  static bool isDebugMode = true;

  static EnumBuildEnvironment server = EnumBuildEnvironment.dg;
}
