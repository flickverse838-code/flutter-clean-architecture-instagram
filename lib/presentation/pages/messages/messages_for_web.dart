import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:stalkbook/core/resources/assets_manager.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/styles_manager.dart';
import 'package:stalkbook/core/utility/injector.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/user_personal_info.dart';
import 'package:stalkbook/domain/entities/sender_info.dart';
import 'package:stalkbook/presentation/cubit/firestoreUserInfoCubit/message/bloc/message_bloc.dart';
import 'package:stalkbook/presentation/pages/messages/widgets/chat_messages.dart';
import 'package:stalkbook/presentation/pages/messages/widgets/list_of_messages.dart';
import 'package:stalkbook/presentation/widgets/global/circle_avatar_image/circle_avatar_of_profile_image.dart';

class MessagesForWeb extends StatefulWidget {
  final UserPersonalInfo? selectedTextingUser;

  const MessagesForWeb({super.key, this.selectedTextingUser});

  @override
  State<MessagesForWeb> createState() => _MessagesForWebState();
}

class _MessagesForWebState extends State<MessagesForWeb> {
  late UserPersonalInfo? selectedTextingUser;
  late SenderInfo senderInfo;

  @override
  initState() {
    selectedTextingUser = widget.selectedTextingUser;
    if (selectedTextingUser != null) {
      senderInfo = SenderInfo(
          receiversInfo: [selectedTextingUser!],
          receiversIds: [selectedTextingUser!.userId]);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ColorManager.black,
      child: Center(
        child: SizedBox(
          width: 950,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorManager.black,
                border: Border.all(
                  color: ColorManager.darkGray,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Row(
                children: [
                  messages(),
                  chatting(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget chatting() {
    if (selectedTextingUser == null) {
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "No chat selected",
              style: getMediumStyle(color: ColorManager.white),
            ),
          ],
        ),
      );
    } else {
      return Expanded(
        child: Column(
          children: [
            appBarOfChatting(),
            Expanded(child: chatMessages()),
          ],
        ),
      );
    }
  }

  Widget chatMessages() {
    return BlocProvider<MessageBloc>(
      create: (context) => injector<MessageBloc>(),
      child: ChatMessages(messageDetails: senderInfo),
    );
  }

  Container appBarOfChatting() {
    bool isThatGroup = senderInfo.lastMessage?.isThatGroup ?? false;

    return Container(
      height: 70,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorManager.darkGray,
            width: 1.0,
          ),
        ),
      ),
      child: selectedTextingUser != null
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 25),
                    if (isThatGroup) ...[
                      Padding(
                        padding:
                            const EdgeInsetsDirectional.only(top: 15, end: 12),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              top: -4,
                              left: 5,
                              child: CircleAvatarOfProfileImage(
                                bodyHeight: 330,
                                userInfo: senderInfo.receiversInfo![0],
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: CircleAvatarOfProfileImage(
                                bodyHeight: 330,
                                userInfo: senderInfo.receiversInfo![1],
                              ),
                            ),
                          ],
                        ),
                      )
                    ] else ...[
                      CircleAvatarOfProfileImage(
                        bodyHeight: 350,
                        userInfo: senderInfo.receiversInfo![0],
                      ),
                    ],
                    const SizedBox(width: 15),
                    Flexible(child: buildText()),
                  ],
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      IconsAssets.phone,
                      height: 27,
                      colorFilter: ColorFilter.mode(
                          Theme.of(context).focusColor, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 20),
                    SvgPicture.asset(
                      IconsAssets.videoPoint,
                      height: 25,
                      colorFilter: ColorFilter.mode(
                          Theme.of(context).focusColor, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 25),
                  ],
                ),
              ],
            )
          : null,
    );
  }

  Widget buildText() {
    bool isThatGroup = senderInfo.lastMessage?.isThatGroup ?? false;
    List<UserPersonalInfo> receiverInfo = senderInfo.receiversInfo!;
    if (isThatGroup) {
      return Text(
        "${receiverInfo[0].name}, ${receiverInfo[1].name}${receiverInfo.length > 2 ? ", ..." : ""}",
        overflow: TextOverflow.ellipsis,
        style: getNormalStyle(color: Theme.of(context).focusColor),
      );
    }

    final user = receiverInfo.first;
    return Row(
      children: [
        Flexible(
          child: Text(
            '@${user.userName}',
            overflow: TextOverflow.ellipsis,
            style: getNormalStyle(color: Theme.of(context).focusColor),
          ),
        ),
        _verifiedBadge(user),
      ],
    );
  }

  Widget _verifiedBadge(UserPersonalInfo user) {
    final color = switch (user.verifiedBadgeColor.toLowerCase()) {
      'green' => ColorManager.primaryGreen,
      'white' => ColorManager.white,
      'golden' => const Color(0xFFFFD700),
      _ => null,
    };
    if (color == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 5),
      child: Icon(Icons.verified, color: color, size: 16),
    );
  }

  Container messages() {
    return Container(
      width: 350,
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(
            color: ColorManager.darkGray,
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        children: [
          appBarOfMessages(),
          Flexible(
            child: SingleChildScrollView(
              child: ListOfMessages(
                selectChatting: selectChatting,
                additionalUser: selectedTextingUser,
                freezeListView: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void selectChatting(SenderInfo userInfo) {
    setState(() {
      selectedTextingUser = null;
      selectedTextingUser = userInfo.receiversInfo![0];
      senderInfo = userInfo;
    });
  }

  Container appBarOfMessages() {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorManager.darkGray,
            width: 1.0,
          ),
        ),
      ),
      child: Center(
        child: Text('Messages',
            style: getMediumStyle(color: ColorManager.white, fontSize: 17)),
      ),
    );
  }
}
