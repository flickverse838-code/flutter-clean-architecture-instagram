import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stalkbook/config/routes/app_routes.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/utility/constant.dart';
import 'package:stalkbook/data/models/child_classes/post/post.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/user_personal_info.dart';
import 'package:stalkbook/presentation/cubit/firestoreUserInfoCubit/searchAboutUser/search_about_user_bloc.dart';
import 'package:stalkbook/presentation/cubit/firestoreUserInfoCubit/user_info_cubit.dart';
import 'package:stalkbook/presentation/cubit/follow/follow_cubit.dart';
import 'package:stalkbook/presentation/cubit/postInfoCubit/post_cubit.dart';
import 'package:stalkbook/presentation/pages/profile/widgets/which_profile_page.dart';
import 'package:stalkbook/presentation/widgets/global/circle_avatar_image/circle_avatar_of_profile_image.dart';

class SearchAboutUserPage extends StatefulWidget {
  const SearchAboutUserPage({super.key});

  @override
  State<SearchAboutUserPage> createState() => _SearchAboutUserPageState();
}

class _SearchAboutUserPageState extends State<SearchAboutUserPage> {
  static const List<String> _trendingHashtags = [
    '#StalkBook',
    '#Kenya',
    '#Nairobi',
    '#Travel',
    '#Music',
    '#Food',
  ];

  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  SearchAboutUserBloc? _searchBloc;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _searchBloc ??= SearchAboutUserBloc.get(context);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchBloc?.add(const ClearUserSearch());
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.black,
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: ColorManager.black,
        surfaceTintColor: ColorManager.black,
      ),
      body: Column(
        children: [
          _buildSearchField(),
          _buildTrendingHashtags(),
          Expanded(
            child: BlocBuilder<PostCubit, PostState>(
              builder: (context, postState) {
                return BlocBuilder<SearchAboutUserBloc, SearchAboutUserState>(
                  builder: (context, userState) {
                    return _buildResults(
                      postState: postState,
                      userState: userState,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(color: ColorManager.white),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search people, posts, or hashtags',
          hintStyle: TextStyle(color: ColorManager.white.withValues(alpha: .5)),
          prefixIcon:
              const Icon(Icons.search_rounded, color: ColorManager.primaryGreen),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                  icon: const Icon(Icons.close, color: ColorManager.grey),
                ),
          filled: true,
          fillColor: ColorManager.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingHashtags() {
    return SizedBox(
      height: 45,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _trendingHashtags.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final hashtag = _trendingHashtags[index];
          return ActionChip(
            label: Text(hashtag),
            labelStyle: const TextStyle(color: ColorManager.primaryGreen),
            backgroundColor: ColorManager.surface,
            side: const BorderSide(color: ColorManager.darkGray),
            onPressed: () => _selectHashtag(hashtag),
          );
        },
      ),
    );
  }

  Widget _buildResults({
    required PostState postState,
    required SearchAboutUserState userState,
  }) {
    if (_query.isEmpty) {
      return const Center(
        child: Text(
          'Search for people and posts, or explore a trending hashtag.',
          textAlign: TextAlign.center,
          style: TextStyle(color: ColorManager.grey),
        ),
      );
    }

    final users = userState is SearchAboutUserBlocLoaded
        ? _matchingUsers(userState.users)
        : <UserPersonalInfo>[];
    final allPosts = PostCubit.get(context).allPostsInfo;
    final posts = allPosts == null ? <Post>[] : _matchingPosts(allPosts);
    final waitingForUsers = userState is! SearchAboutUserBlocLoaded &&
        userState is! SearchAboutUserFailed &&
        !_query.trimLeft().startsWith('#');
    final waitingForPosts = allPosts == null &&
        postState is! CubitPostFailed;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (!_query.trimLeft().startsWith('#')) ...[
          _sectionTitle('People'),
          if (waitingForUsers)
            const _SearchProgress()
          else if (userState is SearchAboutUserFailed)
            _emptyMessage('User search failed: ${userState.error}')
          else if (users.isEmpty)
            _emptyMessage('No people matched your search.')
          else
            for (final user in users) _userResult(user),
          const SizedBox(height: 18),
        ],
        _sectionTitle('Posts'),
        if (waitingForPosts)
          const _SearchProgress()
        else if (postState is CubitPostFailed && allPosts == null)
          _emptyMessage('Posts could not be loaded.')
        else if (posts.isEmpty)
          _emptyMessage('No posts matched your search.')
        else
          for (final post in posts) _postResult(post),
      ],
    );
  }

  List<UserPersonalInfo> _matchingUsers(List<UserPersonalInfo> users) {
    final term = _normalizedQuery;
    return users
        .where(
          (user) =>
              user.userId != myPersonalId &&
              (user.userName.toLowerCase().contains(term) ||
                  user.name.toLowerCase().contains(term)),
        )
        .toList();
  }

  List<Post> _matchingPosts(List<Post> posts) {
    final term = _normalizedQuery;
    return posts
        .where((post) => post.caption.toLowerCase().contains(term))
        .toList();
  }

  String get _normalizedQuery {
    final query = _query.trim().toLowerCase();
    return query.startsWith('@') || query.startsWith('#')
        ? query.substring(1)
        : query;
  }

  Widget _userResult(UserPersonalInfo user) {
    final imageHeight = MediaQuery.sizeOf(context).height;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatarOfProfileImage(
        bodyHeight: imageHeight,
        userInfo: user,
        disablePressed: true,
        showColorfulCircle: false,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              user.userName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ColorManager.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _verifiedBadge(user),
        ],
      ),
      subtitle: Text(
        user.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: ColorManager.grey),
      ),
      trailing: _followButton(user),
      onTap: () => _openProfile(user),
    );
  }

  Widget _postResult(Post post) {
    final publisher = post.publisherInfo;
    return Card(
      color: ColorManager.surface,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: publisher == null
            ? const CircleAvatar(
                backgroundColor: ColorManager.darkGray,
                child: Icon(Icons.person, color: ColorManager.white),
              )
            : CircleAvatarOfProfileImage(
                bodyHeight: MediaQuery.sizeOf(context).height,
                userInfo: publisher,
                disablePressed: true,
                showColorfulCircle: false,
              ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                publisher?.userName ?? 'Unknown user',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ColorManager.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (publisher != null) _verifiedBadge(publisher),
          ],
        ),
        subtitle: Text(
          post.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: ColorManager.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (publisher != null) ...[
              _followButton(publisher),
              const SizedBox(width: 8),
            ],
            _postThumbnail(post),
          ],
        ),
        onTap: publisher == null ? null : () => _openProfile(publisher),
      ),
    );
  }

  Widget _postThumbnail(Post post) {
    final url = post.isThatImage || post.coverOfVideoUrl.isEmpty
        ? post.postUrl
        : post.coverOfVideoUrl;
    if (url.isEmpty) {
      return const SizedBox(
        width: 52,
        height: 52,
        child: ColoredBox(
          color: ColorManager.darkGray,
          child: Icon(Icons.image_not_supported, color: ColorManager.grey),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 52,
        height: 52,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: ColorManager.darkGray,
            child: Icon(Icons.image_not_supported, color: ColorManager.grey),
          ),
        ),
      ),
    );
  }

  Widget _followButton(UserPersonalInfo user) {
    return BlocBuilder<FollowCubit, FollowState>(
      builder: (context, followState) {
        final myInfo = UserInfoCubit.getMyPersonalInfo(context);
        final isFollowing = myInfo.followedPeople.contains(user.userId);
        final isSelf = user.userId == myPersonalId;
        final isLoading = followState is CubitFollowThisUserLoading;

        return SizedBox(
          height: 34,
          child: OutlinedButton(
            onPressed: isSelf || isLoading
                ? null
                : () => _toggleFollow(user, isFollowing),
            style: OutlinedButton.styleFrom(
              backgroundColor:
                  isFollowing ? Colors.transparent : ColorManager.primaryGreen,
              foregroundColor:
                  isFollowing ? ColorManager.white : ColorManager.black,
              side: BorderSide(
                color: isFollowing
                    ? ColorManager.darkGray
                    : ColorManager.primaryGreen,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(isSelf ? 'You' : isFollowing ? 'Following' : 'Follow'),
          ),
        );
      },
    );
  }

  Future<void> _toggleFollow(UserPersonalInfo user, bool isFollowing) async {
    final followCubit = FollowCubit.get(context);
    if (isFollowing) {
      await followCubit.unFollowThisUser(
        followingUserId: user.userId,
        myPersonalId: myPersonalId,
      );
    } else {
      await followCubit.followThisUser(
        followingUserId: user.userId,
        myPersonalId: myPersonalId,
      );
    }

    if (!mounted) return;
    final followState = followCubit.state;
    if (followState is CubitFollowThisUserFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update follow status: ${followState.error}'),
        ),
      );
      return;
    }
    UserInfoCubit.get(context).updateMyFollowings(
      userId: user.userId,
      addThisUser: !isFollowing,
    );
    setState(() {});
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
      padding: const EdgeInsetsDirectional.only(start: 6),
      child: Icon(Icons.verified, color: color, size: 18),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: ColorManager.primaryGreen,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _emptyMessage(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text, style: const TextStyle(color: ColorManager.grey)),
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    setState(() => _query = value.trim());
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final query = _query.trim();
      if (query.isEmpty || query.startsWith('#')) {
        _searchBloc?.add(const ClearUserSearch());
        return;
      }
      final userQuery = query.startsWith('@') ? query.substring(1) : query;
      if (userQuery.isNotEmpty) {
        _searchBloc?.add(FindSpecificUser(userQuery));
      }
    });
  }

  void _selectHashtag(String hashtag) {
    _searchController.text = hashtag;
    _searchController.selection = TextSelection.collapsed(
      offset: _searchController.text.length,
    );
    _onSearchChanged(hashtag);
  }

  void _openProfile(UserPersonalInfo user) {
    Go(context).push(
      page: WhichProfilePage(userId: user.userId),
      withoutRoot: false,
    );
  }
}

class _SearchProgress extends StatelessWidget {
  const _SearchProgress();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: CircularProgressIndicator(color: ColorManager.primaryGreen),
      ),
    );
  }
}
