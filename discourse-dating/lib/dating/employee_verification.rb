# frozen_string_literal: true

module ::Dating
  # Reuse Snowball's active employee-verification state.  A Huawei profile is
  # only eligible while the verification is current and the user is still in
  # the verified group.
  module EmployeeVerification
    module_function

    def active?(user)
      return false if user.blank?
      return false unless defined?(::SnowballPromoter)
      return false if user.custom_fields["snowball_verified_at"].blank?
      return false if ::SnowballPromoter.expired?(user)

      group_name = SiteSetting.snowball_verified_group.to_s.strip
      if group_name.present?
        group = Group.find_by(name: group_name)
        return false unless group && group.users.where(id: user.id).exists?
      end

      true
    rescue StandardError => e
      Rails.logger.warn("[discourse-dating] employee verification check failed: #{e.message}")
      false
    end
  end
end
