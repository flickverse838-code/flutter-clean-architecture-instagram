import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:stalkbook/core/resources/assets_manager.dart';
import 'package:stalkbook/presentation/screens/web_screen_layout.dart';

class AppLogo extends StatelessWidget {
  final bool enableOnTapForWeb;
  final double size;

  const AppLogo({
    super.key,
    this.enableOnTapForWeb = false,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: enableOnTapForWeb
            ? () => Get.offAll(const WebScreenLayout())
            : null,
        child: Image.asset(
          IconsAssets.stalkBookLogo,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      );
}
