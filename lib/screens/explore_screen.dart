import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class ExploreScreen extends StatefulWidget {
  final VoidCallback onSelectBakery;

  const ExploreScreen({super.key, required this.onSelectBakery});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategory = 'All';
  String _selectedDistanceFilter =
      'All'; // 'All', '< 2 km', '< 5 km', '< 10 km'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Sourdough',
    'Pastries',
    'Donuts',
    'Cakes & Tarts',
  ];
  final List<String> _distanceFilters = ['All', '< 2 km', '< 5 km', '< 10 km'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showLocationPickerModal(BuildContext context) {
    final state = context.read<AppState>();
    final user = state.currentUser;
    final hasHomeAddress =
        user?.address != null && user!.address.trim().isNotEmpty;
    bool isDetecting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 16,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: BreadHubTheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Delivery Location',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: BreadHubTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Active Delivery Address: ${state.userAddress}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: BreadHubTheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Option 1: Current GPS Location
                  isDetecting
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BreadHubTheme.primaryColor,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Fetching live GPS coordinates...',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListTile(
                          tileColor: BreadHubTheme.surfaceContainerLow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: BreadHubTheme.outlineVariant,
                            ),
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: BreadHubTheme.primaryColor,
                            radius: 18,
                            child: Icon(
                              Icons.my_location,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          title: const Text(
                            'Current GPS Location',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: const Text(
                            'Use live device coordinates',
                            style: TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: BreadHubTheme.primaryColor,
                          ),
                          onTap: () async {
                            setModalState(() {
                              isDetecting = true;
                            });
                            final messenger = ScaffoldMessenger.of(context);
                            final nav = Navigator.of(context);
                            final success = await state.fetchUserLocation();
                            setModalState(() {
                              isDetecting = false;
                            });
                            if (nav.mounted) nav.pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Location set to Current GPS: ${state.userAddress}'
                                      : 'Location set to: ${state.userAddress}',
                                ),
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          },
                        ),
                  const SizedBox(height: 12),

                  // Option 2: Saved Home Address
                  ListTile(
                    tileColor: BreadHubTheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: hasHomeAddress
                            ? BreadHubTheme.secondaryColor
                            : BreadHubTheme.outlineVariant,
                      ),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: hasHomeAddress
                          ? BreadHubTheme.secondaryColor
                          : Colors.grey,
                      radius: 18,
                      child: const Icon(
                        Icons.home,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    title: const Text(
                      'Saved Home Address',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      hasHomeAddress
                          ? user.address
                          : 'No home address saved yet (Tap to set in Profile)',
                      style: TextStyle(
                        fontSize: 12,
                        color: hasHomeAddress
                            ? BreadHubTheme.onSurfaceVariant
                            : Colors.red.shade700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: BreadHubTheme.primaryColor,
                    ),
                    onTap: () {
                      if (hasHomeAddress) {
                        state.setUserAddress(
                          user.address,
                          lat: user.latitude,
                          lng: user.longitude,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Delivery location updated to Home: ${user.address}',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      } else {
                        Navigator.pop(context);
                        state.setCustomerTabIndex(3); // Switch to Profile tab
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final user = state.currentUser;
    final bakeries = state.bakeries;
    final allItems = state.allItems;

    // Filter bakeries by Search Query (bread/item name & bakery name), Category (menu items), and Distance Radius
    final filteredBakeries = bakeries.where((b) {
      final distance = state.getDistanceToBakery(b);
      final bakeryItems = allItems.where((i) => i.bakeryId == b.id).toList();

      // Category Filter (check if bakery has items matching the selected category)
      bool matchesCategory = true;
      if (_selectedCategory != 'All') {
        matchesCategory = bakeryItems.any(
          (i) => i.category.toLowerCase() == _selectedCategory.toLowerCase(),
        );
      }

      // Search Filter (Bakery name, description, OR any item name/description/category belonging to this bakery; excluding street address)
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final bakeryMatches =
            b.name.toLowerCase().contains(query) ||
            b.description.toLowerCase().contains(query);
        final itemMatches = bakeryItems.any(
          (i) =>
              i.name.toLowerCase().contains(query) ||
              i.description.toLowerCase().contains(query) ||
              i.category.toLowerCase().contains(query),
        );

        matchesSearch = bakeryMatches || itemMatches;
      }

      // Distance Filter
      bool matchesDistance = true;
      if (_selectedDistanceFilter == '< 2 km') {
        matchesDistance = distance < 2.0;
      } else if (_selectedDistanceFilter == '< 5 km') {
        matchesDistance = distance < 5.0;
      } else if (_selectedDistanceFilter == '< 10 km') {
        matchesDistance = distance < 10.0;
      }

      return matchesCategory && matchesSearch && matchesDistance;
    }).toList();

    final isHomeSelected =
        user != null &&
        user.address.isNotEmpty &&
        state.userAddress == user.address;
    final locationLabel = isHomeSelected
        ? 'Delivering to (Home)'
        : 'Delivering to (Current GPS)';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        automaticallyImplyLeading: false,
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showLocationPickerModal(context),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: Colors.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          locationLabel,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down,
                          size: 14,
                          color: Colors.white,
                        ),
                      ],
                    ),
                    Text(
                      state.userAddress,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Select Location',
            icon: const Icon(Icons.my_location, color: Colors.amber),
            onPressed: () => _showLocationPickerModal(context),
          ),
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 16.0, left: 4.0),
              child: GestureDetector(
                onTap: () => state.setCustomerTabIndex(3),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  child: Text(
                    user.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Header
            Text(
              'Bonjour, ${user?.name ?? "Bread Lover"}!',
              style: textTheme.headlineLarge?.copyWith(
                color: BreadHubTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Discover freshly-baked artisan bakeries near you.',
              style: textTheme.bodyMedium?.copyWith(
                color: BreadHubTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search bakery or bread item name...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: BreadHubTheme.primaryColor,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: BreadHubTheme.primaryColor,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : const Icon(Icons.tune, color: BreadHubTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 16),

            // Distance Radius Filter Chips
            Row(
              children: [
                const Icon(
                  Icons.near_me_outlined,
                  size: 18,
                  color: BreadHubTheme.secondaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'Max Distance:',
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 12,
                    color: BreadHubTheme.secondaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _distanceFilters.length,
                      itemBuilder: (context, index) {
                        final dist = _distanceFilters[index];
                        final isSelected = _selectedDistanceFilter == dist;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: FilterChip(
                            label: Text(
                              dist,
                              style: TextStyle(
                                fontSize: 11,
                                color: isSelected
                                    ? Colors.white
                                    : BreadHubTheme.onSurfaceVariant,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedDistanceFilter = dist;
                              });
                            },
                            selectedColor: BreadHubTheme.secondaryColor,
                            backgroundColor: BreadHubTheme.surfaceContainerLow,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 0,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category Chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : BreadHubTheme.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      },
                      selectedColor: BreadHubTheme.primaryColor,
                      backgroundColor: BreadHubTheme.surfaceContainer,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Section Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bakeries Near You (${filteredBakeries.length})',
                  style: textTheme.headlineMedium?.copyWith(
                    color: BreadHubTheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Text(
                  'Sorted by Nearest',
                  style: textTheme.bodySmall?.copyWith(
                    color: BreadHubTheme.secondaryColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Bakeries List
            if (filteredBakeries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/breadhub_icon.png',
                        width: 60,
                        height: 60,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No bakeries match your search query or radius filter.',
                        style: TextStyle(color: BreadHubTheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredBakeries.length,
                itemBuilder: (context, index) {
                  final bakery = filteredBakeries[index];
                  final distance = state.getDistanceToBakery(bakery);
                  final isFav = state.favoriteBakeryIds.contains(bakery.id);

                  // Calculate matching menu items for this bakery based on search & category
                  final matchingItems = allItems.where((i) {
                    if (i.bakeryId != bakery.id) return false;

                    bool matchesCategory = true;
                    if (_selectedCategory != 'All') {
                      matchesCategory =
                          i.category.toLowerCase() ==
                          _selectedCategory.toLowerCase();
                    }

                    bool matchesSearch = true;
                    if (_searchQuery.isNotEmpty) {
                      final q = _searchQuery.toLowerCase();
                      matchesSearch =
                          i.name.toLowerCase().contains(q) ||
                          i.description.toLowerCase().contains(q) ||
                          i.category.toLowerCase().contains(q);
                    }

                    return matchesCategory && matchesSearch;
                  }).toList();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 20.0),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        if (bakery.status.toLowerCase() != 'open') {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${bakery.name} is closed.'),
                              backgroundColor: BreadHubTheme.errorColor,
                            ),
                          );
                          return;
                        }
                        state.selectBakery(bakery);
                        widget.onSelectBakery();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Cover Image & Floating Badges
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                                child: Image.network(
                                  bakery.imageUrl,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        height: 180,
                                        color: BreadHubTheme.surfaceContainer,
                                        child: Center(
                                          child: Image.asset(
                                            'assets/breadhub_icon.png',
                                            width: 60,
                                            height: 60,
                                          ),
                                        ),
                                      ),
                                ),
                              ),

                              // Status Badge (OPEN/CLOSED)
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (bakery.status == 'open')
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    (bakery.status == 'open')
                                        ? 'OPEN NOW'
                                        : 'CLOSED',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                              // Distance Badge
                              Positioned(
                                top: 12,
                                right: 52,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.navigation,
                                        color: Colors.amber,
                                        size: 12,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        AppState.formatDistance(distance),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Favorite Heart Button
                              Positioned(
                                top: 8,
                                right: 8,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.9,
                                  ),
                                  radius: 18,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFav
                                          ? Colors.red
                                          : BreadHubTheme.primaryColor,
                                      size: 20,
                                    ),
                                    onPressed: () =>
                                        state.toggleFavoriteBakery(bakery.id!),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Bakery Details & Meta info
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        bakery.name,
                                        style: textTheme.headlineMedium
                                            ?.copyWith(
                                              color: BreadHubTheme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                            ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          bakery.rating.toString(),
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.place_outlined,
                                      size: 14,
                                      color: BreadHubTheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        bakery.address,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: BreadHubTheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  bakery.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.timer_outlined,
                                          size: 14,
                                          color: BreadHubTheme.secondaryColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          bakery.deliveryTimeMinutes,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: BreadHubTheme.secondaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      onPressed: () {
                                        if (bakery.status.toLowerCase() !=
                                            'open') {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).hideCurrentSnackBar();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${bakery.name} is closed.',
                                              ),
                                              backgroundColor:
                                                  BreadHubTheme.errorColor,
                                            ),
                                          );
                                          return;
                                        }
                                        state.selectBakery(bakery);
                                        widget.onSelectBakery();
                                      },
                                      icon: const Icon(
                                        Icons.menu_book,
                                        size: 16,
                                      ),
                                      label: const Text('View Full Menu'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Matched Menu Items Section below the bakery card (only shown when searching or filtering by category)
                          if ((_searchQuery.isNotEmpty ||
                                  _selectedCategory != 'All') &&
                              matchingItems.isNotEmpty)
                            Container(
                              decoration: BoxDecoration(
                                color: BreadHubTheme.surfaceContainerLow,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(16),
                                ),
                                border: Border(
                                  top: BorderSide(
                                    color: BreadHubTheme.outlineVariant
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.bakery_dining,
                                            size: 16,
                                            color: BreadHubTheme.primaryColor,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            (_searchQuery.isNotEmpty ||
                                                    _selectedCategory != 'All')
                                                ? 'Matching Menu (${matchingItems.length})'
                                                : 'Featured Menu (${matchingItems.length})',
                                            style: textTheme.labelLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: BreadHubTheme
                                                      .primaryColor,
                                                ),
                                          ),
                                        ],
                                      ),
                                      if (_selectedCategory != 'All')
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: BreadHubTheme.primaryColor
                                                .withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            _selectedCategory,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: BreadHubTheme.primaryColor,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ...matchingItems.map((item) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: BreadHubTheme.outlineVariant
                                              .withValues(alpha: 0.3),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.03,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.network(
                                              item.imageUrl,
                                              width: 48,
                                              height: 48,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Container(
                                                    width: 48,
                                                    height: 48,
                                                    color: BreadHubTheme
                                                        .surfaceContainer,
                                                    child: const Icon(
                                                      Icons.bakery_dining,
                                                      color: BreadHubTheme
                                                          .primaryColor,
                                                      size: 24,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        item.name,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 13,
                                                          color: BreadHubTheme
                                                              .onSurface,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    if (item.isVegan)
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 4,
                                                              vertical: 1,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: Colors
                                                              .green
                                                              .shade100,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                4,
                                                              ),
                                                        ),
                                                        child: const Text(
                                                          'VEGAN',
                                                          style: TextStyle(
                                                            fontSize: 8,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.green,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.description,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: BreadHubTheme
                                                        .onSurfaceVariant,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  AppState.formatIDR(
                                                    item.price,
                                                  ),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: BreadHubTheme
                                                        .primaryColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  BreadHubTheme.primaryColor,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            onPressed: () async {
                                              final success = await state
                                                  .handleAddToCartWithBakeryCheck(
                                                    context,
                                                    item,
                                                  );
                                              if (success && context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).hideCurrentSnackBar();
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Added ${item.name} to Cart!',
                                                    ),
                                                    duration: const Duration(
                                                      seconds: 2,
                                                    ),
                                                    action: SnackBarAction(
                                                      label: 'View Cart',
                                                      textColor: Colors.amber,
                                                      onPressed: () {
                                                        state
                                                            .setCustomerTabIndex(
                                                              2,
                                                            );
                                                      },
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: const Text(
                                              '+ Add',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
