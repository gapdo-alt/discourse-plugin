# frozen_string_literal: true

module ::Dating
  module Matcher
    module_function

    def matches_for(user)
      me = DatingProfile.find_by(user_id: user.id)
      return [] unless me && matchable?(me)

      candidates =
        DatingProfile
          .includes(:user)
          .where(active: true)
          .where.not(user_id: user.id)
          .to_a

      candidates
        .select { |candidate| matched_profiles?(me, candidate) }
        .sort_by { |candidate| [-candidate.updated_at.to_i, candidate.id] }
    end

    def matched?(user_a, user_b)
      return false if user_a.blank? || user_b.blank? || user_a.id == user_b.id

      profiles =
        DatingProfile
          .includes(:user)
          .where(user_id: [user_a.id, user_b.id])
          .index_by(&:user_id)
      a = profiles[user_a.id]
      b = profiles[user_b.id]
      return false unless a && b

      matched_profiles?(a, b)
    end

    def matched_profiles?(a, b)
      return false if a.user_id == b.user_id
      return false unless matchable?(a) && matchable?(b)
      return false if Dating::Blocks.blocked_between?(a.user_id, b.user_id)

      compatible?(a, b) && compatible?(b, a)
    end

    def matchable?(profile)
      return false unless profile.active?
      return true unless profile.company == "huawei"

      Dating::EmployeeVerification.active?(profile.user)
    end

    def compatible?(seeker, candidate)
      return false unless candidate.age

      gender_ok =
        seeker.target_gender == "any" || seeker.target_gender == candidate.gender
      age_ok =
        candidate.age.between?(seeker.target_age_min.to_i, seeker.target_age_max.to_i)
      height_ok = candidate.height_cm.to_i >= seeker.target_height_min.to_i
      income_ok =
        candidate.annual_income_wan.to_i >= seeker.target_income_min_wan.to_i

      gender_ok && age_ok && height_ok && income_ok
    end
  end
end
