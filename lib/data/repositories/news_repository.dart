import '../datasources/news_data_source.dart';
import '../models/news_item.dart';

class NewsRepository {
  final NewsDataSource remoteDataSource;

  NewsRepository({required this.remoteDataSource});

  Future<List<NewsItem>> getTechNews() {
    return remoteDataSource.fetchNews();
  }
}


