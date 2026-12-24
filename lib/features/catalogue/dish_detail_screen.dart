import 'package:flutter/material.dart';
import '../../core/auth/session_manager.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/dish_model.dart';
import '../../shared/widgets/dish_video_modal.dart';
import '../../shared/widgets/ebic_dish_image.dart';
import 'cart_service.dart';

class DishDetailScreen extends StatefulWidget {
  final DishModel dish;

  /// Household member whose cart line this screen edits. Defaults to the
  /// member currently selected in the catalogue.
  final String? memberId;
  final String? memberName;

  /// False for prescribed plan meals and for dishes viewed from a quote: the
  /// portions are fixed, so no stepper and no add-to-booking bar.
  final bool bookable;

  /// Portions to show when [bookable] is false (e.g. the prescribed amount).
  final int? fixedServings;

  const DishDetailScreen({
    super.key,
    required this.dish,
    this.memberId,
    this.memberName,
    this.bookable = true,
    this.fixedServings,
  });

  @override
  State<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends State<DishDetailScreen> {
  static const Color _brandPurple = Color(0xFF635BFF);
  static const Color _cyanAccent = Color(0xFF06B6D4);
  static const Color _orangeAccent = Color(0xFFF97316);

  int _servings = 1;
  int _currentImageIndex = 0;
  late final PageController _pageController;
  final Set<String> _checkedIngredients = {};
  bool _ingredientsExpanded = true;

  // Portions already in the cart for this member, 0 when the dish isn't there.
  int _servingsInCart = 0;

  String get _memberId =>
      widget.memberId ?? CartService().selectedMemberId ?? 'self';
  String get _memberName =>
      widget.memberName ?? CartService().selectedMemberName ?? 'Self';

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.72);
    _servings = widget.dish.defaultServings > 0 ? widget.dish.defaultServings : 1;
    if (!widget.bookable) {
      final fixed = widget.fixedServings;
      if (fixed != null && fixed > 0) _servings = fixed;
      return;
    }
    // Start from what is already booked so the count here and on the menu card
    // always agree, and saving replaces it instead of adding on top.
    _servingsInCart = CartService().getServingsForMember(_memberId, widget.dish.id);
    if (_servingsInCart > 0) _servings = _servingsInCart;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openVideo() {
    final videoUrl = widget.dish.videoUrl ??
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4';
    DishVideoModal.show(context, videoUrl: videoUrl, title: widget.dish.name);
  }

  void _toggleIngredientChecked(String ingredientId) {
    setState(() {
      if (_checkedIngredients.contains(ingredientId)) {
        _checkedIngredients.remove(ingredientId);
      } else {
        _checkedIngredients.add(ingredientId);
      }
    });
  }

  void _setServings(int value) {
    if (!widget.bookable) return;
    final clamped = value.clamp(1, 20);
    if (clamped == _servings) return;
    setState(() => _servings = clamped);
  }

  void _handleAddMeals() {
    final dish = widget.dish;
    if (!SessionManager().isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to add dishes to your chef booking.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }
    final updating = _servingsInCart > 0;
    if (updating) {
      CartService().updateServings(dish.id, _servings, memberId: _memberId);
    } else {
      CartService().addDishForMember(
        dish,
        _memberId,
        _memberName,
        servings: _servings,
        replace: true,
      );
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${updating ? "Updated" : "Added"} ${dish.name} ($_servings ${_servings == 1 ? "portion" : "portions"}) ${updating ? "in" : "to"} booking.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;
    final isDark = context.isDark;
    final totalCookTime =
        dish.baseCookTimeMin + (_servings - 1) * dish.perServingIncMin;
    final allImages = dish.allImages;

    return Scaffold(
      backgroundColor: isDark ? AppColors.slate950 : Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.slate950 : Colors.white,
        foregroundColor: isDark ? Colors.white : AppColors.slate900,
        centerTitle: true,
        title: Text(
          dish.cuisine ?? dish.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (dish.videoUrl != null && dish.videoUrl!.isNotEmpty)
            IconButton(
              tooltip: 'Watch recipe video',
              icon: const Icon(Icons.play_circle_outline_rounded),
              onPressed: _openVideo,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Hero Plate / Dish Carousel
              _buildHeroShowcase(allImages, isDark),
              const SizedBox(height: 12),

              // 2. Centered Title & Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      dish.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: isDark ? Colors.white : AppColors.slate900,
                      ),
                    ),
                    if (dish.description != null &&
                        dish.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        dish.description!,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark ? AppColors.slate400 : AppColors.slate500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Centered (-  [Bowl]  +) Stepper
              _buildCenteredStepper(isDark),
              const SizedBox(height: 18),

              // 4. 3 Colorful Stat Pills (Time, Level, Calories)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildThreeStatPills(totalCookTime),
              ),
              const SizedBox(height: 18),

              // 5. Choose Portion Row (1 Person / 2 People / 3 People)
              if (widget.bookable) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildChoosePortionRow(isDark),
                ),
                const SizedBox(height: 18),
              ],

              // 6. Macro Breakdown Row (CARBS / Protein / Fat)
              if (dish.nutrition != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildMacroBreakdownRow(isDark),
                ),
                const SizedBox(height: 18),
              ],

              // 7. Primary "+ Add Meals" Purple Pill CTA
              if (widget.bookable) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _handleAddMeals,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brandPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(
                        !SessionManager().isAuthenticated
                            ? 'Sign in to Add Meals'
                            : _servingsInCart > 0
                                ? 'Update Meals ($_servings)'
                                : '+ Add Meals',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // 8. Family Combos Card
              if (widget.bookable) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildFamilyCombosCard(isDark),
                ),
                const SizedBox(height: 14),
              ],

              // 9. Allergen Advisory (if any)
              if (dish.allergens.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildAllergenBanner(isDark),
                ),
                const SizedBox(height: 14),
              ],

              // 10. Ingredients Card
              if (dish.ingredients.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildIngredientsCard(isDark),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroShowcase(List<String> images, bool isDark) {
    final displayImages = images.isNotEmpty
        ? images
        : [if (widget.dish.imageUrl != null) widget.dish.imageUrl!];

    if (displayImages.length <= 1) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 196,
              width: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(
                child: EBICDishImage(
                  imageUrl: displayImages.isNotEmpty ? displayImages.first : null,
                  width: 240,
                  height: 196,
                  borderRadius: 999,
                  isVegetarian: widget.dish.isVegetarian,
                  showVegIndicator: true,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 196,
      child: PageView.builder(
        controller: _pageController,
        itemCount: displayImages.length,
        onPageChanged: (i) => setState(() => _currentImageIndex = i),
        itemBuilder: (context, idx) {
          final isCurrent = idx == _currentImageIndex;
          return AnimatedScale(
            scale: isCurrent ? 1.0 : 0.82,
            duration: const Duration(milliseconds: 220),
            child: Center(
              child: Container(
                width: 220,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: EBICDishImage(
                  imageUrl: displayImages[idx],
                  width: 220,
                  height: 180,
                  borderRadius: 24,
                  isVegetarian: widget.dish.isVegetarian,
                  showVegIndicator: idx == 0,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenteredStepper(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.bookable)
          _buildCircleStepButton(
            icon: Icons.remove_rounded,
            enabled: _servings > 1,
            isDark: isDark,
            onTap: () => _setServings(_servings - 1),
          ),
        const SizedBox(width: 18),
        Column(
          children: [
            const Icon(
              Icons.ramen_dining_rounded,
              size: 28,
              color: _brandPurple,
            ),
            if (!widget.bookable) ...[
              const SizedBox(height: 4),
              Text(
                '$_servings ${_servings == 1 ? 'Portion' : 'Portions'}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.slate800,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(width: 18),
        if (widget.bookable)
          _buildCircleStepButton(
            icon: Icons.add_rounded,
            enabled: _servings < 20,
            isDark: isDark,
            onTap: () => _setServings(_servings + 1),
          ),
      ],
    );
  }

  Widget _buildCircleStepButton({
    required IconData icon,
    required bool enabled,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 40,
          height: 36,
          decoration: BoxDecoration(
            color: isDark ? AppColors.slate900 : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.slate700 : AppColors.slate200,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? _brandPurple
                : (isDark ? AppColors.slate600 : AppColors.slate300),
          ),
        ),
      ),
    );
  }

  Widget _buildThreeStatPills(int totalCookTime) {
    final calories = widget.dish.nutrition != null
        ? (widget.dish.nutrition!.calories * _servings).toInt()
        : null;
    final levelText = widget.dish.isQuickPrep ? 'Easy Level' : 'Medium Level';

    return Row(
      children: [
        Expanded(
          child: _buildStatPill(
            color: _brandPurple,
            icon: Icons.schedule_rounded,
            label: '$totalCookTime Min',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatPill(
            color: _cyanAccent,
            icon: Icons.bar_chart_rounded,
            label: levelText,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatPill(
            color: _orangeAccent,
            icon: Icons.local_fire_department_rounded,
            label: calories != null ? '$calories Cal' : 'Fresh Prep',
          ),
        ),
      ],
    );
  }

  Widget _buildStatPill({
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoosePortionRow(bool isDark) {
    final options = [
      (1, '1 Person'),
      (2, '2 People'),
      (3, '3 People'),
    ];
    return Row(
      children: [
        Text(
          'Choose Portion',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : AppColors.slate900,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map((opt) {
                final selected = _servings == opt.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => _setServings(opt.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? _brandPurple
                            : (isDark ? AppColors.slate800 : AppColors.slate100),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        opt.$2,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : (isDark ? AppColors.slate300 : AppColors.slate700),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroBreakdownRow(bool isDark) {
    final n = widget.dish.nutrition!;
    final carbsG = (n.carbsG * _servings).round();
    final proteinG = (n.proteinG * _servings).round();
    final fatG = (n.fatG * _servings).round();
    final totalMacros = carbsG + proteinG + fatG;

    int pct(int g) => totalMacros > 0 ? ((g / totalMacros) * 100).round() : 0;

    return Row(
      children: [
        Expanded(
          child: _buildMacroBarItem(
            label: 'CARBS',
            percent: pct(carbsG),
            grams: carbsG,
            color: _cyanAccent,
            isDark: isDark,
          ),
        ),
        Container(
          width: 1,
          height: 30,
          color: isDark ? AppColors.slate800 : AppColors.slate200,
        ),
        Expanded(
          child: _buildMacroBarItem(
            label: 'Protein',
            percent: pct(proteinG),
            grams: proteinG,
            color: _orangeAccent,
            isDark: isDark,
          ),
        ),
        Container(
          width: 1,
          height: 30,
          color: isDark ? AppColors.slate800 : AppColors.slate200,
        ),
        Expanded(
          child: _buildMacroBarItem(
            label: 'Fat',
            percent: pct(fatG),
            grams: fatG,
            color: _brandPurple,
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroBarItem({
    required String label,
    required int percent,
    required int grams,
    required Color color,
    required bool isDark,
  }) {
    final fillRatio = (percent / 100).clamp(0.12, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 32,
            decoration: BoxDecoration(
              color: isDark ? AppColors.slate800 : AppColors.slate200,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: fillRatio,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.slate900,
                  ),
                ),
                Text(
                  '$percent% (${grams}g)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyCombosCard(bool isDark) {
    final combos = [
      (2, 'For 2 People', '2 Meals'),
      (3, 'For 3 People', '3 Meals'),
      (4, 'For 4 People', '4 Meals'),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.slate800 : AppColors.slate200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, size: 18, color: _brandPurple),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Family Combos',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.slate900,
                      ),
                    ),
                    Text(
                      'Perfectly balanced meals for your family',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.slate400 : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  foregroundColor: _brandPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View All →',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: combos.map((combo) {
              final selected = _servings == combo.$1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: combo.$1 == 4 ? 0 : 8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.slate800 : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? _brandPurple
                            : (isDark ? AppColors.slate700 : AppColors.slate200),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            combo.$1 > 3 ? 3 : combo.$1,
                            (_) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: Icon(
                                Icons.rice_bowl_rounded,
                                size: 16,
                                color: selected ? _brandPurple : _orangeAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          combo.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.slate900,
                          ),
                        ),
                        Text(
                          combo.$3,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? AppColors.slate400 : AppColors.slate500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _setServings(combo.$1),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: selected ? _brandPurple : null,
                              foregroundColor: selected ? Colors.white : _brandPurple,
                              side: BorderSide(
                                color: selected
                                    ? _brandPurple
                                    : (isDark
                                        ? AppColors.slate600
                                        : AppColors.slate300),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              selected ? 'Selected' : 'Select',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergenBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B1B1B) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFECACA),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFDC2626)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Allergens: ${widget.dish.allergens.join(', ')}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsCard(bool isDark) {
    final ingredients = widget.dish.ingredients;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.slate800 : const Color(0xFFFED7AA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _ingredientsExpanded = !_ingredientsExpanded),
            child: Row(
              children: [
                const Icon(
                  Icons.soup_kitchen_rounded,
                  size: 18,
                  color: _orangeAccent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ingredients (${ingredients.length})',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.slate900,
                    ),
                  ),
                ),
                Icon(
                  _ingredientsExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: isDark ? AppColors.slate400 : AppColors.slate600,
                ),
              ],
            ),
          ),
          if (_ingredientsExpanded) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ingredients.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final ing = ingredients[idx];
                  final scaledQty = ing.scalingType == 'FIXED'
                      ? ing.quantity
                      : ing.quantity * _servings;
                  final qtyText = scaledQty == scaledQty.roundToDouble()
                      ? '${scaledQty.toInt()}${ing.unit}'
                      : '${scaledQty.toStringAsFixed(1)}${ing.unit}';
                  final checked = _checkedIngredients.contains(ing.ingredientId);

                  return GestureDetector(
                    onTap: () => _toggleIngredientChecked(ing.ingredientId),
                    child: Container(
                      width: 84,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.slate800 : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: checked
                              ? _brandPurple
                              : (isDark ? AppColors.slate700 : AppColors.slate200),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (ing.imageUrl != null && ing.imageUrl!.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                ing.imageUrl!,
                                width: 38,
                                height: 38,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.eco_rounded,
                                  size: 28,
                                  color: Color(0xFF16A34A),
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.eco_rounded,
                              size: 28,
                              color: Color(0xFF16A34A),
                            ),
                          const SizedBox(height: 6),
                          Text(
                            ing.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.slate800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '($qtyText)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? AppColors.slate400 : AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: _brandPurple.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_rounded, size: 16, color: _brandPurple),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Fresh, wholesome ingredients for a healthy meal.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.slate300 : AppColors.slate700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
