import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  // Cancel Booking
  Future<void> _cancelBooking(BuildContext context, String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(docId)
          .delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إلغاء الحجز بنجاح.'),
          backgroundColor: Colors.grey,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر إلغاء الحجز، حاول مرة أخرى.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Trips', style: TextStyle(color: Colors.grey[900])),
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[900],
        elevation: 0,
      ),

      body: user == null
          ? Center(
              child: Text(
                'سجّل الدخول لعرض رحلاتك المحجوزة.',
                style: TextStyle(color: Colors.grey[700], fontSize: 15),
              ),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('bookings')
                  .where('userId', isEqualTo: user.uid)
                  .snapshots(),

              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFFF7BB5)),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'تعذر تحميل الحجوزات.',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                // Get Bookings
                final docs = snapshot.data?.docs ?? [];

                // Empty Bookings
                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEAF0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.luggage_outlined,
                            size: 40,
                            color: Color(0xFFFF4D94),
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          'لا توجد رحلات محجوزة حتى الآن.',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Display Bookings
                return ListView.separated(
                  padding: const EdgeInsets.all(14),

                  itemCount: docs.length,

                  separatorBuilder: (_, __) => const SizedBox(height: 12),

                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();

                    final title = data['tripTitle'] ?? 'Trip';
                    final location = data['location'] ?? '';

                    final days = data['days'] ?? 0;
                    final travelers = data['travelers'] ?? 1;
                    final totalPrice = data['totalPrice'] ?? 0;

                    final status = data['status'] ?? 'confirmed';

                    return Container(
                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),

                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // Trip Title and Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Expanded(
                                child: Text(
                                  title.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),

                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEAF0),
                                  borderRadius: BorderRadius.circular(20),
                                ),

                                child: Text(
                                  status.toString().toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFF4D94),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          // Trip Information
                          Text(
                            '$location • $days Days • $travelers Travelers',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Price and Cancel Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Flexible(
                                child: Text(
                                  'Total: \$$totalPrice',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFFFF4D94),
                                  ),
                                ),
                              ),

                              TextButton.icon(
                                onPressed: () =>
                                    _cancelBooking(context, doc.id),

                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.redAccent,
                                ),

                                label: const Text(
                                  'Cancel',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
