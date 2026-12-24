class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
  });

  /// Whole stars, 1-5.
  final int rating;
  final String comment;
  final DateTime date;
  final String reviewerName;
}
