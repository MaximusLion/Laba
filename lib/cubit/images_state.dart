import 'package:equatable/equatable.dart';
import '../models/image_model.dart';

abstract class ImagesState extends Equatable {
  const ImagesState();

  @override
  List<Object> get props => [];
}

class ImagesInitial extends ImagesState {}

class ImagesLoading extends ImagesState {}

class ImagesLoaded extends ImagesState {
  final List<AuthorPreview> authorPreviews;
  final Map<String, List<ImageModel>> authorImagesMap;
  final String? expandedAuthor;

  const ImagesLoaded({
    required this.authorPreviews,
    required this.authorImagesMap,
    this.expandedAuthor,
  });

  @override
  List<Object> get props => [authorPreviews, authorImagesMap.keys.toList(), expandedAuthor ?? ''];
}

class AuthorPreview extends Equatable {
  final String author;
  final ImageModel previewImage;
  final int totalImages;

  const AuthorPreview({
    required this.author,
    required this.previewImage,
    required this.totalImages,
  });

  @override
  List<Object> get props => [author, previewImage, totalImages];
}

class ImagesError extends ImagesState {
  final String error;

  const ImagesError({required this.error});

  @override
  List<Object> get props => [error];
}
