import 'package:alpha_go/models/const_model.dart';
import 'package:alpha_go/services/secure_store.dart';
import 'package:alpha_go/services/secure_window.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Shows the recovery phrase again after the password is entered (audit H1). Screenshots are blocked.
class ShowPhraseScreen extends StatefulWidget {
  const ShowPhraseScreen({super.key});

  @override
  State<ShowPhraseScreen> createState() => _ShowPhraseScreenState();
}

class _ShowPhraseScreenState extends State<ShowPhraseScreen> {
  final password = TextEditingController();
  List<String>? words;
  String? error;

  @override
  void initState() {
    super.initState();
    SecureWindow.on();
  }

  @override
  void dispose() {
    SecureWindow.off();
    super.dispose();
  }

  Future<void> reveal() async {
    if (!await SecureStore.checkPassword(password.text)) {
      setState(() => error = 'That is not your app password.');
      return;
    }
    final phrase = await SecureStore.mnemonic();
    setState(() => words = phrase?.split(' '));
  }

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(fontFamily: 'Roboto', fontSize: 15.sp, height: 1.4);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_ios, color: Constants.gold)),
        title: Text('Recovery phrase', style: TextStyle(fontFamily: 'Cinzel', color: Constants.gold, fontSize: 18.sp)),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        children: words == null
            ? [
                Text('Enter your app password to show your recovery phrase. Make sure nobody can see your screen.', style: body),
                SizedBox(height: 2.h),
                TextField(
                  controller: password,
                  obscureText: true,
                  style: Constants.inputStyle,
                  decoration: Constants.inputDecoration.copyWith(labelText: 'App password'),
                  onSubmitted: (_) => reveal(),
                ),
                if (error != null)
                  Padding(
                    padding: EdgeInsets.only(top: 1.h),
                    child: Text(error!, style: const TextStyle(color: Colors.redAccent, fontFamily: 'Roboto')),
                  ),
                SizedBox(height: 2.h),
                ElevatedButton(style: Constants.buttonStyle, onPressed: reveal, child: const Text('Show')),
              ]
            : [
                Text('Keep these words private. Anyone who has them controls this account.', style: body),
                SizedBox(height: 2.h),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var i = 0; i < words!.length; i++)
                    Container(
                      width: 27.w,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          border: Border.all(color: Constants.gold), borderRadius: BorderRadius.circular(8)),
                      child: Text('${i + 1}. ${words![i]}', style: const TextStyle(fontFamily: 'Roboto')),
                    ),
                ]),
              ],
      ),
    );
  }
}
