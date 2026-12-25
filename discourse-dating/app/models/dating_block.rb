# frozen_string_literal: true

class DatingBlock < ActiveRecord::Base
  self.table_name = "dating_blocks"

  belongs_to :blocker, class_name: "User"
  belongs_to :blocked, class_name: "User"

  validates :blocker_id, :blocked_id, presence: true
  validates :blocked_id, uniqueness: { scope: :blocker_id }
  validate :not_self

  private

  def not_self
    errors.add(:blocked_id, I18n.t("dating.errors.cannot_block_self")) if blocker_id == blocked_id
  end
end
