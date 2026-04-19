import 'package:flutter/material.dart';

import 'package:onneai_app/utils/global.dart' as global;

class CommonPadding extends StatelessWidget {
  const CommonPadding({
    Key? key,
    this.padding,
    this.child,
  }) : super(key: key);

  final EdgeInsetsGeometry? padding;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.only(left: global.commonPadding, right: global.commonPadding),
      child: child,
    );
  }
}
