import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({Key? key}) : super(key: key);

  @override
  _PaymentHistoryScreenState createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  static const int _limit = 2;
  bool _hasMore = true;
  bool _isLoading = false;
  DocumentSnapshot? _lastDocument;
  final List<DocumentSnapshot> _documents = [];

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    if (!_hasMore || _isLoading || userId == null) return;
    setState(() => _isLoading = true);

    Query query = _firestore
        .collection('PaymentHistory')
        .where('userId', isEqualTo: userId)
        .orderBy('paymentDate', descending: true)
        .limit(_limit);

    if (_lastDocument != null) {
      query = query.startAfterDocument(_lastDocument!);
    }

    final snapshot = await query.get();
    final docs = snapshot.docs;

    if (docs.length < _limit) {
      _hasMore = false;
    }
    if (docs.isNotEmpty) {
      _lastDocument = docs.last;
      _documents.addAll(docs);
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Payment History')),
        body: const Center(child: Text('No user logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment History'),
      ),
      body: _documents.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _documents.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < _documents.length) {
            final data = _documents[index].data() as Map<String, dynamic>;
            final planName = data['planName'] as String? ?? 'Unknown Plan';
            final amount = data['amount'] as num? ?? 0;
            final paymentTimestamp = data['paymentDate'] as Timestamp?;
            final expireTimestamp = data['subscriptionExpireDate'] as Timestamp?;

            final paymentDate = paymentTimestamp?.toDate() ?? DateTime.now();
            final expireDate = expireTimestamp?.toDate() ?? DateTime.now();

            final formattedPayment = DateFormat.yMMMd().add_jm().format(paymentDate);
            final formattedExpire = DateFormat.yMMMd().format(expireDate);

            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(planName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Amount: \£${amount.toStringAsFixed(2)}'),
                    Text('Paid on: $formattedPayment'),
                    Text('Expires: $formattedExpire'),
                  ],
                ),
              ),
            );
          } else {
            // Load More button
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator(
                  valueColor:
                  AlwaysStoppedAnimation<Color>(Colors.blue),
                )
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                  ),
                  onPressed: _fetchPayments,
                  child: const Text('Load More'),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
