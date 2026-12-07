import 'package:flutter/material.dart';


class Loadingscreen extends StatelessWidget {
  const Loadingscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blueAccent, Colors.deepPurpleAccent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter
        )
      ),
      child: TickerMode(enabled: true, child: Image.asset('assets/images/logo.gif')
      ),
    );
  }
}
