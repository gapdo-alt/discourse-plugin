# frozen_string_literal: true

class DatingPointEntry < ActiveRecord::Base
  self.table_name = "dating_point_entries"

  belongs_to :user

  validates :user_id, :reason, :reference, presence: true
  validates :amount, numericality: { only_integer: true, other_than: 0 }
  validates :reference, uniqueness: { scope: :user_id }
end
