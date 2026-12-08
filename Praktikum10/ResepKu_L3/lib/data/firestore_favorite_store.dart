import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resepku_l3/data/favorite_database.dart';
import 'package:resepku_l3/models/favorite.dart';

/// FavoriteStore dengan Cloud Firestore (Latihan 3): favorit mengikuti akun.
/// Data disimpan di users/{uid}/favorites/{recipeId}, dengan bentuk Map yang
/// sama seperti Favorite.toMap() di SQLite, sehingga Favorite.fromMap()
/// dapat dipakai ulang untuk membaca dokumen.
/// Jika belum ada user yang login, baca mengembalikan list kosong dan tulis
/// tidak melakukan apa-apa (AuthGate memuat ulang favorit setelah login).
class FirestoreFavoriteStore implements FavoriteStore {
  FirestoreFavoriteStore({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// uid diambil dari user yang sedang login (Modul 10, Latihan 3).
  String? get _uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('favorites');

  @override
  Future<List<Favorite>> getAll() async {
    final uid = _uid;
    if (uid == null) return [];
    final snapshot =
        await _collection(uid).orderBy('saved_at', descending: true).get();
    return snapshot.docs.map((doc) => Favorite.fromMap(doc.data())).toList();
  }

  @override
  Future<void> insert(Favorite favorite) async {
    final uid = _uid;
    if (uid == null) return;
    await _collection(uid)
        .doc(favorite.recipe.id.toString())
        .set(favorite.toMap());
  }

  @override
  Future<void> updateNote(int id, String note) async {
    final uid = _uid;
    if (uid == null) return;
    await _collection(uid).doc(id.toString()).update({'note': note});
  }

  @override
  Future<void> delete(int id) async {
    final uid = _uid;
    if (uid == null) return;
    await _collection(uid).doc(id.toString()).delete();
  }

  @override
  Future<void> deleteAll() async {
    final uid = _uid;
    if (uid == null) return;
    final snapshot = await _collection(uid).get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Future<void> incrementCooked(int id) async {
    final uid = _uid;
    if (uid == null) return;
    await _collection(uid)
        .doc(id.toString())
        .update({'cooked_count': FieldValue.increment(1)});
  }
}
