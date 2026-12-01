import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_video_thumbnail_plus/flutter_video_thumbnail_plus.dart';
import 'package:stalkbook/core/functions/blur_hash.dart';
import 'package:stalkbook/core/functions/compress_image.dart';
import 'package:stalkbook/core/functions/date_of_now.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/utility/constant.dart';
import 'package:stalkbook/core/utility/injector.dart';
import 'package:stalkbook/data/models/child_classes/post/post.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/selected_byte.dart';
import 'package:stalkbook/presentation/cubit/firestoreUserInfoCubit/user_info_cubit.dart';
import 'package:stalkbook/presentation/cubit/postInfoCubit/post_cubit.dart';
import 'package:stalkbook/presentation/pages/register/widgets/popup_calling.dart';
import 'package:stalkbook/presentation/widgets/global/custom_widgets/custom_gallery_display.dart';

class CreatePostPage extends StatefulWidget {
  final SelectedImagesDetails selectedFilesDetails;

  const CreatePostPage({required this.selectedFilesDetails, super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  static const List<_BoostOption> _boostOptions = [
    _BoostOption(price: '100', duration: '1 Day'),
    _BoostOption(price: '200', duration: '1.5 Days'),
    _BoostOption(price: '500', duration: '2 Days'),
  ];

  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _hashtagsController = TextEditingController();
  late SelectedImagesDetails _media;
  int? _selectedBoost;
  bool _isPickingMedia = false;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _media = widget.selectedFilesDetails;
  }

  @override
  void dispose() {
    _captionController.dispose();
    _hashtagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PostCubit>(
      create: (_) => injector<PostCubit>(),
      child: Builder(
        builder: (pageContext) => Scaffold(
          backgroundColor: ColorManager.black,
          appBar: AppBar(
            title: const Text('Create post'),
            backgroundColor: ColorManager.black,
            surfaceTintColor: ColorManager.black,
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMediaPreview(),
                            const SizedBox(height: 14),
                            _buildMediaPickerButtons(pageContext),
                            const SizedBox(height: 24),
                            _buildCaptionField(),
                            const SizedBox(height: 14),
                            _buildHashtagField(),
                            const SizedBox(height: 26),
                            _buildBoostChoices(),
                          ],
                        ),
                      ),
                    ),
                    _buildShareButton(pageContext),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaPreview() {
    final selected = _media.selectedFiles;
    final first = selected.first;
    final ratio = _media.aspectRatio.isFinite && _media.aspectRatio > 0
        ? _media.aspectRatio.clamp(.7, 1.6).toDouble()
        : 1.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: ratio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (first.isThatImage)
              Image.memory(first.selectedByte, fit: BoxFit.cover)
            else
              Container(
                color: ColorManager.surface,
                child: const Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    color: ColorManager.primaryGreen,
                    size: 72,
                  ),
                ),
              ),
            if (selected.length > 1)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: ColorManager.black.withValues(alpha: .75),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${selected.length} items',
                    style: const TextStyle(color: ColorManager.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaPickerButtons(BuildContext pageContext) {
    return Row(
      children: [
        Expanded(
          child: _mediaButton(
            label: 'Choose photos',
            icon: Icons.photo_library_outlined,
            onPressed: () => _pickMedia(pageContext, MediaType.image),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _mediaButton(
            label: 'Choose video',
            icon: Icons.video_library_outlined,
            onPressed: () => _pickMedia(pageContext, MediaType.video),
          ),
        ),
      ],
    );
  }

  Widget _mediaButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: _isPickingMedia || _isSharing ? null : onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorManager.primaryGreen,
        side: const BorderSide(color: ColorManager.primaryGreen),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildCaptionField() {
    return TextField(
      controller: _captionController,
      minLines: 3,
      maxLines: 6,
      maxLength: 2200,
      style: const TextStyle(color: ColorManager.white),
      decoration: _inputDecoration(
        label: 'Caption',
        hint: 'Write a caption...',
        icon: Icons.edit_outlined,
      ),
    );
  }

  Widget _buildHashtagField() {
    return TextField(
      controller: _hashtagsController,
      maxLines: 2,
      style: const TextStyle(color: ColorManager.white),
      decoration: _inputDecoration(
        label: 'Hashtags',
        hint: '#travel #food #friends',
        icon: Icons.tag,
      ).copyWith(
        helperText: 'Separate hashtags with spaces or commas.',
        helperStyle: const TextStyle(color: ColorManager.grey),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: ColorManager.grey),
      hintStyle: TextStyle(color: ColorManager.white.withValues(alpha: .45)),
      prefixIcon: Icon(icon, color: ColorManager.primaryGreen),
      filled: true,
      fillColor: ColorManager.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ColorManager.darkGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ColorManager.darkGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ColorManager.primaryGreen),
      ),
    );
  }

  Widget _buildBoostChoices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Post reach',
          style: TextStyle(
            color: ColorManager.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildChoiceCard(
          title: 'Post for free',
          subtitle: 'Share your post with your followers.',
          selected: _selectedBoost == null,
          onTap: () => setState(() => _selectedBoost = null),
        ),
        const SizedBox(height: 10),
        for (var index = 0; index < _boostOptions.length; index++) ...[
          _buildChoiceCard(
            title: 'Boost for ${_boostOptions[index].duration}',
            subtitle: 'KSh ${_boostOptions[index].price}',
            selected: _selectedBoost == index,
            onTap: () => setState(() => _selectedBoost = index),
          ),
          if (index != _boostOptions.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        const Text(
          'Boost payment and promotion are not active yet.',
          style: TextStyle(color: ColorManager.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildChoiceCard({
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: ColorManager.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: _isSharing ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? ColorManager.primaryGreen
                  : ColorManager.darkGray,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected ? ColorManager.primaryGreen : ColorManager.grey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ColorManager.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: const TextStyle(color: ColorManager.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton(BuildContext pageContext) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _isSharing || _isPickingMedia
              ? null
              : () => _sharePost(pageContext),
          icon: _isSharing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ColorManager.black,
                  ),
                )
              : const Icon(Icons.send_rounded),
          label: Text(_isSharing ? 'Sharing...' : 'Share'),
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorManager.primaryGreen,
            foregroundColor: ColorManager.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Future<void> _pickMedia(BuildContext pageContext, MediaType mediaType) async {
    setState(() => _isPickingMedia = true);
    try {
      final details = await CustomImagePickerPlus.pickImage(
        pageContext,
        source: PickerSource.gallery,
        mediaType: mediaType,
        multiImages: mediaType == MediaType.image,
      );
      if (details == null || !mounted) return;

      if (mediaType == MediaType.image) {
        for (final selected in details.selectedFiles) {
          final compressed = await CompressImage.compressFile(
            selected.selectedFile,
          );
          if (compressed != null) selected.selectedFile = compressed;
        }
      }
      if (!mounted) return;
      setState(() => _media = details);
    } catch (error) {
      if (pageContext.mounted) {
        _showMessage(pageContext, 'Could not load selected media: $error');
      }
    } finally {
      if (mounted) setState(() => _isPickingMedia = false);
    }
  }

  Future<void> _sharePost(BuildContext pageContext) async {
    if (_media.selectedFiles.isEmpty) {
      _showMessage(pageContext, 'Choose a photo or video before sharing.');
      return;
    }

    setState(() => _isSharing = true);
    try {
      final first = _media.selectedFiles.first;
      SelectedByte? firstVideo;
      for (final selected in _media.selectedFiles) {
        if (!selected.isThatImage) {
          firstVideo = selected;
          break;
        }
      }
      Uint8List? videoCover;
      Uint8List blurHashBytes = first.selectedByte;
      if (firstVideo != null) {
        videoCover = await _createThumbnail(firstVideo.selectedFile);
        if (videoCover == null) {
          throw StateError('Could not create a preview for this video.');
        }
        if (!first.isThatImage) blurHashBytes = videoCover;
      }

      final post = Post(
        aspectRatio: _media.aspectRatio,
        publisherId: myPersonalId,
        datePublished: DateReformat.dateOfNow(),
        caption: _captionWithHashtags(),
        blurHash: await CustomBlurHash.blurHashEncode(blurHashBytes),
        imagesUrls: [],
        comments: [],
        likes: [],
      );
      if (!pageContext.mounted) return;

      final postCubit =
          BlocProvider.of<PostCubit>(pageContext, listen: false);
      await postCubit.createPost(
        post,
        _media.selectedFiles,
        coverOfVideo: videoCover,
      );
      final createdPost = postCubit.newPostInfo;
      if (createdPost == null) {
        final state = postCubit.state;
        if (state is CubitPostFailed) {
          throw StateError(state.error);
        }
        throw StateError('The post could not be uploaded.');
      }
      if (!pageContext.mounted) return;

      final userCubit = UserInfoCubit.get(pageContext);
      await userCubit.updateUserPostsInfo(
        userId: myPersonalId,
        postInfo: createdPost,
      );
      if (!userCubit.myPersonalInfo.posts.contains(createdPost.postUid)) {
        throw StateError(
          'The post uploaded but could not be added to your profile.',
        );
      }
      if (!pageContext.mounted) return;

      Navigator.of(pageContext).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => PopupCalling(myPersonalId),
        ),
        (route) => false,
      );
    } catch (error) {
      if (pageContext.mounted) {
        _showMessage(pageContext, 'Could not share post: $error');
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  String _captionWithHashtags() {
    final caption = _captionController.text.trim();
    final tags = _hashtagsController.text
        .split(RegExp(r'[\s,]+'))
        .where((tag) => tag.isNotEmpty)
        .map((tag) => tag.startsWith('#') ? tag : '#$tag')
        .join(' ');
    return [caption, tags].where((part) => part.isNotEmpty).join('\n');
  }

  Future<Uint8List?> _createThumbnail(File video) {
    return FlutterVideoThumbnailPlus.thumbnailData(
      video: video.path,
      imageFormat: ImageFormat.png,
    );
  }

  void _showMessage(BuildContext pageContext, String message) {
    ScaffoldMessenger.of(pageContext).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _BoostOption {
  final String price;
  final String duration;

  const _BoostOption({required this.price, required this.duration});
}
