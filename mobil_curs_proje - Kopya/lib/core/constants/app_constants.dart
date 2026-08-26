class AppConstants {
  // Database
  static const String databaseName = 'personal_places.db';
  static const int databaseVersion = 3;
  
  // Place Categories
  static const List<String> placeCategories = [
    'Restaurant',
    'Cafe',
    'Park',
    'Museum',
    'Shopping',
    'Hotel',
    'Beach',
    'Mountain',
    'Other',
  ];
  
  // Table Names
  static const String usersTable = 'users';
  static const String placesTable = 'places';
  static const String categoriesTable = 'categories';
  static const String locationsTable = 'locations';
  static const String placePhotosTable = 'place_photos';
  static const String notesTable = 'notes';
  static const String ratingsTable = 'ratings';
  static const String visitLogsTable = 'visit_logs';
  static const String tagsTable = 'tags';
  static const String placeTagsTable = 'place_tags';
  
  // Map
  static const double defaultLatitude = 41.0082;
  static const double defaultLongitude = 28.9784;
  static const double defaultZoom = 13.0;
  
  // App Info
  static const String appName = 'Personal Place Explorer';
}


