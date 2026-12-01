import 'package:flutter/material.dart';
import 'package:stalkbook/config/routes/app_routes.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/styles_manager.dart';
import 'package:stalkbook/core/utility/constant.dart';
import 'package:stalkbook/presentation/pages/messages/select_for_group_chat.dart';
import 'package:stalkbook/presentation/pages/messages/widgets/list_of_messages.dart';

class MessagesPageForMobile extends StatelessWidget {
  const MessagesPageForMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.black,
      appBar: isThatMobile ? buildAppBar(context) : null,
      body: const ListOfMessages(),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: ColorManager.black,
      title: Text(
        'Messages',
        style:
            getMediumStyle(color: Theme.of(context).focusColor, fontSize: 20),
      ),
      iconTheme: IconThemeData(color: Theme.of(context).focusColor),
      actions: [
        IconButton(
          onPressed: () {
            Go(context).push(page: const SelectForGroupChat());
          },
          icon: Icon(
            Icons.add,
            color: Theme.of(context).focusColor,
            size: 30,
          ),
        )
      ],
    );
  }
}
