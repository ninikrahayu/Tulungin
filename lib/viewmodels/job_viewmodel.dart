import 'dart:typed_data';
import '../data.dart';
import '../models.dart';

class JobViewModel {
  Stream<List<UserJob>> get jobsStream => TulunginData.jobs();
  Stream<List<JobApplication>> get applicationsStream => TulunginData.applications();
  Stream<List<Map<String, dynamic>>> get categoriesStream => TulunginData.categories();

  Future<String> createJob({
    required UserProfile requester,
    required String title,
    required String category,
    required String description,
    required String location,
    required String scheduledAt,
    required int fee,
    double? latitude,
    double? longitude,
  }) async {
    return await TulunginData.createJob(
      requester: requester,
      title: title,
      category: category,
      description: description,
      location: location,
      scheduledAt: scheduledAt,
      fee: fee,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> applyForJob(UserJob job, UserProfile applicant) async {
    await TulunginData.applyForJob(job, applicant);
  }

  Future<void> selectApplicant(
    UserJob job,
    JobApplication application,
    UserProfile requester,
  ) async {
    await TulunginData.selectApplicant(job, application, requester);
  }

  Future<void> startJob(UserJob job, UserProfile helper) async {
    await TulunginData.startJob(job, helper);
  }

  Future<void> submitProof(
    UserJob job,
    UserProfile profile,
    String url,
    String name, {
    required bool payment,
  }) async {
    await TulunginData.submitProof(job, profile, url, name, payment: payment);
  }

  Future<void> confirmCompletion(UserJob job, UserProfile profile) async {
    await TulunginData.confirmCompletion(job, profile);
  }

  Future<void> submitReview(
    UserJob job,
    UserProfile requester,
    int rating,
    String text,
  ) async {
    await TulunginData.submitReview(job, requester, rating, text);
  }

  Future<void> pay(UserJob job, UserProfile requester, String method) async {
    await TulunginData.pay(job, requester, method);
  }

  Future<String> uploadImage(Uint8List bytes, String filename) async {
    return await TulunginData.uploadImage(bytes, filename);
  }

  Stream<List<ChatMessage>> getJobMessages(UserJob job) {
    return TulunginData.messages('jobs', job.id);
  }

  Future<void> sendJobMessage(UserJob job, UserProfile sender, String text) async {
    await TulunginData.sendJobMessage(job, sender, text);
  }

  Future<String> sendSupportTicket(String uid, String message) async {
    return await TulunginData.sendSupport(uid, message);
  }
}
