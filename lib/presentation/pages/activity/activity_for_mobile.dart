import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stalkbook/core/functions/toast_show.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/strings_manager.dart';
import 'package:stalkbook/core/resources/styles_manager.dart';
import 'package:stalkbook/core/utility/constant.dart';
import 'package:stalkbook/data/models/child_classes/notification.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/user_personal_info.dart';
import 'package:stalkbook/presentation/cubit/firestoreUserInfoCubit/user_info_cubit.dart';
import 'package:stalkbook/presentation/cubit/notification/notification_cubit.dart';
import 'package:stalkbook/presentation/pages/profile/widgets/show_me_the_users.dart';
import 'package:stalkbook/presentation/widgets/global/custom_widgets/custom_circulars_progress.dart';
import 'package:stalkbook/presentation/widgets/global/others/notification_card_info.dart';

/// Not clean enough
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  late UserPersonalInfo myPersonalInfo;
  final ValueNotifier<bool> rebuildUsersInfo = ValueNotifier(false);

  @override
  void initState() {
    myPersonalInfo = UserInfoCubit.getMyPersonalInfo(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return isThatMobile
        ? Scaffold(
            backgroundColor: ColorManager.black,
            appBar: AppBar(
              backgroundColor: ColorManager.black,
              iconTheme: const IconThemeData(color: ColorManager.white),
              title: Text(
                'Notifications',
                style: getMediumStyle(color: ColorManager.white, fontSize: 20),
              ),
            ),
            body: buildBody(context),
          )
        : buildBody(context);
  }

  Widget buildBody(BuildContext context) {
    return ColoredBox(
      color: ColorManager.black,
      child: BlocBuilder<UserInfoCubit, UserInfoState>(
        bloc: UserInfoCubit.get(context)
          ..getAllUnFollowersUsers(myPersonalInfo),
        buildWhen: (previous, current) =>
            previous != current && current is CubitAllUnFollowersUserLoaded,
        builder: (context, unFollowersState) {
          return BlocBuilder<NotificationCubit, NotificationState>(
            bloc: NotificationCubit.get(context)
              ..getNotifications(userId: myPersonalId),
            buildWhen: (previous, current) =>
                previous != current &&
                (current is NotificationLoaded ||
                    current is NotificationFailed),
            builder: (context, notificationState) {
              if (unFollowersState is CubitAllUnFollowersUserLoaded &&
                  notificationState is NotificationLoaded) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (notificationState.notifications.isNotEmpty)
                        _ShowNotifications(
                          notifications: notificationState.notifications,
                        )
                      else if (unFollowersState.usersInfo.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              StringsManager.noActivity.tr,
                              style:
                                  getNormalStyle(color: ColorManager.white),
                            ),
                          ),
                        ),
                      if (unFollowersState.usersInfo.isNotEmpty) ...[
                        suggestionForYouText(context),
                        ShowMeTheUsers(
                          usersInfo: unFollowersState.usersInfo,
                          showColorfulCircle: false,
                          emptyText: StringsManager.noActivity.tr,
                          isThatMyPersonalId: true,
                        ),
                      ],
                    ],
                  ),
                );
              } else if (notificationState is NotificationFailed &&
                  unFollowersState is CubitAllUnFollowersUserLoaded) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          StringsManager.somethingWrong.tr,
                          style: getNormalStyle(color: ColorManager.white),
                        ),
                      ),
                      suggestionForYouText(context),
                      ShowMeTheUsers(
                        usersInfo: unFollowersState.usersInfo,
                        showColorfulCircle: false,
                        emptyText: StringsManager.noActivity.tr,
                        isThatMyPersonalId: true,
                      ),
                    ],
                  ),
                );
              } else if (unFollowersState is CubitGetUserInfoFailed &&
                  notificationState is NotificationLoaded) {
                return SingleChildScrollView(
                  child: _ShowNotifications(
                    notifications: notificationState.notifications,
                  ),
                );
              } else if (notificationState is NotificationFailed &&
                  unFollowersState is CubitGetUserInfoFailed) {
                ToastShow.toast(notificationState.error);
                return Center(
                  child: Text(
                    StringsManager.somethingWrong.tr,
                    style: getNormalStyle(color: ColorManager.white),
                  ),
                );
              }
              return const Center(child: ThineCircularProgress());
            },
          );
        },
      ),
    );
  }

  Padding suggestionForYouText(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(15),
      child: Text(
        StringsManager.suggestionsForYou.tr,
        style:
            getMediumStyle(color: Theme.of(context).focusColor, fontSize: 16),
      ),
    );
  }
}

class _ShowNotifications extends StatelessWidget {
  final List<CustomNotification> notifications;

  const _ShowNotifications({required this.notifications});

  @override
  Widget build(BuildContext context) {
    if (notifications.isNotEmpty) {
      return ListView.separated(
        shrinkWrap: true,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: false,
        itemBuilder: (context, index) {
          return NotificationCardInfo(
              notificationInfo: notifications[index]);
        },
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemCount: notifications.length,
      );
    } else {
      return Center(
        child: Text(
          StringsManager.noActivity.tr,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }
  }
}
