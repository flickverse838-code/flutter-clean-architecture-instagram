import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/strings_manager.dart';
import 'package:stalkbook/core/utility/injector.dart';
import 'package:stalkbook/presentation/cubit/postInfoCubit/post_cubit.dart';
import 'package:stalkbook/presentation/pages/activity/activity_for_mobile.dart';
import 'package:stalkbook/presentation/pages/messages/messages_page_for_mobile.dart';
import 'package:stalkbook/presentation/pages/profile/personal_profile_page.dart';
import 'package:stalkbook/presentation/pages/time_line/all_user_time_line/all_users_time_line.dart';
import 'package:stalkbook/presentation/pages/time_line/my_own_time_line/home_page.dart';
import 'package:stalkbook/presentation/widgets/global/custom_widgets/custom_gallery_display.dart';

class MobileScreenLayout extends StatefulWidget {
  final String userId;
  const MobileScreenLayout(this.userId, {super.key});

  @override
  State<MobileScreenLayout> createState() => _MobileScreenLayoutState();
}

class _MobileScreenLayoutState extends State<MobileScreenLayout> {
  ValueNotifier<bool> playHomeVideo = ValueNotifier(false);
  ValueNotifier<bool> playMainReelVideos = ValueNotifier(false);
  CupertinoTabController controller = CupertinoTabController();

  Future<void> _openPostPicker() async {
    controller.index = 0;
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    await CustomImagePickerPlus.pickFromBoth(context);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: playMainReelVideos,
      builder: (BuildContext context, bool value, _) {
        return CupertinoTabScaffold(
            tabBar: CupertinoTabBar(
                backgroundColor: ColorManager.black,
                activeColor: ColorManager.primaryGreen,
                inactiveColor: ColorManager.white,
                height: 56,
                border: const Border(
                  top: BorderSide(color: ColorManager.darkGray, width: 0.5),
                ),
                onTap: (index) {
                  if (index == 2) unawaited(_openPostPicker());
                },
                items: [
                  navigationBarItem(
                    Icons.home_outlined,
                    StringsManager.home.tr,
                  ),
                  navigationBarItem(
                    Icons.search,
                    StringsManager.search.tr,
                  ),
                  navigationBarItem(
                    Icons.add_box_outlined,
                    StringsManager.post.tr,
                  ),
                  navigationBarItem(
                    Icons.chat_bubble_outline,
                    "Messages",
                  ),
                  navigationBarItem(
                    Icons.favorite_border,
                    "Notifications",
                  ),
                  navigationBarItem(
                    Icons.person_outline_rounded,
                    StringsManager.profile.tr,
                  ),
                ]),
            controller: controller,
            tabBuilder: (context, index) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                playMainReelVideos.value = controller.index == 3 ? true : false;
                playHomeVideo.value = controller.index == 0 ? true : false;
              });

              switch (index) {
                case 0:
                  return homePage();
                case 1:
                  return allUsersTimLinePage();
                case 2:
                  return const CupertinoPageScaffold(child: SizedBox.shrink());
                case 3:
                  return messagesPage();
                case 4:
                  return notificationsPage();
                default:
                  return personalProfilePage();
              }
            });
      },
    );
  }

  CupertinoTabView allUsersTimLinePage() => CupertinoTabView(
        builder: (context) =>
            CupertinoPageScaffold(child: AllUsersTimeLinePage()),
      );

  CupertinoTabView personalProfilePage() => CupertinoTabView(
        builder: (context) => CupertinoPageScaffold(
          child: BlocProvider<PostCubit>(
            create: (context) => injector<PostCubit>(),
            child: PersonalProfilePage(personalId: widget.userId),
          ),
        ),
      );

  CupertinoTabView messagesPage() => CupertinoTabView(
        builder: (context) =>
            const CupertinoPageScaffold(child: MessagesPageForMobile()),
      );

  CupertinoTabView notificationsPage() => CupertinoTabView(
        builder: (context) =>
            const CupertinoPageScaffold(child: ActivityPage()),
      );

  Widget homePage() => CupertinoTabView(
        builder: (context) => CupertinoPageScaffold(
            child: BlocProvider<PostCubit>(
          create: (context) => injector<PostCubit>(),
          child: ValueListenableBuilder(
            valueListenable: playHomeVideo,
            builder: (context, bool playVideoValue, child) => HomePage(
              userId: widget.userId,
              playVideo: playVideoValue,
            ),
          ),
        )),
      );

  BottomNavigationBarItem navigationBarItem(IconData icon, String label) {
    return BottomNavigationBarItem(
      icon: Icon(icon),
      label: label,
      tooltip: label,
    );
  }
}
