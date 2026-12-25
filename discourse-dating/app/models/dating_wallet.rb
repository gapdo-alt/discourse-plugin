# frozen_string_literal: true

class DatingWallet < ActiveRecord::Base
  self.table_name = "dating_wallets"

  belongs_to :user

  validates :user_id, presence: true, uniqueness: true
  validates :balance, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
