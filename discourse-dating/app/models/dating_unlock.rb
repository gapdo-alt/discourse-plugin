# frozen_string_literal: true

class DatingUnlock < ActiveRecord::Base
  self.table_name = "dating_unlocks"

  belongs_to :viewer, class_name: "User"
  belongs_to :target_user, class_name: "User"

  validates :viewer_id, :target_user_id, presence: true
  validates :target_user_id, uniqueness: { scope: :viewer_id }
  validates :points_spent, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
