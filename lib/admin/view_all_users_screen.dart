import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swappin_numbers/auth/model/User_model.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart';

class ViewAllUsersScreen extends StatefulWidget {
  const ViewAllUsersScreen({super.key});

  @override
  State<ViewAllUsersScreen> createState() => _ViewAllUsersScreenState();
}

class _ViewAllUsersScreenState extends State<ViewAllUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';
  String _selectedSort = 'Name';

  final List<String> _filterOptions = [
    'All',
    'Subscribed',
    'Not Subscribed',
    'Monthly Subscription',
    'Annual Subscription',
  ];

  final List<String> _sortOptions = [
    'Name',
    'Email',
    'Recent Activity',
    'Subscription Status'
  ];

  @override
  void initState() {
    super.initState();
    _fetchAllUsers();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllUsers() async {
    try {
      setState(() => _isLoading = true);

      final querySnapshot =
          await FirebaseFirestore.instance.collection('users').get();

      final users = querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();

      setState(() {
        _allUsers = users;
        _filteredUsers = users;
        _isLoading = false;
      });

      _applyFiltersAndSort();
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar(
        'Error',
        'Failed to load users: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  void _onSearchChanged() {
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    List<UserModel> filtered = List.from(_allUsers);

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      String searchTerm = _searchController.text.toLowerCase();
      filtered = filtered
          .where((user) =>
              user.name.toLowerCase().contains(searchTerm) ||
              user.email.toLowerCase().contains(searchTerm) ||
              user.phoneNumber.contains(searchTerm))
          .toList();
    }

    // Apply category filter
    switch (_selectedFilter) {
      case 'Subscribed':
        filtered = filtered
            .where((user) =>
                user.subscriptionType.isNotEmpty && user.subscriptionType != '')
            .toList();
        break;
      case 'Not Subscribed':
        filtered = filtered
            .where((user) =>
                user.subscriptionType.isEmpty || user.subscriptionType == '')
            .toList();
        break;
      case 'Monthly Subscription':
        filtered = filtered
            .where((user) => user.subscriptionType == 'months')
            .toList();
        break;
      case 'Annual Subscription':
        filtered =
            filtered.where((user) => user.subscriptionType == 'years').toList();
        break;
      case 'Active Users':
        filtered = filtered.where((user) => user.isActive).toList();
        break;
      case 'Inactive Users':
        filtered = filtered.where((user) => !user.isActive).toList();
        break;
    }

    // Apply sorting
    switch (_selectedSort) {
      case 'Name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Email':
        filtered.sort((a, b) => a.email.compareTo(b.email));
        break;
      case 'Recent Activity':
        filtered.sort((a, b) {
          if (a.lastActiveAt == null && b.lastActiveAt == null) return 0;
          if (a.lastActiveAt == null) return 1;
          if (b.lastActiveAt == null) return -1;
          return b.lastActiveAt!.compareTo(a.lastActiveAt!);
        });
        break;
      case 'Subscription Status':
        filtered.sort((a, b) {
          // Priority: years > months > not subscribed
          int getPriority(String type) {
            switch (type) {
              case 'years':
                return 3;
              case 'months':
                return 2;
              default:
                return 1;
            }
          }

          return getPriority(b.subscriptionType)
              .compareTo(getPriority(a.subscriptionType));
        });
        break;
    }

    setState(() {
      _filteredUsers = filtered;
    });
  }

  String _getSubscriptionStatus(UserModel user) {
    switch (user.subscriptionType) {
      case 'years':
        return 'Annual';
      case 'months':
        return 'Monthly';
      default:
        return 'Not Subscribed';
    }
  }

  String _getActivityStatus(UserModel user) {
    if (!user.isActive) return 'Inactive';
    if (user.lastActiveAt == null) return 'Unknown';

    final now = DateTime.now();
    final difference = now.difference(user.lastActiveAt!);

    if (difference.inMinutes < 15) return 'Online';
    if (difference.inHours < 24) return 'Today';
    if (difference.inDays < 7) return 'This week';
    return 'Inactive';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Annual':
        return Colors.purple;
      case 'Monthly':
        return Colors.blue;
      case 'Online':
        return Colors.green;
      case 'Today':
        return Colors.orange;
      case 'This week':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  void _showUserActions(UserModel user) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User Actions',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20.h),
            _buildActionTile(
              icon: Icons.person,
              title: 'View Profile',
              onTap: () {
                Navigator.pop(context);
                _showUserDetails(user);
              },
            ),
            _buildActionTile(
              icon: Icons.block,
              title: 'Suspend User',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                _confirmSuspendUser(user);
              },
            ),
            _buildActionTile(
              icon: Icons.delete,
              title: 'Delete User',
              color: Colors.red,
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteUser(user);
              },
            ),
            _buildActionTile(
              icon: Icons.message,
              title: 'Send Message',
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement send message functionality
                Get.snackbar('Info', 'Message feature coming soon');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primaryButtonColor),
      title: Text(
        title,
        style: TextStyle(color: color),
      ),
      onTap: onTap,
    );
  }

  void _showUserDetails(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        child: Container(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30.r,
                    backgroundImage:
                        CachedNetworkImageProvider(user.userAvatar),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user.email,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _buildDetailRow(
                  'Phone',
                  user.phoneNumber.isNotEmpty
                      ? user.phoneNumber
                      : 'Not provided'),
              _buildDetailRow('Address',
                  user.address.isNotEmpty ? user.address : 'Not provided'),
              _buildDetailRow('Gender',
                  user.gender.isNotEmpty ? user.gender : 'Not specified'),
              _buildDetailRow(
                  'Date of Birth',
                  user.dateOfBirth.isNotEmpty
                      ? user.dateOfBirth
                      : 'Not provided'),
              _buildDetailRow(
                  'Subscription Type',
                  user.subscriptionType.isNotEmpty
                      ? user.subscriptionType.capitalizeFirst!
                      : 'Not subscribed'),
              _buildDetailRow(
                  'Subscription ID',
                  user.subscriptionId.isNotEmpty
                      ? user.subscriptionId
                      : 'None'),
              _buildDetailRow(
                  'Books Purchased', '${user.booksPurchased.length}'),
              _buildDetailRow('Following', '${user.following.length}'),
              _buildDetailRow('Followers', '${user.followers.length}'),
              _buildDetailRow(
                  'Last Active',
                  user.lastActiveAt != null
                      ? DateFormat('MMM dd, yyyy at hh:mm a')
                          .format(user.lastActiveAt!)
                      : 'Never'),
              SizedBox(height: 20.h),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
                ),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14.sp,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSuspendUser(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suspend User'),
        content: Text('Are you sure you want to suspend ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement suspend user functionality
              Get.snackbar('Info', 'Suspend feature coming soon');
            },
            child:
                const Text('Suspend', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text(
            'Are you sure you want to permanently delete ${user.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteUser(user);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUser(UserModel user) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.id)
          .delete();
      Get.snackbar(
        'Success',
        'User ${user.name} has been deleted',
        snackPosition: SnackPosition.TOP,
      );
      _fetchAllUsers(); // Refresh the list
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete user: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'All Users (${_filteredUsers.length})',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAllUsers,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CustomLoadingIndicator(size: 25.w))
          : Column(
              children: [
                // Search and Filter Section
                Container(
                  padding: EdgeInsets.all(16.w),
                  color: Colors.grey[50],
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search by name, email, or phone...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      // Filter and Sort Row
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedFilter,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Filter',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                              ),
                              items: _filterOptions.map((filter) {
                                return DropdownMenuItem(
                                  value: filter,
                                  child: Text(
                                    filter,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedFilter = value!;
                                });
                                _applyFiltersAndSort();
                              },
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedSort,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Sort by',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                              ),
                              items: _sortOptions.map((sort) {
                                return DropdownMenuItem(
                                  value: sort,
                                  child: Text(
                                    sort,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedSort = value!;
                                });
                                _applyFiltersAndSort();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Users List
                Expanded(
                  child: _filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 80.w,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No users found',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Try adjusting your search or filter criteria',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: _filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            final subscriptionStatus =
                                _getSubscriptionStatus(user);
                            final activityStatus = _getActivityStatus(user);

                            return Card(
                              margin: EdgeInsets.symmetric(vertical: 4.h),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.all(12.w),
                                leading: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 25.r,
                                      backgroundImage:
                                          CachedNetworkImageProvider(
                                              user.userAvatar),
                                    ),
                                    if (user.isActive)
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          width: 12.w,
                                          height: 12.h,
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white, width: 2),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        user.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            _getStatusColor(subscriptionStatus)
                                                .withOpacity(0.1),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        border: Border.all(
                                          color: _getStatusColor(
                                              subscriptionStatus),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        subscriptionStatus,
                                        style: TextStyle(
                                          color: _getStatusColor(
                                              subscriptionStatus),
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 4.h),
                                    Text(
                                      user.email,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.phone,
                                          size: 14.sp,
                                          color: Colors.grey[500],
                                        ),
                                        SizedBox(width: 4.w),
                                        Expanded(
                                          child: Text(
                                            user.phoneNumber.isNotEmpty
                                                ? user.phoneNumber
                                                : 'No phone',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 6.w,
                                            vertical: 2.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                _getStatusColor(activityStatus)
                                                    .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8.r),
                                          ),
                                          child: Text(
                                            activityStatus,
                                            style: TextStyle(
                                              color: _getStatusColor(
                                                  activityStatus),
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.more_vert),
                                  onPressed: () => _showUserActions(user),
                                ),
                                onTap: () => _showUserDetails(user),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
