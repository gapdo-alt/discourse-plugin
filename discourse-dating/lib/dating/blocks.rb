# frozen_string_literal: true

module ::Dating
  module Blocks
    module_function

    def blocked_between?(user_a, user_b)
      a = user_a.respond_to?(:id) ? user_a.id : user_a.to_i
      b = user_b.respond_to?(:id) ? user_b.id : user_b.to_i
      return false if a <= 0 || b <= 0 || a == b

      DatingBlock
        .where(
          "(blocker_id = :a AND blocked_id = :b) OR (blocker_id = :b AND blocked_id = :a)",
          a: a,
          b: b,
        )
        .exists?
    end
  end
end
