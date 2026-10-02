import 'package:alpha_go/controllers/vibe_controller.dart';
import 'package:alpha_go/controllers/wallet_controller.dart';
import 'package:alpha_go/models/const_model.dart';
import 'package:alpha_go/services/secure_store.dart';
import 'package:alpha_go/views/widgets/navbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Saves the recovery phrase on this phone, before any network call (audit H1), and only then
/// says it is done. Shows the VIBE (Aptos testnet) address that comes from the phrase.
class WalletCreatedScreen extends StatefulWidget {
  const WalletCreatedScreen({super.key, required this.isImport});
  final bool isImport;
  @override
  State<WalletCreatedScreen> createState() => _WalletCreatedScreenState();
}

class _WalletCreatedScreenState extends State<WalletCreatedScreen> {
  final WalletController controller = Get.find();
  String? aptosAddress;
  String? error;
  bool saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => save());
  }

  Future<void> save() async {
    setState(() => error = null);
    try {
      final phrase = controller.mnemonic;
      final password = controller.password;
      if (phrase == null || phrase.isEmpty || password == null) {
        throw StateError('missing phrase or password');
      }
      await SecureStore.saveWallet(phrase, password);
      controller.password = null;
      controller.unlocked = true;
      final addr = await VibeController.addressFor(phrase);
      if (!mounted) return;
      setState(() {
        saved = true;
        aptosAddress = addr;
      });
      if (Constants.bitcoinEnabled) {
        // The Bitcoin wallet is optional and must never block the account.
        try {
          await controller.createOrRestoreOrdinalWallet();
          await controller.createOrRestoreFundingWallet();
        } catch (_) {}
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not save your recovery phrase on this phone. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(fontFamily: 'Roboto', fontSize: 15.sp, height: 1.4);
    return PopScope(
      canPop: false,
      child: Container(
        decoration: const BoxDecoration(
            image: DecorationImage(image: AssetImage('assets/bg.jpg'), fit: BoxFit.cover)),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: CustomNavBar(
            leadingWidget: const SizedBox(),
            actionWidgets: SizedBox(
              width: 76.w,
              child: Text(saved ? (widget.isImport ? 'Account restored' : 'Account ready') : 'Saving…',
                  style: TextStyle(color: Constants.gold, fontSize: 20.sp, fontFamily: 'Cinzel')),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 4.h),
            child: error != null
                ? Column(children: [
                    Text(error!, style: body.copyWith(color: Colors.redAccent)),
                    SizedBox(height: 3.h),
                    ElevatedButton(style: Constants.buttonStyle, onPressed: save, child: const Text('Try again')),
                  ])
                : !saved
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Your recovery phrase is saved on this phone. Your testnet VIBE can be sent to this address:',
                            style: body,
                          ),
                          SizedBox(height: 2.h),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: aptosAddress!));
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(content: Text('Address copied')));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  border: Border.all(color: Constants.gold),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Row(children: [
                                Expanded(child: Text(aptosAddress!, style: const TextStyle(fontFamily: 'Roboto', fontSize: 13))),
                                const Icon(Icons.copy, size: 18, color: Constants.gold),
                              ]),
                            ),
                          ),
                          if (!Constants.bitcoinEnabled) ...[
                            SizedBox(height: 2.h),
                            Text(
                              'The Bitcoin wallet is switched off in this test build. Do not send bitcoin to the app.',
                              style: body.copyWith(color: Colors.white70, fontSize: 13.sp),
                            ),
                          ],
                          SizedBox(height: 4.h),
                          ElevatedButton(
                            style: Constants.buttonStyle,
                            onPressed: () => context.pushReplacement('/account'),
                            child: const Text('Continue'),
                          ),
                        ],
                      ),
          ),
        ),
      ),
    );
  }
}
