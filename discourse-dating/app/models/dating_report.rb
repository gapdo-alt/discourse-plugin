# frozen_string_literal: true

class DatingReport < ActiveRecord::Base
  self.table_name = "dating_reports"

  REASONS = %w[harassment fake_profile inappropriate spam other].freeze
  STATUSES = %w[open resolved].freeze

  belongs_to :reporter, class_name: "User"
  belongs_to :reported, class_name: "User"
  belongs_to :handled_by, class_name: "User", optional: true

  validates :reporter_id, :reported_id, :reason, presence: true
  validates :reason, inclusion: { in: REASONS }
  validates :status, inclusion: { in: STATUSES }
  validates :details, length: { maximum: 1000 }
  validate :not_self
  validate :other_needs_details

  private

  def not_self
    errors.add(:reported_id, I18n.t("dating.errors.cannot_report_self")) if reporter_id == reported_id
  end

  def other_needs_details
    if reason == "other" && details.to_s.strip.blank?
      errors.add(:details, I18n.t("dating.errors.report_details_required"))
    end
  end
end
