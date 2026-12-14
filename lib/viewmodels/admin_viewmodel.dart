import '../data.dart';
import '../models.dart';

class AdminViewModel {
  Stream<List<UserProfile>> get usersStream => TulunginData.users();
  Stream<List<UserJob>> get jobsStream => TulunginData.jobs();
  Stream<List<Map<String, dynamic>>> get categoriesStream => TulunginData.categories();

  Future<void> setUserActive(UserProfile user, bool active) async {
    await TulunginData.setUserActive(user, active);
  }

  Future<void> deleteUserProfile(UserProfile user) async {
    await TulunginData.deleteUserProfile(user);
  }

  Future<void> deleteJob(String jobId) async {
    await TulunginData.deleteJob(jobId);
  }

  Future<void> saveCategory(String? id, String name) async {
    await TulunginData.saveCategory(id, name);
  }

  Future<void> deleteCategory(String id) async {
    await TulunginData.deleteCategory(id);
  }

  Future<void> ensureDefaultCategories() async {
    await TulunginData.ensureDefaultCategories();
  }

  void openAdminConversation(Map<String, dynamic> conversation) {
    TulunginData.openAdminConversation(conversation);
  }

  Future<void> sendAdminMessage(UserProfile sender, String text, {required bool admin}) async {
    await TulunginData.sendAdminMessage(sender, text, admin: admin);
  }
}
