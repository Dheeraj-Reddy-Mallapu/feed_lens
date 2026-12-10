import 'package:drift/drift.dart';

class Exams extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get shortName => text()();
  TextColumn get tagline => text().withDefault(const Constant(''))();
  IntColumn get accentColorHex => integer()();
  BoolColumn get isSelected => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class Sources extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get feedUrl => text().unique()();
  TextColumn get siteUrl => text().withDefault(const Constant(''))();
  TextColumn get publisher => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('General'))();
  BoolColumn get isOfficialGov => boolean().withDefault(const Constant(false))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get etag => text().nullable()();
  TextColumn get lastModified => text().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExamSources extends Table {
  TextColumn get examId =>
      text().references(Exams, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceId =>
      text().references(Sources, #id, onDelete: KeyAction.cascade)();
  IntColumn get priorityWeight => integer().withDefault(const Constant(50))();
  TextColumn get defaultTagsJson =>
      text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {examId, sourceId};
}

class Articles extends Table {
  TextColumn get id => text()();
  TextColumn get canonicalUrl => text().unique()();
  TextColumn get contentHash => text()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get rssSummary => text().withDefault(const Constant(''))();
  TextColumn get fullContentHtml => text().nullable()();
  /// 0 = summaryOnly, 1 = extracted, 2 = paywalled, 3 = failed
  IntColumn get fullContentStatus =>
      integer().withDefault(const Constant(0))();
  TextColumn get imageUrl => text().nullable()();
  DateTimeColumn get publishedAt => dateTime()();
  IntColumn get readTimeMins => integer().withDefault(const Constant(1))();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get readAt => dateTime().nullable()();
  BoolColumn get isBookmarked =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get bookmarkedAt => dateTime().nullable()();
  RealColumn get readingProgress => real().withDefault(const Constant(0.0))();
  IntColumn get ttsSegmentIndex => integer().withDefault(const Constant(0))();
  IntColumn get ttsTotalSegments => integer().withDefault(const Constant(0))();
  TextColumn get userTagsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

class ArticleSources extends Table {
  TextColumn get articleId =>
      text().references(Articles, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceId =>
      text().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get guid => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {articleId, sourceId};
}

class ArticleExamRelevance extends Table {
  TextColumn get articleId =>
      text().references(Articles, #id, onDelete: KeyAction.cascade)();
  TextColumn get examId =>
      text().references(Exams, #id, onDelete: KeyAction.cascade)();
  IntColumn get relevanceScore => integer().withDefault(const Constant(50))();
  TextColumn get syllabusTagsJson =>
      text().withDefault(const Constant('[]'))();
  BoolColumn get isNoiseDemoted =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {articleId, examId};
}
