class GamificationProfileModel {
  final int xp;
  final int level;
  final int xpToNextLevel;
  final int currentStreakDays;
  final String rankTitle;

  GamificationProfileModel({
    required this.xp,
    required this.level,
    required this.xpToNextLevel,
    required this.currentStreakDays,
    required this.rankTitle,
  });

  factory GamificationProfileModel.fromJson(Map<String, dynamic> json) {
    return GamificationProfileModel(
      xp: json['xp'],
      level: json['level'],
      xpToNextLevel: json['xp_to_next_level'],
      currentStreakDays: json['current_streak_days'],
      rankTitle: json['rank_title'],
    );
  }
}

class ActiveQuestModel {
  final int id;
  final String title;
  final String description;
  final int xpReward;
  final String? badgeReward;

  ActiveQuestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    this.badgeReward,
  });

  factory ActiveQuestModel.fromJson(Map<String, dynamic> json) {
    final quest = json['quest'];
    return ActiveQuestModel(
      id: json['id'],
      title: quest['title'],
      description: quest['description'],
      xpReward: quest['xp_reward'],
      badgeReward: quest['badge_reward'],
    );
  }
}

class DashboardModel {
  final GamificationProfileModel profile;
  final ActiveQuestModel? activeQuest;

  DashboardModel({required this.profile, this.activeQuest});

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      profile: GamificationProfileModel.fromJson(json['profile']),
      activeQuest: json['active_quest'] != null
          ? ActiveQuestModel.fromJson(json['active_quest'])
          : null,
    );
  }
}
