# frozen_string_literal: true

module ::Dating
  # Anonymous text-message relay.
  #
  # Each side gets their own private-message thread whose only other
  # participant is the relay bot.  A post written by the real user is copied
  # into the peer's separate bot thread, authored by the bot.  The peer never
  # joins the sender's thread, so the real Discourse account is not exposed.
  module Relay
    module_function

    def bot_username
      SiteSetting.dating_relay_bot_username.to_s.strip.downcase
    end

    def bot_name
      SiteSetting.dating_relay_bot_name.to_s.strip.presence || "红线小邮差"
    end

    def bot_user
      username = bot_username
      raise Discourse::InvalidParameters.new(:dating_relay_bot_username) if username.blank?

      if (existing = User.find_by(username: username))
        ensure_safe_bot!(existing)
        return existing
      end

      user =
        User.new(
          username: username,
          email: "#{username}@dating.invalid",
          name: bot_name,
          password: SecureRandom.hex(24),
        )
      user.active = true
      user.approved = true
      user.save!
      user.email_tokens.update_all(confirmed: true)
      user.activate
      user.change_trust_level!(TrustLevel[2]) if user.trust_level < TrustLevel[2]
      user.custom_fields["dating_relay_bot"] = "true"
      user.save_custom_fields
      user
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      existing = User.find_by(username: username)
      raise unless existing

      ensure_safe_bot!(existing)
      existing
    end

    def ensure_safe_bot!(user)
      if user.admin? || user.moderator? || !user.active?
        raise "dating relay bot username belongs to an administrative or inactive account"
      end
    end

    def ensure_thread!(user:, peer:)
      existing = DatingRelayThread.find_by(user_id: user.id, peer_user_id: peer.id)
      return existing if existing

      peer_profile = DatingProfile.find_by(user_id: peer.id)
      raise Discourse::NotFound if peer_profile.blank?

      bot = bot_user
      post =
        PostCreator.create!(
          bot,
          title: I18n.t("dating.relay.thread_title", alias: peer_profile.alias_name),
          raw: I18n.t("dating.relay.intro", alias: peer_profile.alias_name),
          archetype: Archetype.private_message,
          target_user_ids: [user.id],
          skip_rate_limits: true,
          skip_validations: true,
        )

      DatingRelayThread.create!(
        user_id: user.id,
        peer_user_id: peer.id,
        topic_id: post.topic_id,
      )
    rescue ActiveRecord::RecordNotUnique
      DatingRelayThread.find_by!(user_id: user.id, peer_user_id: peer.id)
    end

    def deliver_post(post)
      return if post.blank?
      return unless post.post_type == Post.types[:regular]

      thread = DatingRelayThread.find_by(topic_id: post.topic_id)
      return unless thread
      return unless post.user_id == thread.user_id

      sender = User.find_by(id: thread.user_id)
      peer = User.find_by(id: thread.peer_user_id)
      return unless sender && peer

      unless Dating::Matcher.matched?(sender, peer)
        post_notice(thread, I18n.t("dating.relay.stopped"))
        return
      end

      if post.upload_ids.present? || post.raw.to_s.include?("upload://")
        post_notice(thread, I18n.t("dating.relay.attachments_unsupported"))
        return
      end

      body = post.raw.to_s.strip
      return if body.blank?

      peer_thread = ensure_thread!(user: peer, peer: sender)
      PostCreator.create!(
        bot_user,
        topic_id: peer_thread.topic_id,
        raw: I18n.t("dating.relay.forwarded", body: body),
        skip_rate_limits: true,
        skip_validations: true,
      )
    end

    def post_notice(thread, text)
      PostCreator.create!(
        bot_user,
        topic_id: thread.topic_id,
        raw: text,
        skip_rate_limits: true,
        skip_validations: true,
      )
    rescue StandardError => e
      Rails.logger.warn("[discourse-dating] relay notice failed: #{e.message}")
    end
  end
end
