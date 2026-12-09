import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/trip_item.dart';

class BookingItem {
  final String id;
  final String tripId;
  final String title;
  final String location;
  final String imageUrl;
  final String category;
  final int days;
  final double pricePerGuest;
  final int guests;
  final double totalPrice;
  final DateTime? bookedAt;

  const BookingItem({
    required this.id,
    required this.tripId,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.category,
    required this.days,
    required this.pricePerGuest,
    required this.guests,
    required this.totalPrice,
    this.bookedAt,
  });

  factory BookingItem.fromMap(String id, Map<String, dynamic> data) {
    final rawGuests = data['guests'];
    final rawDays = data['days'];
    final rawPricePerGuest = data['pricePerGuest'];
    final rawTotalPrice = data['totalPrice'];
    final rawBookedAt = data['bookedAt'];

    final guests = rawGuests is int ? rawGuests : int.tryParse('$rawGuests') ?? 1;
    final days = rawDays is int ? rawDays : int.tryParse('$rawDays') ?? 3;
    final pricePerGuest = rawPricePerGuest is num
        ? rawPricePerGuest.toDouble()
        : double.tryParse('$rawPricePerGuest') ?? 0;
    final totalPrice = rawTotalPrice is num
        ? rawTotalPrice.toDouble()
        : double.tryParse('$rawTotalPrice') ?? (pricePerGuest * guests);

    return BookingItem(
      id: id,
      tripId: (data['tripId'] ?? '').toString(),
      title: (data['title'] ?? '').toString(),
      location: (data['location'] ?? '').toString(),
      imageUrl: (data['imageUrl'] ?? '').toString(),
      category: (data['category'] ?? 'all').toString(),
      days: days,
      pricePerGuest: pricePerGuest,
      guests: guests,
      totalPrice: totalPrice,
      bookedAt: rawBookedAt is Timestamp ? rawBookedAt.toDate() : null,
    );
  }

  TripItem toTripItem() {
    return TripItem(
      id: tripId,
      title: title,
      location: location,
      imageUrl: imageUrl,
      rating: 4.8,
      category: category,
      days: days,
      price: pricePerGuest,
      description: '',
    );
  }
}

class BookingService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static CollectionReference? _userBookingsRef() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).collection('bookings');
  }

  static Stream<List<BookingItem>> myBookingsStream() {
    final ref = _userBookingsRef();
    if (ref == null) {
      return Stream.value(const <BookingItem>[]);
    }

    return ref
        .orderBy('bookedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final raw = doc.data();
        final data = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
        return BookingItem.fromMap(doc.id, data);
      }).toList();
    });
  }

  static Future<void> bookTrip({
    required TripItem trip,
    required int guests,
  }) async {
    final ref = _userBookingsRef();
    if (ref == null) {
      throw StateError('User is not signed in');
    }

    final safeGuests = guests < 1 ? 1 : guests;
    final totalPrice = trip.price * safeGuests;

    await ref.add({
      'tripId': trip.id,
      'title': trip.title,
      'location': trip.location,
      'imageUrl': trip.imageUrl,
      'category': trip.category,
      'days': trip.days,
      'pricePerGuest': trip.price,
      'guests': safeGuests,
      'totalPrice': totalPrice,
      'bookedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> cancelBooking(String bookingId) async {
    final ref = _userBookingsRef();
    if (ref == null) return;
    await ref.doc(bookingId).delete();
  }
}