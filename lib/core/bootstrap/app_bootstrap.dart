import 'package:flutter/services.dart';

import '../../data/local/app_database.dart';
import '../../domain/services/category_resolver.dart';

/// Offline startup loader opening SQLite and bundled Indonesian merchant dictionary.
abstract final class AppBootstrap {
  static const String dictionaryAssetPath = 'assets/data/id_merchant_dict.json';

  static Future<MerchantDictionary> loadDictionary(AssetBundle bundle) async {
    final rawJson = await bundle.loadString(dictionaryAssetPath);
    return MerchantDictionary.fromJsonString(rawJson);
  }

  static Future<({AppDatabase db, MerchantDictionary dictionary})> load() async {
    final results = await Future.wait<Object>(<Future<Object>>[
      AppDatabase.openDefault(),
      loadDictionary(rootBundle),
    ]);
    return (
      db: results[0] as AppDatabase,
      dictionary: results[1] as MerchantDictionary,
    );
  }
}
