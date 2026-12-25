# frozen_string_literal: true

require "set"

module ::Dating
  module State
    module_function

    def for(user)
      profile = DatingProfile.find_by(user_id: user.id)
      matches = Dating::Matcher.matches_for(user)
      unlocked_ids =
        DatingUnlock.where(viewer_id: user.id).pluck(:target_user_id).to_set

      {
        profile: profile ? own_profile_json(profile) : nil,
        photos: own_photos(user),
        matches: matches.map { |candidate| match_json(candidate, unlocked_ids) },
        wallet_balance: Dating::Points.balance(user),
        points_rules: points_rules,
        recent_point_entries: recent_point_entries(user),
        blocked: blocked_profiles(user),
        huawei_eligible: Dating::EmployeeVerification.active?(user),
        max_photos: SiteSetting.dating_max_photos.to_i,
        relay_bot_name: SiteSetting.dating_relay_bot_name.presence || "红线小邮差",
      }
    end

    def points_rules
      {
        signup_bonus: SiteSetting.dating_points_signup_bonus.to_i,
        unlock_cost: SiteSetting.dating_points_unlock_cost.to_i,
        per_topic: SiteSetting.dating_points_per_topic.to_i,
        per_reply: SiteSetting.dating_points_per_reply.to_i,
        per_like_given: SiteSetting.dating_points_per_like_given.to_i,
        per_like_received: SiteSetting.dating_points_per_like_received.to_i,
        daily_earn_cap: SiteSetting.dating_points_daily_earn_cap.to_i,
      }
    end

    def own_profile_json(profile)
      {
        public_id: profile.public_id,
        alias: profile.alias_name,
        gender: profile.gender,
        age: profile.age,
        birth_year: profile.birth_year,
        birth_month: profile.birth_month,
        birth_private: profile.birth_private,
        height_cm: profile.height_cm,
        weight_kg: profile.weight_kg,
        annual_income_wan: profile.annual_income_wan,
        company: profile.company,
        company_name: profile.company_name,
        bio: profile.bio,
        mbti: profile.mbti,
        mbti_answers: profile.mbti_answers,
        target_gender: profile.target_gender,
        target_age_min: profile.target_age_min,
        target_age_max: profile.target_age_max,
        target_height_min: profile.target_height_min,
        target_income_min_wan: profile.target_income_min_wan,
        active: profile.active,
      }
    end

    def own_photos(user)
      DatingPhoto
        .where(user_id: user.id)
        .order(:position, :id)
        .map { |photo| { id: photo.id, url: "/dating/photos/#{photo.id}" } }
    end

    def match_json(profile, unlocked_ids)
      unlocked = unlocked_ids.include?(profile.user_id)
      {
        public_id: profile.public_id,
        alias: profile.alias_name,
        basic: {
          gender: profile.gender,
          age: profile.age,
          mbti: profile.mbti,
          huawei_verified: profile.huawei_verified?,
        },
        unlocked: unlocked,
        details: unlocked ? details_json(profile) : nil,
      }
    end

    def details_json(profile)
      {
        birth_year: profile.birth_private ? nil : profile.birth_year,
        birth_month: profile.birth_private ? nil : profile.birth_month,
        birth_private: profile.birth_private,
        height_cm: profile.height_cm,
        weight_kg: profile.weight_kg,
        annual_income_wan: profile.annual_income_wan,
        company: profile.company,
        company_name: profile.company_name,
        bio: profile.bio,
        photos:
          DatingPhoto
            .where(user_id: profile.user_id)
            .order(:position, :id)
            .map { |photo| { id: photo.id, url: "/dating/photos/#{photo.id}" } },
      }
    end

    def blocked_profiles(user)
      blocked_ids = DatingBlock.where(blocker_id: user.id).pluck(:blocked_id)
      DatingProfile
        .where(user_id: blocked_ids)
        .order(:alias_name)
        .map { |profile| { public_id: profile.public_id, alias: profile.alias_name } }
    end

    def recent_point_entries(user)
      DatingPointEntry
        .where(user_id: user.id)
        .order(created_at: :desc, id: :desc)
        .limit(8)
        .map do |entry|
          {
            id: entry.id,
            amount: entry.amount,
            reason: entry.reason,
            note: entry.note,
            created_at: entry.created_at.iso8601,
          }
        end
    end
  end
end
