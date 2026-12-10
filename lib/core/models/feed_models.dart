import 'package:equatable/equatable.dart';

enum FullContentStatus {
  summaryOnly(0),
  extracted(1),
  paywalled(2),
  failed(3);

  const FullContentStatus(this.code);
  final int code;

  static FullContentStatus fromCode(int code) {
    return FullContentStatus.values.firstWhere(
      (e) => e.code == code,
      orElse: () => FullContentStatus.summaryOnly,
    );
  }
}

enum FeedReadFilter {
  all('All'),
  unread('Unread'),
  read('Read');

  const FeedReadFilter(this.label);
  final String label;
}

class ExamModel extends Equatable {
  const ExamModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.accentColorHex,
    required this.isSelected,
    required this.sortOrder,
    this.unreadCount = 0,
  });

  final String id;
  final String name;
  final String shortName;
  final String tagline;
  final int accentColorHex;
  final bool isSelected;
  final int sortOrder;
  final int unreadCount;

  @override
  List<Object?> get props => [
        id,
        name,
        shortName,
        tagline,
        accentColorHex,
        isSelected,
        sortOrder,
        unreadCount,
      ];
}

class ExamFeedArticle extends Equatable {
  const ExamFeedArticle({
    required this.id,
    required this.canonicalUrl,
    required this.title,
    required this.rssSummary,
    required this.publishedAt,
    required this.readTimeMins,
    required this.isRead,
    required this.isBookmarked,
    required this.readingProgress,
    this.ttsSegmentIndex = 0,
    this.ttsTotalSegments = 0,
    required this.fullContentStatus,
    required this.examId,
    required this.relevanceScore,
    required this.syllabusTags,
    this.userTags = const [],
    required this.isNoiseDemoted,
    required this.sourceTitle,
    required this.sourcePublisher,
    required this.isOfficialGov,
    required this.otherExamShortNames,
    this.author,
    this.fullContentHtml,
    this.imageUrl,
    this.readAt,
    this.bookmarkedAt,
  });

  final String id;
  final String canonicalUrl;
  final String title;
  final String? author;
  final String rssSummary;
  final String? fullContentHtml;
  final FullContentStatus fullContentStatus;
  final String? imageUrl;
  final DateTime publishedAt;
  final int readTimeMins;
  final bool isRead;
  final DateTime? readAt;
  final bool isBookmarked;
  final DateTime? bookmarkedAt;
  final double readingProgress;
  final int ttsSegmentIndex;
  final int ttsTotalSegments;

  // Active exam context
  final String examId;
  final int relevanceScore;
  final List<String> syllabusTags;
  final List<String> userTags;
  final bool isNoiseDemoted;

  // Source metadata
  final String sourceTitle;
  final String sourcePublisher;
  final bool isOfficialGov;
  final List<String> otherExamShortNames;

  bool get isHighYield => relevanceScore >= 75 && !isNoiseDemoted;

  @override
  List<Object?> get props => [
        id,
        canonicalUrl,
        title,
        author,
        rssSummary,
        fullContentHtml,
        fullContentStatus,
        imageUrl,
        publishedAt,
        readTimeMins,
        isRead,
        readAt,
        isBookmarked,
        bookmarkedAt,
        readingProgress,
        ttsSegmentIndex,
        ttsTotalSegments,
        examId,
        relevanceScore,
        syllabusTags,
        userTags,
        isNoiseDemoted,
        sourceTitle,
        sourcePublisher,
        isOfficialGov,
        otherExamShortNames,
      ];
}

class SourceWithExamLinks extends Equatable {
  const SourceWithExamLinks({
    required this.id,
    required this.title,
    required this.feedUrl,
    required this.siteUrl,
    required this.publisher,
    required this.category,
    required this.isOfficialGov,
    required this.isEnabled,
    required this.examIds,
    this.etag,
    this.lastModified,
    this.lastSyncedAt,
    this.lastError,
  });

  final String id;
  final String title;
  final String feedUrl;
  final String siteUrl;
  final String publisher;
  final String category;
  final bool isOfficialGov;
  final bool isEnabled;
  final List<String> examIds;
  final String? etag;
  final String? lastModified;
  final DateTime? lastSyncedAt;
  final String? lastError;

  @override
  List<Object?> get props => [
        id,
        title,
        feedUrl,
        siteUrl,
        publisher,
        category,
        isOfficialGov,
        isEnabled,
        examIds,
        etag,
        lastModified,
        lastSyncedAt,
        lastError,
      ];
}

class DailyBriefStats extends Equatable {
  const DailyBriefStats({
    required this.totalToday,
    required this.readToday,
    required this.highYieldUnread,
    required this.estimatedMinutesLeft,
  });

  final int totalToday;
  final int readToday;
  final int highYieldUnread;
  final int estimatedMinutesLeft;

  @override
  List<Object?> get props => [
        totalToday,
        readToday,
        highYieldUnread,
        estimatedMinutesLeft,
      ];
}
