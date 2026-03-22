// ignore_for_file: annotate_overrides, prefer_const_constructors, unnecessary_new, prefer_const_literals_to_create_immutables, file_names

import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_database/firebase_database.dart' as rtdb;

class FindScreen extends StatefulWidget {
  final AnimationController animationController;
  final String page;

  const FindScreen({super.key, required this.animationController, this.page = "0"});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late ScrollController controller;

  final AuthService _authService = AuthService();
  bool isLoadingSliderDetail = false;
  var sliderImageHieght = 0.0;

  String selectedFilter = 'recommended';
  List<firestore.QueryDocumentSnapshot> _filteredCaregivers = [];

  // --- Pagination State ---
  List<firestore.DocumentSnapshot> _caregivers = [];
  firestore.DocumentSnapshot? _lastDocument;
  bool _isFetching = false;
  bool _hasMore = true;
  static const int _fetchLimit = 10;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();

    controller = ScrollController(initialScrollOffset: 0.0);
    controller.addListener(_scrollListener);

    loadingSliderDetail();
    _fetchCaregivers(); // Initial load
  }

  @override
  void dispose() {
    controller.removeListener(_scrollListener);
    controller.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (context != null) {
      if (controller.offset < 0) {
        _animationController.animateTo(0.0);
      } else if (controller.offset > 0.0 && controller.offset < sliderImageHieght) {
        if (controller.offset < ((sliderImageHieght / 1.5))) {
          _animationController.animateTo((controller.offset / sliderImageHieght));
        } else {
          _animationController.animateTo((sliderImageHieght / 1.5) / sliderImageHieght);
        }
      }
    }
  }

  loadingSliderDetail() async {
    setState(() => isLoadingSliderDetail = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      setState(() => isLoadingSliderDetail = false);
    }
  }

  Future<void> _fetchCaregivers({bool refresh = false}) async {
    if (_isFetching || (!_hasMore && !refresh)) return;

    if (refresh) {
      setState(() {
        _caregivers.clear();
        _lastDocument = null;
        _hasMore = true;
      });
    }

    setState(() => _isFetching = true);

    try {
      firestore.CollectionReference ref = firestore.FirebaseFirestore.instance.collection('caregiver-info');
      firestore.Query query;

      if (selectedFilter == 'recommended') {
        query = ref.where('active', isEqualTo: true);
      } else if (selectedFilter == 'nearby') {
        query = ref.orderBy('distance');
      } else {
        query = ref;
      }

      query = query.limit(_fetchLimit);

      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      firestore.QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
        setState(() {
          _caregivers.addAll(snapshot.docs);
        });
      }

      if (snapshot.docs.length < _fetchLimit) {
        setState(() => _hasMore = false);
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
    } finally {
      if (mounted) {
        setState(() => _isFetching = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    sliderImageHieght = MediaQuery.of(context).size.width * 1.3;
    final screenWidth = MediaQuery.of(context).size.width;
    final String userUid = _authService.getCurrentUser()?.uid ?? "";

    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (BuildContext context, Widget? child) {
        return FadeTransition(
          opacity: widget.animationController,
          child: Transform(
            transform: Matrix4.translationValues(
              0.0,
              40 * (1.0 - widget.animationController.value),
              0.0,
            ),
            child: child,
          ),
        );
      },
      child: Scaffold(
        body: Padding(
          padding: EdgeInsets.only(
              left: 16, right: 16,
              top: MediaQuery.of(context).padding.top + 30,
              bottom: MediaQuery.of(context).padding.bottom),
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Column(
                children: [
                  if (widget.page == '1')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Image.asset(AppTheme.isLightTheme ? ConstanceData.h31 : ConstanceData.dh31, height: 25),
                        ),
                      ],
                    ),
                  SizedBox(height: 30),
                  Text(
                    "Find",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  if (selectedFilter == 'search')
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: GestureDetector(
                        onTap: () => setState(() => selectedFilter = 'recommended'),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("Clear Filters", style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                              SizedBox(width: 4),
                              Icon(Icons.close, size: 14, color: Colors.blue),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: 20),
                  Expanded(
                    child: _buildCaregiverView(screenWidth, userUid),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(5),
                child: GestureDetector(
                  onTap: () {
                    _showFilterPopup(context); // The new modal handles the rest!
                  },
                  child: Image.asset(ConstanceData.h34, height: 55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCaregiverView(double screenWidth, String userUid) {
    List currentList = selectedFilter == 'search' ? _filteredCaregivers : _caregivers;
    bool isSearching = selectedFilter == 'search';

    if (currentList.isEmpty && _isFetching) return _buildSkeletonList();
    if (currentList.isEmpty && !_isFetching) return Center(child: Text("No results found"));

    if (screenWidth > 900) {
      // --- TABLET VIEW FIX ---
      return Column(
        children: [
          Expanded(
            child: GridView.builder(
              controller: controller,
              padding: EdgeInsets.zero,
              // THE FIX: Use MaxCrossAxisExtent and lock the height with mainAxisExtent
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 350, // The maximum width a single card can stretch to
                mainAxisExtent: 165,     // THE MAGIC FIX: Locks the card height exactly so no extra space is added
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: currentList.length,
              itemBuilder: (context, index) {
                return CaregiverCard(doc: currentList[index], userUid: userUid, isCompact: true);
              },
            ),
          ),
          if (_hasMore && !isSearching) _buildLoadMoreButton(),
        ],
      );
    } else {
      // --- MOBILE VIEW (Remains 100% untouched) ---
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: controller,
              padding: EdgeInsets.zero,
              itemCount: currentList.length,
              itemBuilder: (context, index) {
                return CaregiverCard(doc: currentList[index], userUid: userUid, isCompact: false);
              },
            ),
          ),
          if (_hasMore && !isSearching) _buildLoadMoreButton(),
        ],
      );
    }
  }


  Widget _buildLoadMoreButton() {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _isFetching ? null : () => _fetchCaregivers(refresh: false),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: _isFetching
            ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text('Load More'),
      ),
    );
  }

  // --- REPLACED: Trigger for the new Modern Filter UI ---
  void _showFilterPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Allows the rounded corners to show
      builder: (BuildContext context) {
        return ModernFilterModal(
          onApply: (start, end, rating, location) async {
            // Close the modal and show loading state
            Navigator.pop(context);
            setState(() {
              _isFetching = true;
              selectedFilter = 'search'; 
              _filteredCaregivers.clear();
            });

            try {
              List<firestore.QueryDocumentSnapshot> results = await getFilteredCaregivers(start, end, rating, location);
              
              setState(() {
                _filteredCaregivers = results;
                _isFetching = false;
              });

              if (results.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No caregivers matched your exact filter.")));
              }
            } catch (e) {
              setState(() => _isFetching = false);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error applying filter: $e")));
            }
          },
        );
      },
    );
  }

  // --- REPLACED: The Bulletproof Filtering Algorithm ---
  Future<List<firestore.QueryDocumentSnapshot>> getFilteredCaregivers(
      TimeOfDay? startTime, TimeOfDay? endTime, double minRating, String location) async {
    
    // 1. Database Query: Fetch active caregivers, optionally filtered by Location
    firestore.Query query = firestore.FirebaseFirestore.instance.collection('caregiver-info').where('active', isEqualTo: true);
    
    if (location != "Anywhere") {
      query = query.where("availabilityData.locationPreferences", isEqualTo: location);
    }

    firestore.QuerySnapshot initialSnapshot = await query.get();
    List<firestore.QueryDocumentSnapshot> timePassedDocs = [];

    // 2. Local Filter: Time Availability (Instant)
    for (var doc in initialSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['availabilityData'] == null) continue;

      // If user selected times, check them. Otherwise, pass automatically.
      if (startTime != null && endTime != null) {
        final workingHours = data['availabilityData']['workingHours'] as Map<String, dynamic>;
        int docStartHour = int.parse(workingHours['start_time'].split(':')[0]);
        int docEndHour = int.parse(workingHours['end_time'].split(':')[0]);

        if (docStartHour <= startTime.hour && docEndHour >= endTime.hour) {
          timePassedDocs.add(doc);
        }
      } else {
        timePassedDocs.add(doc); // No time filter selected, pass them through
      }
    }

    // 3. Local Filter: Rating (Only check the ones that passed the Time/Location filters)
    List<firestore.QueryDocumentSnapshot> finalResults = [];

    for (var doc in timePassedDocs) {
      // If they don't care about rating, add everyone and skip the database call
      if (minRating == 0.0) {
        finalResults.add(doc);
        continue;
      }

      // Fetch feedback for this specific caregiver
      var feedbackSnap = await firestore.FirebaseFirestore.instance
          .collection('user_feedback')
          .where('caregiver_uid', isEqualTo: doc.id)
          .get();

      double avgRating = 0.0;
      if (feedbackSnap.docs.isNotEmpty) {
        double totalRating = 0.0;
        for (var fDoc in feedbackSnap.docs) {
          totalRating += (fDoc.data() as Map<String, dynamic>)['rating'] as num;
        }
        avgRating = totalRating / feedbackSnap.docs.length;
      }

      // If their average is higher than the requested minimum, they make the cut!
      if (avgRating >= minRating) {
        finalResults.add(doc);
      }
    }

    return finalResults;
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: 3,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 15.0),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(height: 150, width: double.infinity, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15))),
        ),
      ),
    );
  }
}

class CaregiverCard extends StatelessWidget {
  final firestore.DocumentSnapshot doc;
  final String userUid;
  final bool isCompact;

  const CaregiverCard({Key? key, required this.doc, required this.userUid, required this.isCompact}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var data = doc.data() as Map<String, dynamic>;
    String userId = doc.id;

    return Stack(
      alignment: Alignment.topLeft,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: isCompact ? 5 : 15, horizontal: isCompact ? 5 : 0),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaregiverProfileScollScreen(receiverUid: userId))),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(color: AppTheme.isLightTheme ? Color.fromARGB(255, 231, 231, 231) : Colors.transparent, blurRadius: 6.0, spreadRadius: 2.0)
                ],
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                // THE FIX: Wrapped the Column in a Row to push ALL text to the right
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The invisible bumper that protects the text from the floating image
                    SizedBox(width: isCompact ? 55 : 75), 
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  data['userInfo']['fullName'],
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                              _buildFavoriteButton(context, userId),
                            ],
                          ),
                          SizedBox(height: 8),
                          _buildInfoRow(context, ConstanceData.e01, "Pref", data['availabilityData']?['locationPreferences'] ?? "N/A"),
                          SizedBox(height: 8),
                          _buildInfoRow(context, ConstanceData.h15, "", data['userInfo']['address'] ?? "N/A"),
                          SizedBox(height: 8),
                          _buildHoursRow(context, data),
                          SizedBox(height: 8),
                          _buildRatingRow(context, userId),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildProfileImage(userId),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String icon, String label, String value) {
    return Row(
      children: [
        Image.asset(icon, height: 16),
        SizedBox(width: 5),
        if (label.isNotEmpty) Text(label, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: 10)),
        if (label.isNotEmpty) SizedBox(width: 5),
        Expanded(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 10, color: Theme.of(context).disabledColor))),
      ],
    );
  }

  Widget _buildHoursRow(BuildContext context, Map<String, dynamic> data) {
    String start = data['availabilityData']?['workingHours']?['start_time'] ?? "--";
    String end = data['availabilityData']?['workingHours']?['end_time'] ?? "--";
    return Row(
      children: [
        Image.asset(ConstanceData.b5, height: 16),
        SizedBox(width: 5),
        Text("$start - $end", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: 10)),
        SizedBox(width: 5),
        Expanded(child: Text("Care for ${data['userCare']?['count'] ?? '0'}", maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 10, color: Theme.of(context).disabledColor))),
      ],
    );
  }

  Widget _buildRatingRow(BuildContext context, String userId) {
    return StreamBuilder<firestore.QuerySnapshot>(
      stream: firestore.FirebaseFirestore.instance.collection('user_feedback').where('caregiver_uid', isEqualTo: userId).snapshots(),
      builder: (context, snapshot) {
        double rating = 0.0;
        int count = 0;
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          count = snapshot.data!.docs.length;
          double total = 0;
          for (var doc in snapshot.data!.docs) total += (doc.data() as Map<String, dynamic>)['rating'] ?? 0;
          rating = total / count;
        }
        return Row(
          children: [
            Image.asset(ConstanceData.h16, height: 15),
            Text(rating.toStringAsFixed(1), style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
            Text(" ($count reviews)", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, color: Theme.of(context).disabledColor)),
          ],
        );
      },
    );
  }

  Widget _buildFavoriteButton(BuildContext context, String caregiverId) {
    return FutureBuilder<firestore.QuerySnapshot>(
      future: firestore.FirebaseFirestore.instance.collection('favourites').where('favourite.uid', isEqualTo: userUid).where('favourite.caregiver_uid', isEqualTo: caregiverId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return SizedBox.shrink();
        bool isFav = snapshot.data!.docs.isNotEmpty;
        return StatefulBuilder(builder: (context, setState) {
          return GestureDetector(
            onTap: () async {
              if (isFav) {
                await firestore.FirebaseFirestore.instance.collection('favourites').doc(snapshot.data!.docs.first.id).delete();
              } else {
                await firestore.FirebaseFirestore.instance.collection('favourites').add({'favourite': {'uid': userUid, 'caregiver_uid': caregiverId}, 'created_at': firestore.FieldValue.serverTimestamp()});
              }
              setState(() => isFav = !isFav);
            },
            child: Image.asset(isFav ? ConstanceData.h33 : ConstanceData.h13, height: 20),
          );
        });
      },
    );
  }

  Widget _buildProfileImage(String userId) {
    return StreamBuilder<rtdb.DatabaseEvent>(
      stream: rtdb.FirebaseDatabase.instance.ref("users/$userId/status").onValue,
      builder: (context, statusSnap) {
        final isOnline = statusSnap.hasData && statusSnap.data?.snapshot.value == "online";
        return FutureBuilder<firestore.DocumentSnapshot>(
          future: firestore.FirebaseFirestore.instance.collection('Users').doc(userId).get(),
          builder: (context, userSnap) {
            String? url;
            if (userSnap.hasData && userSnap.data!.exists) url = (userSnap.data!.data() as Map<String, dynamic>)['profileImageUrl'];
            return Positioned(
              left: isCompact ? 10 : 0, top: isCompact ? 10 : 0,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  ClipOval(
                    child: url != null && url.isNotEmpty
                        ? CachedNetworkImage(imageUrl: url, width: isCompact ? 50 : 70, height: isCompact ? 50 : 70, fit: BoxFit.cover, placeholder: (c, u) => Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: Container(width: 50, height: 50, color: Colors.grey[300])), errorWidget: (c, u, e) => Image.asset(ConstanceData.h10, width: 50, height: 50))
                        : Image.asset(ConstanceData.h10, width: isCompact ? 50 : 70, height: isCompact ? 50 : 70, fit: BoxFit.cover),
                  ),
                  if (isOnline) Padding(padding: const EdgeInsets.all(1), child: Image.asset(ConstanceData.h18, height: isCompact ? 15 : 20)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// --- NEW PREMIUM FILTER UI ---
class ModernFilterModal extends StatefulWidget {
  final Function(TimeOfDay? start, TimeOfDay? end, double rating, String location) onApply;

  const ModernFilterModal({Key? key, required this.onApply}) : super(key: key);

  @override
  State<ModernFilterModal> createState() => _ModernFilterModalState();
}

class _ModernFilterModalState extends State<ModernFilterModal> {
  TimeOfDay? selectedStartTime;
  TimeOfDay? selectedEndTime;
  double selectedRating = 0.0; // 0 means show everyone
  String selectedLocation = "Anywhere";

  final List<String> locations = ["Anywhere", "Within City", "Nearby"];

  Future<void> _pickTime(bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart 
          ? (selectedStartTime ?? TimeOfDay(hour: 9, minute: 0))
          : (selectedEndTime ?? TimeOfDay(hour: 17, minute: 0)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor, 
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          selectedStartTime = picked;
          // Reset end time if it's now before the new start time
          if (selectedEndTime != null && _timeToDouble(picked) >= _timeToDouble(selectedEndTime!)) {
            selectedEndTime = null;
          }
        } else {
          if (selectedStartTime != null && _timeToDouble(picked) <= _timeToDouble(selectedStartTime!)) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("End time must be after Start time")));
          } else {
            selectedEndTime = picked;
          }
        }
      });
    }
  }

  double _timeToDouble(TimeOfDay myTime) => myTime.hour + myTime.minute / 60.0;
  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 15,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle & Header
          Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Filter Caregivers", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => setState(() {
                  selectedStartTime = null; selectedEndTime = null; selectedRating = 0.0; selectedLocation = "Anywhere";
                }),
                child: Text("Reset", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          SizedBox(height: 20),

          // Section 1: Availability
          Text("Availability", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickTime(true),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text(selectedStartTime == null ? "Start Time" : _formatTime(selectedStartTime!), style: TextStyle(color: selectedStartTime == null ? Colors.grey : Colors.black, fontWeight: FontWeight.w600))),
                  ),
                ),
              ),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text("-", style: TextStyle(fontSize: 20, color: Colors.grey))),
              Expanded(
                child: InkWell(
                  onTap: () => _pickTime(false),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text(selectedEndTime == null ? "End Time" : _formatTime(selectedEndTime!), style: TextStyle(color: selectedEndTime == null ? Colors.grey : Colors.black, fontWeight: FontWeight.w600))),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 25),

          // Section 2: Location Choice Chips
          Text("Location Preference", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: locations.map((loc) {
              bool isSelected = selectedLocation == loc;
              return ChoiceChip(
                label: Text(loc, style: TextStyle(color: isSelected ? Colors.white : Colors.black87)),
                selected: isSelected,
                selectedColor: Theme.of(context).primaryColor,
                backgroundColor: Colors.grey[200],
                onSelected: (selected) { if (selected) setState(() => selectedLocation = loc); },
              );
            }).toList(),
          ),
          SizedBox(height: 25),

          // Section 3: Star Rating
          Text("Minimum Rating", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              int starValue = index + 1;
              return IconButton(
                icon: Icon(
                  starValue <= selectedRating ? Icons.star : Icons.star_border,
                  color: starValue <= selectedRating ? Colors.amber : Colors.grey[400],
                  size: 35,
                ),
                onPressed: () => setState(() => selectedRating = starValue.toDouble()),
              );
            }),
          ),
          SizedBox(height: 30),

          // Apply Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () {
                widget.onApply(selectedStartTime, selectedEndTime, selectedRating, selectedLocation);
              },
              child: Text("Show Results", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}
