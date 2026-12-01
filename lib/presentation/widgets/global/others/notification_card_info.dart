import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:stalkbook/config/routes/app_routes.dart';
import 'package:stalkbook/config/routes/customRoutes/hero_dialog_route.dart';
import 'package:stalkbook/core/functions/date_of_now.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/strings_manager.dart';
import 'package:stalkbook/core/resources/styles_manager.dart';
import 'package:stalkbook/core/utility/constant.dart';
import 'package:stalkbook/core/utility/injector.dart';
import 'package:stalkbook/data/models/child_classes/notification.dart';
import 'package:stalkbook/presentation/cubit/firestoreUserInfoCubit/message/bloc/message_bloc.dart';
import 'package:stalkbook/presentation/pages/messages/chatting_page.dart';
import 'package:stalkbook/presentation/pages/profile/widgets/which_profile_page.dart';
import 'package:stalkbook/presentation/widgets/global/custom_widgets/custom_network_image_display.dart';
import 'package:stalkbook/presentation/widgets/global/custom_widgets/get_post_info.dart';

class NotificationCardInfo extends StatefulWidget {
  final CustomNotification notificationInfo;
  const NotificationCardInfo({super.key, required this.notificationInfo});

  @override
  State<NotificationCardInfo> createState() => _NotificationCardInfoState();
}

class _NotificationCardInfoState extends State<NotificationCardInfo> {
  late String profileImage;

  @override
  void initState() {
    profileImage = widget.notificationInfo.personalProfileImageUrl;
    super.initState();
  }

  @override
  void didChangeDependencies() {
    if (profileImage.isNotEmpty) {
      precacheImage(NetworkImage(profileImage), context);
    }
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(covariant NotificationCardInfo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notificationInfo.personalProfileImageUrl !=
        widget.notificationInfo.personalProfileImageUrl) {
      profileImage = widget.notificationInfo.personalProfileImageUrl;
      if (profileImage.isNotEmpty) {
        precacheImage(NetworkImage(profileImage), context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reformatDate =
        DateReformat.oneDigitFormat(widget.notificationInfo.time);
    return InkWell(
      onTap: () async {
        if (widget.notificationInfo.isThatMessage) {
          await Go(context).push(
            page: BlocProvider<MessageBloc>(
              create: (context) => injector<MessageBloc>(),
              child: ChattingPage(
                chatUid: widget.notificationInfo.chatId.isNotEmpty
                    ? widget.notificationInfo.chatId
                    : widget.notificationInfo.postId,
                isThatGroup: widget.notificationInfo.isThatGroup,
              ),
            ),
          );
        } else if (widget.notificationInfo.isThatPost) {
          await _openPost(context);
        } else {
          await Go(context).push(
              page: WhichProfilePage(userId: widget.notificationInfo.senderId),
              withoutRoot: false);
        }
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(
            start: 15, top: 15, end: 15, bottom: !isThatMobile ? 5 : 0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: ColorManager.customGrey,
              backgroundImage: profileImage.isNotEmpty
                  ? CachedNetworkImageProvider(profileImage,
                      maxWidth: 165, maxHeight: 165)
                  : null,
              radius: 25,
              child: profileImage.isEmpty
                  ? Icon(
                      Icons.person,
                      color: ColorManager.white,
                      size: 25,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(
                      text: "${widget.notificationInfo.personalUserName} ",
                      style: getMediumStyle(
                          color: ColorManager.white, fontSize: 14),
                    ),
                    TextSpan(
                      text: "${widget.notificationInfo.text} ",
                      style: getNormalStyle(color: ColorManager.white),
                    ),
                    TextSpan(
                      text: reformatDate,
                      style: getNormalStyle(color: ColorManager.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (widget.notificationInfo.isThatPost &&
                widget.notificationInfo.postImageUrl.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _openPost(context);
                },
                child: NetworkDisplay(
                  url: widget.notificationInfo.postImageUrl,
                  height: 45,
                  width: 45,
                  cachingHeight: 90,
                  cachingWidth: 90,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPost(BuildContext context) async {
    final appBarText = widget.notificationInfo.isThatLike
        ? StringsManager.post.tr
        : StringsManager.comments.tr;
    if (isThatMobile) {
      await Go(context).push(
        page: GetsPostInfoAndDisplay(
          postId: widget.notificationInfo.postId,
          appBarText: appBarText,
        ),
      );
    } else {
      await Navigator.of(context).push(HeroDialogRoute(
        builder: (context) => GetsPostInfoAndDisplay(
          postId: widget.notificationInfo.postId,
          appBarText: appBarText,
          fromHeroRoute: true,
        ),
      ));
    }
  }
}
