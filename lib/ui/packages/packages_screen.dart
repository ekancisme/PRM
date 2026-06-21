import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/package_provider.dart';
import '../shared/custom_button.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({Key? key}) : super(key: key);

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PackageProvider>(context, listen: false).fetchPackages();
    });
  }

  void _showPackageDetailModal(dynamic package) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.base)),
      ),
      builder: (context) {
        return _PackageDetailContent(package: package);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final packageProvider = context.watch<PackageProvider>();
    final selectedInterval = packageProvider.selectedInterval;
    final list = packageProvider.packagesForSelectedInterval;

    final intervals = ["Monthly", "Quarterly", "Yearly"];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Membership Packages",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Interval Toggles
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outlineVariant.withOpacity(0.5)),
                ),
                child: Row(
                  children: intervals.map((interval) {
                    final isSelected = selectedInterval == interval;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          packageProvider.selectInterval(interval);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              interval,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Packages list view
            Expanded(
              child: packageProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final pkg = list[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: AppRadius.baseBorder,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              )
                            ],
                            border: Border.all(
                              color: pkg.isPopular 
                                  ? AppColors.primary 
                                  : AppColors.outlineVariant.withOpacity(0.5),
                              width: pkg.isPopular ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (pkg.isPopular)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(AppRadius.base - 2),
                                    ),
                                  ),
                                  child: const Text(
                                    "MOST POPULAR CHOICE",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          pkg.title,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          "\$${pkg.price.toStringAsFixed(2)}",
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          "per ${selectedInterval.toLowerCase().replaceAll('ly', '')}",
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.outline,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      pkg.description,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const Divider(height: 32),
                                    // Features mini-list
                                    ...pkg.features.map((feat) => Padding(
                                          padding: const EdgeInsets.only(bottom: 8.0),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.check_circle, color: AppColors.secondary, size: 18),
                                              const SizedBox(width: 8),
                                              Text(
                                                feat,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: AppColors.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )),
                                    const SizedBox(height: 20),
                                    CustomButton(
                                      text: "Select Plan",
                                      backgroundColor: pkg.isPopular ? AppColors.primary : Colors.white,
                                      foregroundColor: pkg.isPopular ? Colors.white : AppColors.primary,
                                      onPressed: () => _showPackageDetailModal(pkg),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageDetailContent extends StatefulWidget {
  final dynamic package;
  const _PackageDetailContent({Key? key, required this.package}) : super(key: key);

  @override
  State<_PackageDetailContent> createState() => _PackageDetailContentState();
}

class _PackageDetailContentState extends State<_PackageDetailContent> {
  bool _isPurchasing = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final packageProvider = Provider.of<PackageProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Confirm Subscription",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "You are subscribing to: ${widget.package.title} (${widget.package.interval})",
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            "This university project simulates credit card processing. No real charges are made.",
            style: TextStyle(fontSize: 13, color: AppColors.outline),
          ),
          const SizedBox(height: 24),
          
          // Cost Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.outlineVariant.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Amount Due", style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  "\$${widget.package.price.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          CustomButton(
            text: "Complete Purchase",
            isLoading: _isPurchasing,
            onPressed: () async {
              setState(() {
                _isPurchasing = true;
              });

              // Simulate payment api gateway
              final success = await packageProvider.simulatePurchase(widget.package.title);

              if (success && authProvider.userModel != null) {
                // Map interval to subscription days
                int days = 30;
                if (widget.package.interval == "Quarterly") {
                  days = 90;
                } else if (widget.package.interval == "Yearly") {
                  days = 365;
                }

                // Renew user membership details
                await authProvider.renewSubscription(
                  "${widget.package.title} Member",
                  days,
                );
              }

              setState(() {
                _isPurchasing = false;
              });

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Successfully subscribed to ${widget.package.title}!"),
                    backgroundColor: AppColors.secondary,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
