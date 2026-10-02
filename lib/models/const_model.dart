import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
// import 'package:searchfield/searchfield.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final class Constants {
  static final ButtonStyle buttonStyle = ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll<Color>(Colors.black),
      foregroundColor: const WidgetStatePropertyAll<Color>(Colors.white),
      textStyle: WidgetStatePropertyAll<TextStyle>(TextStyle(
          fontFamily: 'Cinzel', color: Colors.white, fontSize: 17.sp)),
      shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
          RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.sp),
              side: const BorderSide(color: Color(0xffb4914b)))));
  static final InputDecoration inputDecoration = InputDecoration(
    focusColor: Colors.black,
    labelStyle: const TextStyle(
      color: Colors.white,
    ),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.sp),
        borderSide: const BorderSide(
          color: Color(0xffb4914b),
        )),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.sp),
        borderSide: const BorderSide(color: Color(0xffb4914b))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.sp),
        borderSide: const BorderSide(color: Color(0xffb4914b))),
    hintStyle: const TextStyle(color: Colors.white, fontFamily: 'Cinzel'),
    iconColor: Colors.white,
    filled: true,
    fillColor: Colors.black.withValues(alpha: 0.7),
  );
  // static final SearchInputDecoration searchInputDecoration =
  //     SearchInputDecoration();
  static final appBarBottom = PreferredSize(
      preferredSize: Size.fromHeight(2.h),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xffb4914b),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.sp)),
        ),
        height: 0.25.h,
      ));
  static const inputStyle =
      TextStyle(color: Colors.white, fontFamily: 'Roboto');

  // Environment variables from .env file
  static String get mapboxStyleUrl => dotenv.get('MAPBOX_STYLE_URL');
  static String get mapboxToken => dotenv.get('MAPBOX_TOKEN');
  static String get ordiscanApiKey => dotenv.get('ORDISCAN_API_KEY');

  /// Alpha GO accounts, profiles and events. Same accounts as the web guide.
  static String get apiBase =>
      dotenv.get('API_BASE', fallback: 'https://go.alphaprotocol.network');
  static const gold = Color(0xffb4914b);

  /// This build's version, compared with the download page to tell people about updates.
  /// Keep in step with pubspec.yaml.
  static const appVersion = '1.6.1';

  /// The Bitcoin wallet stays hidden until its native library ships and the send paths are
  /// reviewed (audit C1, H2-H4). The recovery phrase still backs the VIBE account.
  static bool get bitcoinEnabled => dotenv.get('BITCOIN_WALLET', fallback: 'off') == 'on';

}
