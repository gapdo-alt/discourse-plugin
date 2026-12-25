# frozen_string_literal: true

class DatingRelayThread < ActiveRecord::Base
  self.table_name = "dating_relay_threads"

  belongs_to :user
  belongs_to :peer_user, class_name: "User"
  belongs_to :topic

  validates :user_id, :peer_user_id, :topic_id, presence: true
  validates :peer_user_id, uniqueness: { scope: :user_id }
  validates :topic_id, uniqueness: true
  validate :not_self

  private

  def not_self
    errors.add(:peer_user_id, "should not equal user_id") if user_id == peer_user_id
  end
end
