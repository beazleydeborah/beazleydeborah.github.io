import 'package:flutter/services.dart';
import 'package:idb_shim/idb.dart';
import 'package:idb_shim/idb_browser.dart';

import '../models/song.dart';
import 'indextoSong.dart';
import 'index_service.dart';

class SongDatabase {
  static const String databaseName = 'song_library';
  static const String songsStore = 'songs';
  static const String metadataStore = 'metadata';

  static const int databaseSchemaVersion = 1;

  Database? _database;
  Future<Database>? _openingDatabase;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _openingDatabase ??= _openDatabase();

    _database = await _openingDatabase!;
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final factory = getIdbFactory();

    return factory.open(
      databaseName,
      version: databaseSchemaVersion,
      onUpgradeNeeded: (event) {
        final db = event.database;

        if (!db.objectStoreNames.contains(songsStore)) {
          db.createObjectStore(
            songsStore,
            keyPath: 'id',
          );
        }

        if (!db.objectStoreNames.contains(metadataStore)) {
          db.createObjectStore(
            metadataStore,
            keyPath: 'id',
          );
        }
      },
    );
  }

  Future<String> _getCatalogVersion() async {
    final versionData = await rootBundle.loadString(
      'assets/song_catalog_version.json',
    );

    return (jsonDecode(versionData) as Map<String, dynamic>)['version']
        .toString();
  }

  Future<List<Song>> loadSongs() async {
    final db = await database;

    final catalogVersion = await _getCatalogVersion();

    final metaTransaction = db.transaction(metadataStore, idbModeReadOnly);

    final savedVersion = await metaTransaction
        .objectStore(metadataStore)
        .getObject('catalog_version');

    await metaTransaction.completed;

    final songsTransaction = db.transaction(songsStore, idbModeReadOnly);

    final storedSongs = await songsTransaction.objectStore(songsStore).getAll();

    await songsTransaction.completed;

    final versionMatches = savedVersion != null &&
        (savedVersion as Map)['value'] == catalogVersion;

    if (versionMatches && storedSongs.isNotEmpty) {
      return storedSongs.map((record) {
        return Song.fromJson(
          Map<String, dynamic>.from(record as Map),
        );
      }).toList();
    }

    return _rebuildDatabase(db, catalogVersion);
  }

  Future<List<Song>> _rebuildDatabase(
    Database db,
    String catalogVersion,
  ) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);

    final assets = manifest
        .listAssets()
        .where((path) => path.toLowerCase().endsWith('.txt'))
        .toList()
      ..sort();

    final songs = <Song>[];

    // Load in batches to avoid creating too many simultaneous requests.
    const batchSize = 40;

    for (var start = 0; start < assets.length; start += batchSize) {
      final end = (start + batchSize).clamp(0, assets.length);
      final batch = assets.sublist(start, end);

      final files = await Future.wait(
        batch.map(
          (path) => loadIndexSong(path),
        ),
      );

      for (var i = 0; i < batch.length; i++) {
        if (files[i].isNotEmpty) {
          songs.add(indextoSong(files[i], batch[i]));
        }
      }
    }

    // Save all songs in one write transaction.
    final transaction = db.transaction(
      songsStore,
      idbModeReadWrite,
    );

    final store = transaction.objectStore(songsStore);

    await store.clear();

    for (final song in songs) {
      await store.put(song.toJson());
    }

    await transaction.completed;

    // Save version separately for Safari compatibility.
    final metaTransaction = db.transaction(
      metadataStore,
      idbModeReadWrite,
    );

    await metaTransaction.objectStore(metadataStore).put({
      'id': 'catalog_version',
      'value': catalogVersion,
    });

    await metaTransaction.completed;

    return songs;
  }

  Future<Song?> getSong(String id) async {
    final db = await database;

    final transaction = db.transaction(
      songsStore,
      idbModeReadOnly,
    );

    final record = await transaction.objectStore(songsStore).getObject(id);

    await transaction.completed;

    if (record == null) return null;

    return Song.fromJson(
      Map<String, dynamic>.from(record as Map),
    );
  }
}
