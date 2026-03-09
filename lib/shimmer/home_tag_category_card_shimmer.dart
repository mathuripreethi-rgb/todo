import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'common_shimmer/shimmer.dart';

Widget homeTaskShimmer() {
  return Shimmer.fromColors(
    baseColor: const Color(0xffEFEFEF),
    highlightColor: const Color(0xffffffff),
    child: ListView.builder(
      itemCount: 6,
      padding: const EdgeInsets.all(8),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 60,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      },
    ),
  );
}