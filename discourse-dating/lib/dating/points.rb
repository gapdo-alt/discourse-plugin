# frozen_string_literal: true

module ::Dating
  module Points
    module_function

    def wallet_for(user)
      user_id = user.respond_to?(:id) ? user.id : user.to_i
      DatingWallet.find_or_create_by!(user_id: user_id)
    rescue ActiveRecord::RecordNotUnique
      DatingWallet.find_by!(user_id: user_id)
    end

    def balance(user)
      user_id = user.respond_to?(:id) ? user.id : user.to_i
      DatingWallet.find_by(user_id: user_id)&.balance.to_i
    end

    # Adds points to a wallet.  Returns the number of points actually credited
    # (0 for duplicates, exhausted daily caps, or non-positive amounts).
    def add!(user, amount, reason:, reference:, note: nil)
      amount = amount.to_i
      return 0 if amount <= 0

      user_id = user.respond_to?(:id) ? user.id : user.to_i
      wallet = wallet_for(user_id)
      credited = 0

      wallet.with_lock do
        next if DatingPointEntry.exists?(user_id: user_id, reference: reference)

        credit = amount
        unless reason == "signup_bonus"
          cap = SiteSetting.dating_points_daily_earn_cap.to_i
          earned_today =
            DatingPointEntry
              .where(user_id: user_id)
              .where("created_at >= ?", Time.zone.now.beginning_of_day)
              .where("amount > 0")
              .where.not(reason: "signup_bonus")
              .sum(:amount)
          allowance = [cap - earned_today.to_i, 0].max
          credit = [credit, allowance].min
        end
        next if credit <= 0

        DatingPointEntry.create!(
          user_id: user_id,
          amount: credit,
          reason: reason.to_s,
          reference: reference.to_s,
          note: note.to_s[0, 255].presence,
        )
        wallet.update!(balance: wallet.balance + credit)
        credited = credit
      end

      credited
    end

    # Spends points idempotently.  A false result means the balance was
    # insufficient; an already-recorded reference is treated as success.
    def spend!(user, amount, reason:, reference:, note: nil)
      amount = amount.to_i
      return false if amount.negative?

      user_id = user.respond_to?(:id) ? user.id : user.to_i
      wallet = wallet_for(user_id)
      success = false

      wallet.with_lock do
        if DatingPointEntry.exists?(user_id: user_id, reference: reference)
          success = true
          next
        end
        if wallet.balance < amount
          success = false
          next
        end

        DatingPointEntry.create!(
          user_id: user_id,
          amount: -amount,
          reason: reason.to_s,
          reference: reference.to_s,
          note: note.to_s[0, 255].presence,
        )
        wallet.update!(balance: wallet.balance - amount) if amount.positive?
        success = true
      end

      success
    end

    def grant_signup_bonus!(user)
      bonus = SiteSetting.dating_points_signup_bonus.to_i
      return 0 unless bonus.positive?

      add!(
        user,
        bonus,
        reason: "signup_bonus",
        reference: "signup:#{user.id}",
        note: I18n.t("dating.points.signup_bonus"),
      )
    end
  end
end
