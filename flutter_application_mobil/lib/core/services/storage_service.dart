import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Simple wrapper around Firebase Storage to upload files and return a download URL.
class StorageService {
  final FirebaseStorage _storage;

  StorageService(this._storage);

  /// Uploads [file] to [path] (folder path) with [fileName]. Returns map with `url` and `storagePath`.
  Future<Map<String, String>> uploadFile(File file, {required String path, required String fileName}) async {
    final storagePath = '$path/$fileName';
    final ref = _storage.ref().child(storagePath);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    final url = await snapshot.ref.getDownloadURL();
    return {'url': url, 'storagePath': storagePath};
  }
}
