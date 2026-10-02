import 'dart:math';

import 'package:alpha_go/controllers/wallet_controller.dart';
import 'package:alpha_go/models/const_model.dart';
import 'package:alpha_go/services/secure_window.dart';
import 'package:alpha_go/views/widgets/navbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Shows a new recovery phrase, then checks three of its words before going on (audit H1).
/// The phrase cannot be copied and the screen cannot be captured (audit M3).
class GenerateWalletMnemonic extends StatefulWidget {
  const GenerateWalletMnemonic({super.key});

  @override
  State<GenerateWalletMnemonic> createState() => _GenerateWalletMnemonicState();
}

class _GenerateWalletMnemonicState extends State<GenerateWalletMnemonic> {
  final WalletController controller = Get.find();
  List<String> words = [];
  bool checking = false;
  late List<int> asked;
  final answers = List.generate(3, (_) => TextEditingController());
  String? error;

  @override
  void initState() {
    super.initState();
    SecureWindow.on();
    controller.generateMnemonicHandler().then((_) {
      if (!mounted) return;
      setState(() => words = controller.mnemonic!.split(' '));
      final r = Random.secure();
      final picks = <int>{};
      while (picks.length < 3) {
        picks.add(r.nextInt(words.length));
      }
      asked = picks.toList()..sort();
    });
  }

  @override
  void dispose() {
    SecureWindow.off();
    super.dispose();
  }

  void verify() {
    for (var i = 0; i < 3; i++) {
      if (answers[i].text.trim().toLowerCase() != words[asked[i]]) {
        setState(() => error = 'Word ${asked[i] + 1} does not match. Check your written copy.');
        return;
      }
    }
    context.go('/setPassword', extra: [false, false]);
  }

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(fontFamily: 'Roboto', fontSize: 15.sp, height: 1.4);
    return Container(
      decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage("assets/bg.jpg"), fit: BoxFit.cover)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomNavBar(
          leadingWidget: IconButton(
            onPressed: () => checking ? setState(() => checking = false) : context.pop(),
            icon: const Icon(Icons.arrow_back_ios, color: Constants.gold),
          ),
          actionWidgets: SizedBox(
            width: 76.w,
            child: Text(checking ? 'Check your copy' : 'Your recovery phrase',
                style: TextStyle(color: Constants.gold, fontSize: 16.sp, fontFamily: 'Cinzel')),
          ),
        ),
        body: words.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
                child: checking ? _check(body) : _show(body),
              ),
      ),
    );
  }

  Widget _show(TextStyle body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Write these 12 words on paper, in order, and keep them somewhere safe. They are the only way to recover this account on a new phone. Never type them into a website or share them with anyone, including us.',
          style: body,
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < words.length; i++)
              Container(
                width: 27.w,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    border: Border.all(color: Constants.gold),
                    borderRadius: BorderRadius.circular(8)),
                child: Text('${i + 1}. ${words[i]}', style: const TextStyle(fontFamily: 'Roboto')),
              ),
          ],
        ),
        SizedBox(height: 3.h),
        ElevatedButton(
          style: Constants.buttonStyle,
          onPressed: () => setState(() => checking = true),
          child: const Text("I've written them down"),
        ),
      ],
    );
  }

  Widget _check(TextStyle body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('From your written copy, enter these words.', style: body),
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // A real text label, so screen readers say which word to enter.
              Text('Word ${asked[i] + 1}', style: const TextStyle(fontFamily: 'Roboto', color: Constants.gold)),
              const SizedBox(height: 6),
              TextField(
              controller: answers[i],
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.visiblePassword,
              style: Constants.inputStyle,
              decoration: Constants.inputDecoration.copyWith(hintText: 'Word ${asked[i] + 1}'),
            ),
            ]),
          ),
        if (error != null)
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Text(error!, style: const TextStyle(color: Colors.redAccent, fontFamily: 'Roboto')),
          ),
        SizedBox(height: 3.h),
        ElevatedButton(style: Constants.buttonStyle, onPressed: verify, child: const Text('Continue')),
      ],
    );
  }
}
