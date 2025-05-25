// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/request/73_requests_bookings_accepted.dart';
import 'package:caremate/request/74_requests_bookings_completed.dart';
import 'package:caremate/request/83_requests_applications_declined.dart';
import 'package:flutter/material.dart';

class RequestsInterviewPastScreen extends StatefulWidget {
  const RequestsInterviewPastScreen({super.key});

  @override
  State<RequestsInterviewPastScreen> createState() =>
      _RequestsInterviewPastScreenState();
}

class _RequestsInterviewPastScreenState
    extends State<RequestsInterviewPastScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 20,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h31
                            : ConstanceData.dh31,
                        height: 25,
                      ),
                    ),
                    Text(
                      "Interview in Past",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      width: 30,
                    ),
                  ],
                ),
                SizedBox(
                  height: 30,
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestsBookingCompleted(),
                            ),
                          );
                        },
                        child: com(ConstanceData.b25, ConstanceData.b27,
                            "Ann Nash", "Tue Otc 8 17:00 - 17:30", "Completed"),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestsBookingsAccepted(),
                            ),
                          );
                        },
                        child: com(ConstanceData.b26, ConstanceData.h22,
                            "Jessie Joseph", "Today 18:00 - 18:30", "Accepted"),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestsBookingsAccepted(),
                            ),
                          );
                        },
                        child: com(
                            ConstanceData.h21,
                            ConstanceData.h22,
                            "Lela Ramos",
                            "Thu Sep 2 14:00 - 14:30",
                            "Accepted"),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestsApplicationsDeclined(),
                            ),
                          );
                        },
                        child: com(
                            ConstanceData.b28,
                            ConstanceData.b27,
                            "Ida Grant",
                            "Fri Aug 28 18:00 - 18:30",
                            "Declined"),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      com(ConstanceData.b29, ConstanceData.b27, "Josie Andrews",
                          "Web Aug 15 18:00 - 18:30", "Canceled"),
                      SizedBox(
                        height: 20,
                      ),
                      com(ConstanceData.b29, ConstanceData.b27, "Josie Andrews",
                          "Web Aug 15 18:00 - 18:30", "Canceled"),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(5),
              child: Image.asset(
                ConstanceData.h34,
                height: 55,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget com(String img1, String img2, String tex1, String tex2, String tex3) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppTheme.isLightTheme
                    ? Color.fromARGB(255, 231, 231, 231)
                    : Colors.transparent,
                blurRadius: 6.0,
                spreadRadius: 2.0,
                offset: Offset(0.0, 0.0),
              ),
            ],
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.all(Radius.circular(15))),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tex1,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 10,
                  ),
                  Text(tex2,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text(tex3,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: HexColor("#FE9870"))),
                ],
              ),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      img1,
                      height: 60,
                    ),
                  ),
                  Image.asset(
                    img2,
                    height: 25,
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
