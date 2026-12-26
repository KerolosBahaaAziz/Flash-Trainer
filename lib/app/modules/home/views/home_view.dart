import 'package:flash_trainer_app_bloc/app/data/errors/errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/values/colors.dart';
import '../../../data/values/images.dart';
import '../../../data/values/shadows.dart';
import '../../../data/values/strings.dart';
import '../../../data/widgets/items/user_history_list_item.dart';
import '../../../data/widgets/reusable_app_bar.dart';
import '../../../data/widgets/reusable_background.dart';
import '../../../data/widgets/reusable_button.dart';
import '../../../data/widgets/reusable_main_app.dart';
import '../../../data/widgets/reusable_text.dart';
import '../../../data/widgets/reusable_text_field.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_controller.dart';
import 'screens/bluetooth_screen.dart';
import 'screens/more_screen.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ReusableBackground(
        bottomNavigationBar: _buildBottomNavigationBar(),
        children: [
          // Top Bar with Profile icon (left) and Pod icon (right)
          ReusableAppBar(
            title: AppStrings.appName,
            leftIcon: Icons.account_circle,
            leftOnTap: () => Get.toNamed(Routes.PROFILE),
            twoIcon: true,
            rightIcon: Icons.podcasts,
            rightOnTap: () => Get.to(const BluetoothScreen()),
          ),
          ReusableMain(
            children: [
              _buildTabBody(controller.currentTabIndex.value),
            ],
          ),
          SizedBox(height: 80.h), // Space for bottom navigation bar
        ],
      ),
    );
  }

  // MARK: Tab Body Router (0: Home, 1: Start, 2: Create, 3: Analysis, 4: More)
  Widget _buildTabBody(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildStartTab();
      case 2:
        return _buildCreateTrainingTab();
      case 3:
        return _buildAnalysisTab();
      case 4:
        return const MoreScreen();
      default:
        return _buildHomeTab();
    }
  }

  // MARK: Tab 0 - Home Tab
  Widget _buildHomeTab() {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(vertical: 5.h, horizontal: 10.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const ReusableText(text: AppStrings.bluetoothDevice),
              Obx(
                () => ReusableText(
                  text: controller
                      .getDeviceName(
                          controller.bluetoothServices.connectedDevice.value)
                      .value,
                  textColor: AppColors.primaryElementBg,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        ReusableTextField(
          hintText: AppStrings.search,
          withImage: true,
          imageName: AppImages.search,
          onChanged: controller.searching,
        ),
        const ReusableText(
          text: AppStrings.homeSupTitle,
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 15.h),
        Container(
          clipBehavior: Clip.hardEdge,
          width: double.infinity,
          height: 180.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25.w),
          ),
          child: const Image(
            image: AssetImage(AppImages.Home_page_images),
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: 20.h),
        Obx(
          () => ReusableButton(
            title: AppStrings.startTraining,
            background:
                controller.bluetoothServices.connectedDevice.value != null
                    ? AppColors.primaryElement
                    : AppColors.primaryElementBg,
            onTap: () {
              if (controller.bluetoothServices.connectedDevice.value !=
                  null) {
                Get.offAllNamed(Routes.TRAINING);
              } else {
                AppErrorMsg.toastError(msg: "Please connect to device");
              }
            },
          ),
        ),
      ],
    );
  }

  // MARK: Tab 1 - Start Tab
  Widget _buildStartTab() {
    return Column(
      children: [
        SizedBox(height: 10.h),
        const ReusableText(
          text: "Start Training",
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 5.h),
        const ReusableText(
          text: "Connect your pods and launch your session",
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 20.h),

        // Pod Connection Card
        Container(
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            color: AppColors.primarySecondaryBackground,
            borderRadius: BorderRadius.circular(20.w),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.podcasts,
                      color: AppColors.primaryElement, size: 28.sp),
                  SizedBox(width: 10.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ReusableText(
                        text: AppStrings.bluetoothDevice,
                        fontWeight: FontWeight.bold,
                      ),
                      Obx(
                        () => ReusableText(
                          text: controller
                              .getDeviceName(controller
                                  .bluetoothServices.connectedDevice.value)
                              .value,
                          fontSize: 12,
                          textColor: AppColors.primarySecondaryElementText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Get.to(const BluetoothScreen()),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryElement,
                    borderRadius: BorderRadius.circular(10.w),
                  ),
                  child: const ReusableText(
                    text: "Pods",
                    textColor: AppColors.primaryElementText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 30.h),

        Obx(
          () => ReusableButton(
            title: AppStrings.startTraining,
            background:
                controller.bluetoothServices.connectedDevice.value != null
                    ? AppColors.primaryElement
                    : AppColors.primaryElementBg,
            onTap: () {
              if (controller.bluetoothServices.connectedDevice.value !=
                  null) {
                Get.offAllNamed(Routes.TRAINING);
              } else {
                AppErrorMsg.toastError(msg: "Please connect to device");
              }
            },
          ),
        ),
      ],
    );
  }

  // MARK: Tab 2 - Create Training Tab
  Widget _buildCreateTrainingTab() {
    return Column(
      children: [
        SizedBox(height: 10.h),
        const ReusableText(
          text: "Create Training",
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 5.h),
        const ReusableText(
          text: "Set up a custom training workout",
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
        ),
        SizedBox(height: 20.h),

        // Name Field
        const Align(
          alignment: Alignment.centerLeft,
          child: ReusableText(
            text: AppStrings.name,
            fontWeight: FontWeight.bold,
          ),
        ),
        ReusableTextField(
          hintText: AppStrings.enterName,
          onChanged: (val) => controller.customTrainingName.value = val,
        ),

        // Time Field
        const Align(
          alignment: Alignment.centerLeft,
          child: ReusableText(
            text: AppStrings.time,
            fontWeight: FontWeight.bold,
          ),
        ),
        ReusableTextField(
          hintText: AppStrings.enterTime,
          keyboardType: TextInputType.number,
          onChanged: (val) => controller.customTrainingTime.value = val,
        ),

        SizedBox(height: 10.h),

        // Active Pod Count selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const ReusableText(
              text: AppStrings.activePodCount,
              fontWeight: FontWeight.bold,
            ),
            Obx(
              () => Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      if (controller.activePodCount.value > 1) {
                        controller.activePodCount.value--;
                      }
                    },
                  ),
                  ReusableText(
                    text: "${controller.activePodCount.value}",
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () {
                      controller.activePodCount.value++;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: 20.h),

        ReusableButton(
          title: AppStrings.save,
          background: AppColors.primaryElement,
          onTap: controller.saveCustomTraining,
        ),
      ],
    );
  }

  // MARK: Tab 3 - Analysis Tab
  Widget _buildAnalysisTab() {
    return Column(
      children: [
        SizedBox(height: 10.h),
        const ReusableText(
          text: "Performance Analysis",
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 5.h),
        const ReusableText(
          text: "Track your stats and progress",
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
        ),
        SizedBox(height: 20.h),

        // Statistics Cards Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatCard(
              title: "Trainings",
              value: "${controller.users.length}",
              icon: Icons.fitness_center,
            ),
            _buildStatCard(
              title: "Avg Time",
              value: "0.45s",
              icon: Icons.timer,
            ),
            _buildStatCard(
              title: "Accuracy",
              value: "96%",
              icon: Icons.check_circle_outline,
            ),
          ],
        ),

        SizedBox(height: 20.h),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const ReusableText(
              text: "Recent Activity",
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            GestureDetector(
              onTap: () => Get.offAllNamed(Routes.HISTROY),
              child: const ReusableText(
                text: "View All",
                fontSize: 13,
                textColor: AppColors.primaryElement,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        SizedBox(height: 10.h),

        // User History preview
        controller.users.isEmpty
            ? Container(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: const ReusableText(
                  text: "No training history recorded yet.",
                  textColor: AppColors.primarySecondaryElementText,
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount:
                    controller.users.length > 3 ? 3 : controller.users.length,
                itemBuilder: (context, index) {
                  final user = controller.users[index];
                  return UserHistoryListItem(
                    name: user.userName,
                    trainingCount: "${user.training.length}",
                  );
                },
              ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: 95.w,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.primarySecondaryBackground,
        borderRadius: BorderRadius.circular(15.w),
        boxShadow: const [AppShadows.greyShadow],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryElement, size: 24.sp),
          SizedBox(height: 5.h),
          ReusableText(
            text: value,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          SizedBox(height: 2.h),
          ReusableText(
            text: title,
            fontSize: 11,
            textColor: AppColors.primarySecondaryElementText,
          ),
        ],
      ),
    );
  }

  // MARK: Bottom Navigation Bar with 5 Taps (home, start, create, analysis, more)
  Widget _buildBottomNavigationBar() {
    final tabs = [
      {'icon': Icons.home, 'label': 'Home'},
      {'icon': Icons.play_circle_fill, 'label': 'Start'},
      {'icon': Icons.add_circle_outline, 'label': 'Create'},
      {'icon': Icons.analytics_outlined, 'label': 'Analysis'},
      {'icon': Icons.more_horiz, 'label': 'More'},
    ];

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: AppColors.primaryElementText,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25.w),
          topRight: Radius.circular(25.w),
        ),
        boxShadow: const [
          AppShadows.greyShadow,
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(tabs.length, (index) {
          final isSelected = controller.currentTabIndex.value == index;
          return GestureDetector(
            onTap: () => controller.changeTab(index),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  tabs[index]['icon'] as IconData,
                  color: isSelected
                      ? AppColors.primaryElement
                      : AppColors.primaryThirdElementText,
                  size: isSelected ? 26.sp : 22.sp,
                ),
                SizedBox(height: 3.h),
                ReusableText(
                  text: tabs[index]['label'] as String,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                  textColor: isSelected
                      ? AppColors.primaryElement
                      : AppColors.primaryThirdElementText,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
