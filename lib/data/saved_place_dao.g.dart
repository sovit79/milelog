// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_place_dao.dart';

// ignore_for_file: type=lint
mixin _$SavedPlaceDaoMixin on DatabaseAccessor<AppDatabase> {
  $SavedPlacesTable get savedPlaces => attachedDatabase.savedPlaces;
  SavedPlaceDaoManager get managers => SavedPlaceDaoManager(this);
}

class SavedPlaceDaoManager {
  final _$SavedPlaceDaoMixin _db;
  SavedPlaceDaoManager(this._db);
  $$SavedPlacesTableTableManager get savedPlaces =>
      $$SavedPlacesTableTableManager(_db.attachedDatabase, _db.savedPlaces);
}
