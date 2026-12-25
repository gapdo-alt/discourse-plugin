# frozen_string_literal: true

module ::Dating
  module Unlocks
    module_function

    def unlock!(viewer:, profile:)
      cost = SiteSetting.dating_points_unlock_cost.to_i
      result = nil
      wallet = Dating::Points.wallet_for(viewer)

      wallet.with_lock do
        if DatingUnlock.exists?(viewer_id: viewer.id, target_user_id: profile.user_id)
          result = { status: :already, balance: wallet.balance, cost: cost }
          next
        end

        if cost.positive? && wallet.balance < cost
          result = {
            status: :insufficient,
            balance: wallet.balance,
            cost: cost,
          }
          next
        end

        if cost.positive?
          spent =
            Dating::Points.spend!(
              viewer,
              cost,
              reason: "unlock_details",
              reference: "unlock:#{viewer.id}:#{profile.user_id}",
              note: profile.alias_name,
            )
          unless spent
            result = {
              status: :insufficient,
              balance: Dating::Points.balance(viewer),
              cost: cost,
            }
            next
          end
        end

        DatingUnlock.create!(
          viewer_id: viewer.id,
          target_user_id: profile.user_id,
          points_spent: cost,
        )
        result = { status: :unlocked, balance: Dating::Points.balance(viewer), cost: cost }
      end

      result
    end
  end
end
