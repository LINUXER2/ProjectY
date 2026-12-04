import 'package:flutter/services.dart';

const MethodChannel _profileChannel = MethodChannel('com.jinn.projecty/profile');

class ProfileSummary {
  const ProfileSummary({
    required this.nickname,
    required this.uid,
    required this.bio,
    required this.avatarUrl,
    required this.following,
    required this.followers,
    required this.likes,
  });

  factory ProfileSummary.fromMap(Map<Object?, Object?> map) {
    return ProfileSummary(
      nickname: (map['nickname'] as String?) ?? '',
      uid: (map['uid'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
      avatarUrl: (map['avatarUrl'] as String?) ?? '',
      following: (map['following'] as int?) ?? 0,
      followers: (map['followers'] as int?) ?? 0,
      likes: (map['likes'] as int?) ?? 0,
    );
  }

  final String nickname;
  final String uid;
  final String bio;
  final String avatarUrl;
  final int following;
  final int followers;
  final int likes;
}

class ProfileContent {
  const ProfileContent({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.readCount,
  });

  factory ProfileContent.fromMap(Map<Object?, Object?> map) {
    return ProfileContent(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      coverUrl: (map['coverUrl'] as String?) ?? '',
      readCount: (map['readCount'] as int?) ?? 0,
    );
  }

  final String id;
  final String title;
  final String coverUrl;
  final int readCount;
}

/// 原生数据桥的 Dart 侧封装，方法名与 [ProfileBridge] 保持一致。
class ProfileApi {
  const ProfileApi();

  Future<ProfileSummary> fetchProfile() async {
    final Map<Object?, Object?> map =
        await _profileChannel.invokeMethod<Map<Object?, Object?>>('getProfile') ??
            <Object?, Object?>{};
    return ProfileSummary.fromMap(map);
  }

  Future<List<ProfileContent>> fetchContents(String tab, int page) async {
    final List<Object?> list = await _profileChannel.invokeMethod<List<Object?>>(
          'getContents',
          <String, Object?>{'tab': tab, 'page': page},
        ) ??
        <Object?>[];
    return list
        .cast<Map<Object?, Object?>>()
        .map(ProfileContent.fromMap)
        .toList(growable: false);
  }
}
