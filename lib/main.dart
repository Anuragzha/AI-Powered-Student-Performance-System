import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'screens/splash/splash_screen.dart';

void main() {
  runApp(const NeuroGradeAI());
}

class NeuroGradeAI extends StatelessWidget {
  const NeuroGradeAI({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'NeuroGrade AI',
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B1020),
            primaryColor: Colors.cyanAccent,
            useMaterial3: true,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
