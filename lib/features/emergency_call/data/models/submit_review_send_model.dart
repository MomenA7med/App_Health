class SubmitReviewSendModel {
  final String doctorId;

  /// 1 to 5.
  final int rating;

  /// 2 to 1000 characters.
  final String comment;

  const SubmitReviewSendModel({
    required this.doctorId,
    required this.rating,
    required this.comment,
  });

  static const int minCommentLength = 2;
  static const int maxCommentLength = 1000;

  Map<String, dynamic> toMap() => {'rating': rating, 'comment': comment.trim()};
}
