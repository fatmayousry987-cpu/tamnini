// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../settings/data/settings_store.dart';
import 'name_page.dart';

/// First-launch pages: welcome, her name, how it works. Then the permissions.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.settingsStore});

  final SettingsStore settingsStore;

  static const ValueKey<String> dotsKey = ValueKey<String>('onboarding-dots');
  static const ValueKey<String> nextKey = ValueKey<String>('onboarding-next');

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final TextEditingController _name = TextEditingController();
  int _page = 0;
  bool _nameError = false;

  static const int _pageCount = 3;

  /// The index of the name page.
  static const int _namePageIndex = 1;

  @override
  void initState() {
    super.initState();
    _name.text = widget.settingsStore.userName;
  }

  @override
  void dispose() {
    _controller.dispose();
    _name.dispose();
    super.dispose();
  }

  /// Saves the name. Returns false when the field is empty.
  Future<bool> _saveName() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return false;
    }
    setState(() => _nameError = false);
    await widget.settingsStore.setUserName(name);
    return true;
  }

  Future<void> _next() async {
    if (_page == _namePageIndex) {
      final saved = await _saveName();
      if (!saved || !mounted) return;
    }

    if (_page >= _pageCount - 1) {
      if (!mounted) return;
      context.go('/permissions');
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _skip() async {
    // A name she typed on the way is kept, even when she skips.
    if (_name.text.trim().isNotEmpty) {
      await _saveName();
    }
    if (!mounted) return;
    context.go('/permissions');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.page.w,
                vertical: AppSpacing.xs.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _skip,
                    child: Text(
                      'تخطّي',
                      style: TextStyle(fontSize: AppText.body.sp),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) => setState(() => _page = index),
                children: [
                  const _WelcomePage(),
                  NamePage(
                    controller: _name,
                    showError: _nameError,
                    onSubmitted: _next,
                  ),
                  const _HowItWorksPage(),
                ],
              ),
            ),
            Row(
              key: OnboardingScreen.dotsKey,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < _pageCount; index++)
                  Container(
                    width: index == _page ? 22.w : 8.w,
                    height: 8.r,
                    margin: EdgeInsets.symmetric(horizontal: 3.w),
                    decoration: BoxDecoration(
                      color: index == _page
                          ? context.colors.primary
                          : context.colors.outline,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.page.w,
                AppSpacing.lg.h,
                AppSpacing.page.w,
                AppSpacing.lg.h,
              ),
              child: AppPrimaryButton(
                key: OnboardingScreen.nextKey,
                label: _page == _pageCount - 1 ? 'فهمت، نكمّل' : 'يلا نبدأ',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page one: the name and the shield.
class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      centerVertically: true,
      children: [
        Icon(
          Icons.wb_sunny_outlined,
          size: 34.r,
          color: context.colors.secondary,
        ),
        AppGap(AppSpacing.md),
        Text(
          'طمّنيني',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 42.sp,
            fontWeight: FontWeight.w900,
            color: context.colors.primary,
            height: 1.1,
          ),
        ),
        Center(
          child: Container(
            width: 96.w,
            height: 3.h,
            decoration: BoxDecoration(
              color: context.colors.secondary,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
        ),
        AppGap(AppSpacing.md),
        Text(
          'رايحة فين؟ طمّني أهلك',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.body.sp,
            color: context.colors.textMuted,
          ),
        ),
        AppGap(AppSpacing.xxl),
        Center(
          child: Container(
            width: 148.r,
            height: 148.r,
            decoration: BoxDecoration(
              color: context.colors.surfaceTint,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 100.r,
                height: 100.r,
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shield_outlined,
                  size: 48.r,
                  color: context.colors.onPrimary,
                ),
              ),
            ),
          ),
        ),
        AppGap(AppSpacing.xxl),
        Text(
          'اختاري مدة المشوار، وهنطمن أهلك لو اتأخري',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.body.sp,
            color: context.colors.text,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

/// Page two: the three steps of the trip.
class _HowItWorksPage extends StatelessWidget {
  const _HowItWorksPage();

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      centerVertically: true,
      children: [
        Text(
          'إزاي بيشتغل؟',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.title.sp,
            fontWeight: FontWeight.w900,
            color: context.colors.text,
          ),
        ),
        AppGap(AppSpacing.xl),
        const _StepCard(
          number: '١',
          title: 'ابدئي المشوار',
          body: 'حددي المدة، والعداد هيبدأ',
        ),
        AppGap(AppSpacing.md),
        const _StepCard(
          number: '٢',
          title: 'أكدي إنك وصلتي',
          body: 'لما العداد يخلص هنسألك: إنتِ كويسة؟',
        ),
        AppGap(AppSpacing.md),
        const _StepCard(
          number: '٣',
          title: 'لو ماردتيش',
          body:
              'هنفتحلك شاشة فيها أهلك، ولكل واحد زرارين: واتساب والرسائل. '
              'انتي اللي بتدوسي إرسال.',
        ),
        AppGap(AppSpacing.xl),
        Text(
          'الرسالة دايماً بإيدك: التطبيق يفتح واتساب أو الرسايل، '
          'وانتي اللي تدوسي إرسال.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.caption.sp,
            color: context.colors.primary,
            height: 1.7,
          ),
        ),
      ],
    );
  }
}

/// One numbered step of the second page.
class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: context.colors.surfaceTint,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  fontSize: AppText.subtitle.sp,
                  fontWeight: FontWeight.w700,
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppText.subtitle.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    color: context.colors.textMuted,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
