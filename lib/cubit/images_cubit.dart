import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/image_model.dart';
import '../requests/api_client.dart';
import 'images_state.dart';

class ImagesCubit extends Cubit<ImagesState> {
  final ApiClient _apiClient;
  List<ImageModel> _allImages = [];
  String? _expandedAuthor;

  ImagesCubit({required ApiClient apiClient})
      : _apiClient = apiClient,
        super(ImagesInitial());

  Future<void> fetchImages() async {
    emit(ImagesLoading());
    
    try {
      _allImages = await _apiClient.fetchImages(limit: 100);
      
      final authorImagesMap = _groupImagesByAuthor();
      
      final authorPreviews = _createAuthorPreviews(authorImagesMap);
      
      emit(ImagesLoaded(
        authorPreviews: authorPreviews,
        authorImagesMap: authorImagesMap,
        expandedAuthor: _expandedAuthor,
      ));
    } catch (e) {
      emit(ImagesError(error: e.toString()));
    }
  }

  Map<String, List<ImageModel>> _groupImagesByAuthor() {
    final Map<String, List<ImageModel>> result = {};
    
    for (final image in _allImages) {
      if (!result.containsKey(image.author)) {
        result[image.author] = [];
      }
      result[image.author]!.add(image);
    }
    
    return result;
  }

  List<AuthorPreview> _createAuthorPreviews(Map<String, List<ImageModel>> authorImagesMap) {
    final List<AuthorPreview> previews = [];
    
    authorImagesMap.forEach((author, images) {
      if (images.isNotEmpty) {
        previews.add(AuthorPreview(
          author: author,
          previewImage: images.first,
          totalImages: images.length,
        ));
      }
    });
    
    previews.sort((a, b) => a.author.compareTo(b.author));
    
    return previews;
  }

  void toggleAuthorExpansion(String author) {
    final currentState = state;
    if (currentState is! ImagesLoaded) return;

    final newExpandedAuthor = _expandedAuthor == author ? null : author;
    _expandedAuthor = newExpandedAuthor;

    emit(ImagesLoaded(
      authorPreviews: currentState.authorPreviews,
      authorImagesMap: currentState.authorImagesMap,
      expandedAuthor: newExpandedAuthor,
    ));
  }

  void collapseAll() {
    final currentState = state;
    if (currentState is! ImagesLoaded) return;

    _expandedAuthor = null;
    emit(ImagesLoaded(
      authorPreviews: currentState.authorPreviews,
      authorImagesMap: currentState.authorImagesMap,
      expandedAuthor: null,
    ));
  }

  Future<void> refreshImages() async {
    _expandedAuthor = null;
    await fetchImages();
  }
}
