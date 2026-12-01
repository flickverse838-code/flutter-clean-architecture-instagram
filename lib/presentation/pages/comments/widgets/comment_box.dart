import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stalkbook/core/functions/date_of_now.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/strings_manager.dart';
import 'package:stalkbook/core/resources/styles_manager.dart';
import 'package:stalkbook/core/utility/constant.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/comment.dart';
import 'package:stalkbook/data/models/child_classes/notification.dart';
import 'package:stalkbook/data/models/child_classes/post/post.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/user_personal_info.dart';
import 'package:stalkbook/presentation/cubit/notification/notification_cubit.dart';
import 'package:stalkbook/presentation/cubit/postInfoCubit/commentsInfo/cubit/comments_info_cubit.dart';
import 'package:stalkbook/presentation/cubit/postInfoCubit/commentsInfo/cubit/repliesInfo/reply_info_cubit.dart';
import 'package:stalkbook/presentation/cubit/postInfoCubit/post_cubit.dart';
import 'package:stalkbook/presentation/widgets/global/circle_avatar_image/circle_avatar_of_profile_image.dart';

class CommentBox extends StatefulWidget {
  final ValueNotifier<Post> postInfo;
  final ValueNotifier<FocusNode> currentFocus;
  final bool isThatCommentScreen;
  final ValueNotifier<Comment?> selectedCommentInfo;
  final UserPersonalInfo userPersonalInfo;
  final TextEditingController textController;
  final ValueChanged<bool> makeSelectedCommentNullable;
  final bool expandCommentBox;
  const CommentBox({
    super.key,
    required this.currentFocus,
    this.expandCommentBox = false,
    required this.postInfo,
    required this.selectedCommentInfo,
    required this.textController,
    required this.userPersonalInfo,
    this.isThatCommentScreen = true,
    required this.makeSelectedCommentNullable,
  });

  @override
  State<CommentBox> createState() => _CommentBoxState();
}

class _CommentBoxState extends State<CommentBox> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isThatMobile) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              textOfEmoji('❤'),
              textOfEmoji('🙌'),
              textOfEmoji('🔥'),
              textOfEmoji('👏🏻'),
              textOfEmoji('😢'),
              textOfEmoji('😍'),
              textOfEmoji('😮'),
              textOfEmoji('😂'),
            ],
          ),
          const Divider(),
        ],
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
          child: Row(
            crossAxisAlignment: widget.expandCommentBox ||
                    widget.textController.text.length < 70
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.end,
            children: [
              CircleAvatarOfProfileImage(
                userInfo: widget.userPersonalInfo,
                bodyHeight: 330,
              ),
              const SizedBox(width: 20.0),
              Expanded(
                child: TextFormField(
                  keyboardType: TextInputType.multiline,
                  cursorColor: ColorManager.primaryGreen,
                  focusNode: widget.currentFocus.value,
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: widget.expandCommentBox ? 1 : null,
                  decoration: InputDecoration.collapsed(
                      hintText: StringsManager.addComment.tr,
                      hintStyle: TextStyle(
                          color: Theme.of(context).bottomAppBarTheme.color!)),
                  autofocus: false,
                  controller: widget.textController,
                  onChanged: (e) => setState(() {}),
                ),
              ),
              if (widget.textController.text.isEmpty &&
                  !widget.isThatCommentScreen) ...[
                GestureDetector(
                  onTap: () {
                    setState(() {
                      widget.textController.text = '❤';
                    });
                  },
                  child: const Text('❤'),
                ),
                const SizedBox(
                  width: 8,
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      widget.textController.text = '🙌';
                    });
                  },
                  child: const Text('🙌'),
                ),
              ] else ...[
                ValueListenableBuilder(
                  valueListenable: widget.selectedCommentInfo,
                  builder: (context, Comment? selectedComment, child) =>
                      InkWell(
                    onTap: () {
                      if (widget.textController.text.trim().isNotEmpty) {
                        postTheComment(
                            widget.userPersonalInfo, selectedComment);
                      }
                    },
                    child: Text(
                      StringsManager.post.tr,
                      style: getNormalStyle(
                          color: widget.textController.text.trim().isNotEmpty
                              ? ColorManager.primaryGreen
                              : ColorManager.grey),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> postTheComment(
      UserPersonalInfo myPersonalInfo, Comment? selectedComment) async {
    final whitespaceRE = RegExp(r"\s+");
    String textWithOneSpaces =
        widget.textController.text.trim().replaceAll(whitespaceRE, " ");
    if (textWithOneSpaces.isEmpty) return;

    if (selectedComment == null) {
      CommentsInfoCubit commentsInfoCubit =
          BlocProvider.of<CommentsInfoCubit>(context);
      await commentsInfoCubit.addComment(
          commentInfo: newCommentInfo(myPersonalInfo, textWithOneSpaces));
      if (!mounted) return;
      if (commentsInfoCubit.state is CubitCommentsInfoFailed) {
        _showSubmitError(
            (commentsInfoCubit.state as CubitCommentsInfoFailed).error);
        return;
      }

      final addedComment = commentsInfoCubit.commentsOfThePost.first;
      if (!widget.postInfo.value.comments.contains(addedComment.commentUid)) {
        widget.postInfo.value.comments.add(addedComment.commentUid);
      }
      widget.makeSelectedCommentNullable(true);

      /// Just to recount the number of comments in the previous page
      if (widget.isThatCommentScreen) setState(() {});
    } else {
      Comment replyInfo = newReplyInfo(
          selectedComment, myPersonalInfo.userId, textWithOneSpaces);
      final replyInfoCubit = ReplyInfoCubit.get(context);
      await replyInfoCubit.replyOnThisComment(replyInfo: replyInfo);
      if (!mounted) return;
      if (replyInfoCubit.state is CubitReplyInfoFailed) {
        _showSubmitError((replyInfoCubit.state as CubitReplyInfoFailed).error);
        return;
      }
      widget.makeSelectedCommentNullable(false);
      await PostCubit.get(context)
          .updatePostInfo(postInfo: widget.postInfo.value);
    }
    if (!mounted) return;

    BlocProvider.of<NotificationCubit>(context).createNotification(
        newNotification: createNotification(textWithOneSpaces, myPersonalInfo));
    setState(() {});
  }

  void _showSubmitError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: ColorManager.darkGray,
      ),
    );
  }

  CustomNotification createNotification(
      String textWithOneSpaces, UserPersonalInfo myPersonalInfo) {
    Post postInfo = widget.postInfo.value;
    return CustomNotification(
      text: "commented: $textWithOneSpaces",
      postId: postInfo.postUid,
      postImageUrl:
          postInfo.isThatImage ? postInfo.postUrl : postInfo.coverOfVideoUrl,
      time: DateReformat.dateOfNow(),
      senderId: myPersonalId,
      receiverId: widget.postInfo.value.publisherId,
      personalUserName: myPersonalInfo.userName,
      personalProfileImageUrl: myPersonalInfo.profileImageUrl,
      isThatLike: false,
      senderName: myPersonalInfo.userName,
    );
  }

  Container customDivider() => Container(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      color: Colors.grey,
      width: double.infinity,
      height: 0.2);

  Widget textOfEmoji(String emoji) {
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.textController.text = widget.textController.text + emoji;
          widget.textController.selection = TextSelection.fromPosition(
              TextPosition(offset: widget.textController.text.length));
        });
      },
      child: Text(
        emoji,
        style:
            getNormalStyle(fontSize: 24, color: Theme.of(context).focusColor),
      ),
    );
  }

  Comment newCommentInfo(
      UserPersonalInfo myPersonalInfo, String textWithOneSpaces) {
    return Comment(
      theComment: textWithOneSpaces,
      whoCommentId: myPersonalInfo.userId,
      datePublished: DateReformat.dateOfNow(),
      postId: widget.postInfo.value.postUid,
      likes: [],
      replies: [],
    );
  }

  Comment newReplyInfo(
      Comment commentInfo, String myPersonalId, String textWithOneSpaces) {
    return Comment(
      datePublished: DateReformat.dateOfNow(),
      parentCommentId: commentInfo.parentCommentId,
      postId: commentInfo.postId,
      theComment: textWithOneSpaces,
      whoCommentId: myPersonalId,
      likes: [],
    );
  }
}
