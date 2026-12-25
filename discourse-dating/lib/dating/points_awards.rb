# frozen_string_literal: true

module ::Dating
  module PointsAwards
    module_function

    def after_post_created(post, user)
      return unless post && user
      return if user.id.to_i <= 0 || user.id == Discourse.system_user.id
      return unless post.post_type == Post.types[:regular]

      topic = post.topic
      return unless topic && topic.archetype == Archetype.default

      if post.post_number.to_i <= 1
        amount = SiteSetting.dating_points_per_topic.to_i
        reason = "topic_created"
        note = I18n.t("dating.points.topic_created")
      else
        amount = SiteSetting.dating_points_per_reply.to_i
        reason = "reply_created"
        note = I18n.t("dating.points.reply_created")
      end
      return unless amount.positive?

      Dating::Points.add!(
        user,
        amount,
        reason: reason,
        reference: "post:#{post.id}",
        note: "#{note} ##{post.id}",
      )
    end

    def after_like_created(post_action)
      return if post_action.blank?
      return if post_action.deleted_at.present?
      return unless post_action.post_action_type_id == PostActionType.types[:like]

      post = Post.find_by(id: post_action.post_id)
      return unless post && post.post_type == Post.types[:regular]
      topic = post.topic
      return unless topic && topic.archetype == Archetype.default

      liker = User.find_by(id: post_action.user_id)
      author = User.find_by(id: post.user_id)
      return unless liker && author && liker.id != author.id

      if (amount = SiteSetting.dating_points_per_like_given.to_i).positive?
        Dating::Points.add!(
          liker,
          amount,
          reason: "like_given",
          reference: "like:#{liker.id}:#{post.id}:giver",
          note: I18n.t("dating.points.like_given"),
        )
      end
      if (amount = SiteSetting.dating_points_per_like_received.to_i).positive?
        Dating::Points.add!(
          author,
          amount,
          reason: "like_received",
          reference: "like:#{liker.id}:#{post.id}:receiver",
          note: I18n.t("dating.points.like_received"),
        )
      end
    end
  end
end
