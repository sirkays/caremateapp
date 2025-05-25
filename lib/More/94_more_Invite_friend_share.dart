// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';

class MoreInviteFriendShareScreen extends StatefulWidget {
  const MoreInviteFriendShareScreen({super.key});

  @override
  State<MoreInviteFriendShareScreen> createState() =>
      _MoreInviteFriendShareScreenState();
}

class _MoreInviteFriendShareScreenState
    extends State<MoreInviteFriendShareScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 20,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
            ],
          ),
          SizedBox(
            height: 30,
          ),
          Text(
            "\$10 to Your Friend",
            style: Theme.of(context)
                .textTheme
                .displayLarge!
                .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(
            height: 30,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Your friends can just enter promotion code in \ncheckout to get \$10.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 14,
                    ),
              ),
            ],
          ),
          SizedBox(
            height: 30,
          ),
          Container(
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
                )
              ],
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.all(Radius.circular(15)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "MARIAN25928",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Copy",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).primaryColor,
                        ),
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            height: 30,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "or share this link:",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 14,
                    ),
              ),
            ],
          ),
          SizedBox(
            height: 30,
          ),
          Container(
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
                )
              ],
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.all(Radius.circular(15)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "caren.io/refer/u25928",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Copied",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 14,
                          color: HexColor("#0EAD69"),
                        ),
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            height: 30,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Share via",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 14,
                    ),
              ),
            ],
          ),
          SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                ConstanceData.b56,
                height: 50,
              ),
              SizedBox(
                width: 20,
              ),
              Image.asset(
                ConstanceData.b57,
                height: 50,
              ),
              SizedBox(
                width: 20,
              ),
              Image.asset(
                ConstanceData.b58,
                height: 50,
              ),
              SizedBox(
                width: 20,
              ),
              Image.asset(
                ConstanceData.b59,
                height: 50,
              )
            ],
          )
        ]),
      ),
    );
  }
}
