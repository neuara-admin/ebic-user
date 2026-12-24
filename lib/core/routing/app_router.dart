import 'package:flutter/material.dart';
import 'app_routes.dart';

// Splash & Auth
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/welcome_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/otp_verification_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/reset_password_screen.dart';
import '../../features/auth/account_recovery_screen.dart';
import '../../features/profile/account_deactivation_screen.dart';
import '../../features/profile/account_deletion_screen.dart';
import '../auth/session_manager.dart';

// Home & Shell
import '../../features/home/main_nav_shell.dart';

// Chef Booking & Catalogue
import '../../features/chef_booking/booking_type_screen.dart';
import '../../features/chef_booking/assigned_meal_screen.dart';
import '../../features/chef_booking/quote_review_screen.dart';
import '../../features/chef_booking/payment_checkout_screen.dart';
import '../../features/chef_booking/booking_confirmation_screen.dart';
import '../../features/chef_booking/booking_failure_screen.dart';
import '../../features/chef_booking/chef_tracking_screen.dart';
import '../../features/catalogue/catalogue_screen.dart';

// Preparation
import '../../features/preparation/preparation_checklist_screen.dart';

// Health Pass (Module 4 Sections 33–49)
import '../../features/health_pass/health_pass_screen.dart';
import '../../features/health_pass/plans_screen.dart';
import '../../features/health_pass/plan_comparison_screen.dart';
import '../../features/health_pass/plan_configure_screen.dart';
import '../../features/health_pass/quote_review_screen.dart' as hp_review;
import '../../features/health_pass/pass_payment_screen.dart';
import '../../features/health_pass/activation_screen.dart';
import '../../features/health_pass/benefits_screen.dart';
import '../../features/health_pass/usage_screen.dart';
import '../../features/health_pass/renewal_screen.dart';
import '../../features/health_pass/history_screen.dart';
import '../../features/health_pass/purchase_pass_screen.dart';

// Dietitian & Consultations
import '../../shared/models/dietitian_model.dart';
import '../../features/dietitian/dietitian_list_screen.dart';
import '../../features/dietitian/dietitian_profile_screen.dart';
import '../../features/dietitian/dietitian_chat_screen.dart';
import '../../features/consultation/book_consultation_screen.dart';
import '../../features/consultation/consultation_review_screen.dart';
import '../../features/consultation/consultation_list_screen.dart';
import '../../features/consultation/consultation_detail_screen.dart';
import '../../features/consultation/video_consultation_screen.dart';
import '../../features/consultation/consultation_summary_screen.dart';

// Diet Plan & Health Data
import '../../features/diet_plan/diet_plan_screen.dart';
import '../../features/health/health_profile_screen.dart';
import '../../features/health/presentation/screens/health_goals_screen.dart';
import '../../features/health/presentation/screens/allergies_screen.dart';
import '../../features/health/presentation/screens/health_metrics_screen.dart';
import '../../features/health/presentation/screens/health_data_permissions_screen.dart';
import '../../features/health_progress/presentation/screens/health_progress_screen.dart';
import '../../features/health_progress/presentation/screens/progress_timeline_screen.dart';
import '../../features/health_documents/presentation/screens/health_documents_screen.dart';
import '../../features/health_documents/presentation/screens/upload_health_document_screen.dart';
import '../../features/health_documents/presentation/screens/document_details_screen.dart';
import '../../features/health_documents/presentation/screens/document_preview_screen.dart';
import '../../features/health_documents/domain/entities/health_document_entity.dart';
import '../../features/health/presentation/screens/connected_sources_screen.dart';
import '../../features/health/presentation/screens/health_metric_detail_screen.dart';

// Orders
import '../../features/orders/order_detail_screen.dart';

// Profile & Settings
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/household_screen.dart';
import '../../features/profile/member_form_screen.dart';
import '../../features/profile/addresses_screen.dart';
import '../../features/profile/address_form_screen.dart';
import '../../features/profile/preferences_screen.dart';
import '../../features/profile/wallet_credits_screen.dart';
import '../../features/profile/credit_transaction_detail_screen.dart';
import '../../features/profile/promotions_screen.dart';
import '../../features/profile/support_screen.dart';
import '../../features/profile/notifications_screen.dart';
import '../../features/profile/privacy_screen.dart';
import '../../features/profile/security_screen.dart';
import '../../features/referrals/presentation/referral_home_screen.dart';
import '../../features/referrals/presentation/referral_history_screen.dart';
import '../../features/system/app_update_screen.dart';
import '../../features/system/not_found_screen.dart';
import '../../features/system/network_error_screen.dart';
import '../../features/system/server_issue_screen.dart';

// Shared models
import '../../shared/models/consultation_model.dart';
import '../../shared/models/health_pass_model.dart';
import '../../shared/models/household_member_model.dart';
import '../../shared/models/address_model.dart';
import '../../shared/models/order_model.dart';

class AppRouter {
  /// Section 62 — Centralized Route Guard public routes (accessible by guests without login/signup)
  static final Set<String> _publicRoutes = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.welcome,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.otp,
    AppRoutes.forgotPassword,
    AppRoutes.resetPassword,
    AppRoutes.accountRecovery,
    AppRoutes.appUpdate,
    AppRoutes.notFound,
    AppRoutes.networkError,
    AppRoutes.serverError,
    AppRoutes.mainShell,
    AppRoutes.home,
    AppRoutes.meals,
    AppRoutes.health,
    AppRoutes.orders,
    AppRoutes.profile,
    AppRoutes.healthPass,
    AppRoutes.healthPassPlans,
    AppRoutes.healthPassComparison,
    AppRoutes.healthPassBenefits,
    AppRoutes.bookChefCatalogue,
  };

  /// Saved route and args for session-aware return navigation (Section 63)
  static String? intendedDestinationRoute;
  static dynamic intendedDestinationArgs;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? AppRoutes.splash;
    final args = settings.arguments;

    // Centralized Authentication Guard (Section 62)
    final isAuthed = SessionManager().isAuthenticated;
    if (!_publicRoutes.contains(routeName) && !isAuthed) {
      intendedDestinationRoute = routeName;
      intendedDestinationArgs = args;
      return MaterialPageRoute(
        builder: (_) => const LoginScreen(),
        settings: const RouteSettings(name: AppRoutes.login),
      );
    }

    switch (routeName) {
      // Entry & Auth
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case AppRoutes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.otp:
        final phone = (args is Map ? args['phone'] : null) ?? '';
        final purpose =
            (args is Map ? args['purpose'] : null) as String? ?? 'LOGIN';
        final name = (args is Map ? args['name'] : null) as String?;
        final email = (args is Map ? args['email'] : null) as String?;
        final referralCode =
            (args is Map ? args['referralCode'] : null) as String?;
        final devCode = (args is Map ? args['devCode'] : null) as String?;
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            phone: phone,
            purpose: purpose,
            name: name,
            email: email,
            referralCode: referralCode,
            devCode: devCode,
          ),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case AppRoutes.resetPassword:
        final token = (args is Map ? args['token'] : null) as String?;
        final phone = (args is Map ? args['phone'] : null) as String?;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(token: token, phone: phone),
        );
      case AppRoutes.accountRecovery:
        return MaterialPageRoute(builder: (_) => const AccountRecoveryScreen());
      case AppRoutes.accountDeactivation:
        return MaterialPageRoute(
          builder: (_) => const AccountDeactivationScreen(),
        );
      case AppRoutes.accountDeletion:
        return MaterialPageRoute(builder: (_) => const AccountDeletionScreen());

      // Shell & Tabs
      case AppRoutes.mainShell:
        final tab = (args is int) ? args : 0;
        return MaterialPageRoute(builder: (_) => MainNavShell(initialTab: tab));
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const MainNavShell(initialTab: 0),
        );
      case AppRoutes.health:
        return MaterialPageRoute(
          builder: (_) => const MainNavShell(initialTab: 1),
        );
      case AppRoutes.orders:
        return MaterialPageRoute(
          builder: (_) => const MainNavShell(initialTab: 2),
        );
      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const MainNavShell(initialTab: 4),
        );

      // Chef Booking
      case AppRoutes.bookChef:
        return MaterialPageRoute(builder: (_) => const BookingTypeScreen());
      case AppRoutes.bookChefAssigned:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AssignedMealScreen(),
        );
      case AppRoutes.bookChefCatalogue:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CatalogueScreen(),
        );
      case AppRoutes.bookChefQuote:
        final config = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => QuoteReviewScreen(bookingConfig: config),
        );
      case AppRoutes.bookChefPayment:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => PaymentCheckoutScreen(checkoutData: data),
        );
      case AppRoutes.bookChefConfirmation:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => BookingConfirmationScreen(confirmationData: data),
        );
      case AppRoutes.bookChefFailure:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => BookingFailureScreen(failureData: data),
        );
      case AppRoutes.chefTracking:
        final orderId =
            (args is Map ? args['orderId'] : args)?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => ChefTrackingScreen(orderId: orderId),
        );
      case AppRoutes.preparationChecklist:
        final orderId =
            (args is Map ? args['orderId'] : args)?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => PreparationChecklistScreen(orderId: orderId),
        );
      case AppRoutes.orderDetail:
        final orderId =
            (args is Map ? args['orderId'] : args)?.toString() ?? '';
        final initialOrder = (args is Map && args['order'] is OrderModel)
            ? args['order'] as OrderModel
            : null;
        return MaterialPageRoute(
          builder: (_) =>
              OrderDetailScreen(orderId: orderId, initialOrder: initialOrder),
        );

      // Health Pass (Module 4 Sections 33–49)
      case AppRoutes.healthPass:
        return MaterialPageRoute(builder: (_) => const HealthPassScreen());
      case AppRoutes.healthPassPlans:
        return MaterialPageRoute(builder: (_) => const HealthPassPlansScreen());
      case AppRoutes.healthPassComparison:
        return MaterialPageRoute(
          builder: (_) => const HealthPassComparisonScreen(),
        );
      case AppRoutes.healthPassConfigure:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => HealthPassConfigureScreen(arguments: data),
        );
      case AppRoutes.healthPassReview:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) =>
              hp_review.HealthPassQuoteReviewScreen(arguments: data),
        );
      case AppRoutes.healthPassPayment:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => HealthPassPaymentScreen(arguments: data),
        );
      case AppRoutes.healthPassActivation:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => HealthPassActivationScreen(arguments: data),
        );
      case AppRoutes.healthPassBenefits:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => HealthPassBenefitsScreen(arguments: data),
        );
      case AppRoutes.healthPassUsage:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => HealthPassUsageScreen(arguments: data),
        );
      case AppRoutes.healthPassRenew:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => HealthPassRenewalScreen(arguments: data),
        );
      case AppRoutes.healthPassHistory:
        return MaterialPageRoute(
          builder: (_) => const HealthPassHistoryScreen(),
        );
      case AppRoutes.healthPassPurchase:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => PurchasePassScreen(purchaseData: data),
        );

      // Dietitian & Consultations
      case AppRoutes.dietitian:
        if (args is Map && args['dietitian'] is DietitianModel) {
          final pass = args['pass'] is ActiveHealthPassModel
              ? args['pass'] as ActiveHealthPassModel
              : (args['initialPass'] is ActiveHealthPassModel
                  ? args['initialPass'] as ActiveHealthPassModel
                  : null);
          return MaterialPageRoute(
            builder: (_) => DietitianProfileScreen(
              dietitian: args['dietitian'] as DietitianModel,
              initialPass: pass,
            ),
          );
        } else if (args is DietitianModel) {
          return MaterialPageRoute(
            builder: (_) => DietitianProfileScreen(dietitian: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const DietitianListScreen());
      case AppRoutes.dietitianChat:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        DietitianModel dietitian;
        if (data['dietitian'] is DietitianModel) {
          dietitian = data['dietitian'] as DietitianModel;
        } else if (data['dietitian'] is Map<String, dynamic>) {
          dietitian = DietitianModel.fromJson(
            data['dietitian'] as Map<String, dynamic>,
          );
        } else {
          dietitian = DietitianModel(
            id: data['dietitianId']?.toString() ?? 'dietitian_primary',
            name: data['dietitianName']?.toString() ?? 'Clinical Dietitian',
            qualification:
                data['dietitianQualification']?.toString() ??
                'Clinical Nutritionist (RD)',
          );
        }
        final activePass = data['activePass'] as ActiveHealthPassModel?;
        final memberId = data['memberId'] as String?;
        return MaterialPageRoute(
          builder: (_) => DietitianChatScreen(
            dietitian: dietitian,
            activePass: activePass,
            memberId: memberId,
          ),
        );
      case AppRoutes.consultationBook:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => BookConsultationScreen(arguments: data),
        );
      case AppRoutes.consultationReview:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => ConsultationReviewScreen(arguments: data),
        );
      case AppRoutes.consultationsList:
        return MaterialPageRoute(
          builder: (_) => const ConsultationListScreen(),
        );
      case AppRoutes.consultationDetail:
        final consultModel = (args is Map
            ? args['consultation']
            : (args is ConsultationModel ? args : null));
        final consultId = (args is Map
            ? args['id'] ?? args['consultationId']
            : (args is String ? args : null));
        return MaterialPageRoute(
          builder: (_) => ConsultationDetailScreen(
            initialConsultation: consultModel is ConsultationModel
                ? consultModel
                : null,
            consultationId: consultId?.toString(),
          ),
        );
      case AppRoutes.consultationVideo:
        final data = (args is Map ? args['consultation'] : null);
        if (data is ConsultationModel) {
          return MaterialPageRoute(
            builder: (_) => VideoConsultationScreen(consultation: data),
          );
        }
        // Opened without a consultation — show the real list instead of a placeholder.
        return MaterialPageRoute(
          builder: (_) => const ConsultationListScreen(),
        );
      case AppRoutes.consultationSummary:
        final data = (args is Map ? args['consultation'] : null);
        if (data is ConsultationModel) {
          return MaterialPageRoute(
            builder: (_) => ConsultationSummaryScreen(consultation: data),
          );
        }
        // Opened without a consultation — show the real list instead of a placeholder.
        return MaterialPageRoute(
          builder: (_) => const ConsultationListScreen(),
        );

      // Diet Plan & Health
      case AppRoutes.dietPlan:
        return MaterialPageRoute(builder: (_) => const DietPlanScreen());
      case AppRoutes.healthProfile:
        return MaterialPageRoute(builder: (_) => const HealthProfileScreen());
      case AppRoutes.healthGoals:
        final memberId =
            (args is Map ? args['memberId'] : args)?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => HealthGoalsScreen(memberId: memberId),
        );
      case AppRoutes.healthAllergies:
        final memberId =
            (args is Map ? args['memberId'] : args)?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => AllergiesScreen(memberId: memberId),
        );
      case AppRoutes.healthMetrics:
        final memberId =
            (args is Map ? args['memberId'] : args)?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => HealthMetricsScreen(memberId: memberId),
        );
      case AppRoutes.healthPermissions:
        final memberId =
            (args is Map ? args['memberId'] : args)?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => HealthDataPermissionsScreen(memberId: memberId),
        );
      case AppRoutes.healthProgress:
        final memberId = (args is Map ? args['memberId'] : args)?.toString();
        return MaterialPageRoute(
          builder: (_) => HealthProgressScreen(initialMemberId: memberId),
        );
      case AppRoutes.progressTimeline:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => ProgressTimelineScreen(
            memberId: data['memberId']?.toString() ?? '',
            memberName: data['memberName']?.toString() ?? 'Member',
          ),
        );
      case AppRoutes.connectedSources:
        return MaterialPageRoute(
          builder: (_) => const ConnectedSourcesScreen(),
        );
      case AppRoutes.healthMetricDetail:
        final metricType = (args is Map ? args['type'] : args)?.toString() ?? 'steps';
        return MaterialPageRoute(
          builder: (_) => HealthMetricDetailScreen(metricType: metricType),
        );
      case AppRoutes.healthDocuments:
        final memberId = (args is Map ? args['memberId'] : args)?.toString();
        return MaterialPageRoute(
          builder: (_) => HealthDocumentsScreen(initialMemberId: memberId),
        );
      case AppRoutes.healthDocumentUpload:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => UploadHealthDocumentScreen(
            memberId: data['memberId']?.toString() ?? '',
            memberName: data['memberName']?.toString() ?? 'Member',
            availableCategories:
                (data['categories'] as List<dynamic>?)
                    ?.whereType<DocumentCategoryItem>()
                    .toList() ??
                const [],
          ),
        );
      case AppRoutes.healthDocumentDetail:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => DocumentDetailsScreen(
            documentId: data['documentId']?.toString() ?? '',
            memberId: data['memberId']?.toString() ?? '',
          ),
        );
      case AppRoutes.healthDocumentPreview:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => DocumentPreviewScreen(
            documentId: data['documentId']?.toString() ?? '',
            title: data['title']?.toString() ?? 'Document',
            fileExtension: data['fileExtension']?.toString() ?? 'PDF',
            mimeType: data['mimeType']?.toString(),
          ),
        );

      // Profile & Settings
      case AppRoutes.editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      case AppRoutes.household:
        return MaterialPageRoute(builder: (_) => const HouseholdScreen());
      case AppRoutes.memberForm:
        final member = args is HouseholdMemberModel ? args : null;
        return MaterialPageRoute(
          builder: (_) => MemberFormScreen(memberToEdit: member),
        );
      case AppRoutes.addresses:
        final isPicker = args is bool
            ? args
            : (args is Map ? args['isPicker'] == true : false);
        return MaterialPageRoute(
          builder: (_) => AddressesScreen(isPicker: isPicker),
        );
      case AppRoutes.addressForm:
        final address = args is AddressModel ? args : null;
        return MaterialPageRoute(
          builder: (_) => AddressFormScreen(addressToEdit: address),
        );
      case AppRoutes.preferences:
        return MaterialPageRoute(builder: (_) => const PreferencesScreen());
      case AppRoutes.walletCredits:
        return MaterialPageRoute(builder: (_) => const WalletCreditsScreen());
      case AppRoutes.creditTransactionDetail:
        final tx = (args is Map<String, dynamic>) ? args : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => CreditTransactionDetailScreen(transaction: tx),
        );
      case AppRoutes.promotions:
        return MaterialPageRoute(builder: (_) => const PromotionsScreen());
      case AppRoutes.referrals:
        return MaterialPageRoute(builder: (_) => const ReferralHomeScreen());
      case AppRoutes.referralHistory:
        return MaterialPageRoute(builder: (_) => const ReferralHistoryScreen());
      case AppRoutes.support:
        return MaterialPageRoute(builder: (_) => const SupportScreen());
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case AppRoutes.privacy:
        return MaterialPageRoute(builder: (_) => const PrivacyScreen());
      case AppRoutes.security:
        return MaterialPageRoute(builder: (_) => const SecurityScreen());
      case AppRoutes.appUpdate:
        final data = (args is Map<String, dynamic>)
            ? args
            : <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => AppUpdateScreen(
            isForced: data['isForced'] == true,
            latestVersion: data['latestVersion']?.toString(),
            updateUrl: data['updateUrl']?.toString(),
          ),
        );
      case AppRoutes.notFound:
        final message = args is String ? args : null;
        return MaterialPageRoute(
          builder: (_) => NotFoundScreen(message: message),
        );
      case AppRoutes.networkError:
        final map = (args is Map ? args : null);
        final customMsg = map?['message'] as String?;
        final onRetry = map?['onRetry'] as VoidCallback?;
        return MaterialPageRoute(
          builder: (_) => NetworkErrorScreen(
            customMessage: customMsg,
            onRetry: onRetry,
          ),
        );
      case AppRoutes.serverError:
        final map = (args is Map ? args : null);
        final isMaint = map?['isMaintenance'] == true;
        final downtime = map?['estimatedDowntime'] as String?;
        final onRetry = map?['onRetry'] as VoidCallback?;
        return MaterialPageRoute(
          builder: (_) => ServerIssueScreen(
            isMaintenance: isMaint,
            estimatedDowntime: downtime,
            onRetry: onRetry,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => NotFoundScreen(
            message: 'Route "${settings.name}" could not be found.',
          ),
        );
    }
  }
}
