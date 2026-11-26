import '../models/news_item.dart';

abstract class NewsDataSource {
  Future<List<NewsItem>> fetchNews();
}