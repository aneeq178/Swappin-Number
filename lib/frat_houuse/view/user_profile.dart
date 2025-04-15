import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/model/User_model.dart';
import '../controller/frat_house_controller.dart';
import '../controller/moderation_controller.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;

  const UserProfileScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final PostsContoller _postsController = Get.find<PostsContoller>();
  final ModerationController _moderationController = Get.find<ModerationController>();
  UserModel? user;
  bool isLoading = true;
  bool isFollowing = false;
  bool isBlocked = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Load user data
      user = (await _postsController.getUserById(widget.userId)) as UserModel?;
      
      // Check if following
      if (_postsController.currentUser.value != null && user != null) {
        isFollowing = _postsController.currentUser.value!.following.contains(widget.userId);
        isBlocked = _moderationController.isUserBlocked(widget.userId);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load user profile.');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _toggleFollowUser() async {
    if (user == null) return;
    
    await _postsController.toggleFollowUser(widget.userId, isFollowing);
    
    setState(() {
      isFollowing = !isFollowing;
    });
  }
  
  Future<void> _toggleBlockUser() async {
    if (user == null) return;
    
    if (isBlocked) {
      await _moderationController.unblockUser(widget.userId);
    } else {
      // Show confirmation dialog
      final reason = await _showBlockConfirmationDialog();
      if (reason != null) {
        await _moderationController.blockUser(widget.userId, reason: reason);
      }
    }
    
    setState(() {
      isBlocked = !isBlocked;
    });
  }
  
  Future<String?> _showBlockConfirmationDialog() async {
    final TextEditingController reasonController = TextEditingController();
    
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Block ${user?.name}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('You will no longer see posts or comments from this user.'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: InputDecoration(
                  hintText: 'Reason for blocking (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(reasonController.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Block'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? const Center(child: Text('User not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // User Avatar
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(user!.userAvatar),
                      ),
                      const SizedBox(height: 16),
                      
                      // User Name
                      Text(
                        user!.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Follow Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _toggleFollowUser,
                            icon: Icon(isFollowing ? Icons.person_remove : Icons.person_add),
                            label: Text(isFollowing ? 'Unfollow' : 'Follow'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFollowing ? Colors.grey : Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          
                          // Block Button
                          ElevatedButton.icon(
                            onPressed: _toggleBlockUser,
                            icon: Icon(isBlocked ? Icons.person_add : Icons.block),
                            label: Text(isBlocked ? 'Unblock' : 'Block'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isBlocked ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatColumn('Posts', '0'), // You would need to fetch this from your database
                          _buildStatColumn('Followers', user!.followers.length.toString()),
                          _buildStatColumn('Following', user!.following.length.toString()),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Additional user details could go here
                      // For example, a list of their recent posts
                    ],
                  ),
                ),
    );
  }
  
  Widget _buildStatColumn(String title, String count) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
} 