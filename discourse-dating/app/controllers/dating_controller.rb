# frozen_string_literal: true

class DatingController < ::ApplicationController
  requires_login

  before_action :ensure_dating_enabled
  before_action :load_target_profile, only: %i[unlock relay block unblock report]

  PROFILE_FIELDS = %i[
    gender
    birth_year
    birth_month
    birth_private
    height_cm
    weight_kg
    annual_income_wan
    company
    company_name
    bio
    target_gender
    target_age_min
    target_age_max
    target_height_min
    target_height_max
    target_income_min_wan
    active
  ].freeze
  ALLOWED_PHOTO_TYPES = {
    ".jpg" => "image/jpeg",
    ".jpeg" => "image/jpeg",
    ".png" => "image/png",
    ".webp" => "image/webp",
    ".gif" => "image/gif",
  }.freeze

  def index
  end

  def state
    render json: Dating::State.for(current_user)
  end

  def update_profile
    profile = DatingProfile.find_or_initialize_by(user_id: current_user.id)
    profile.user = current_user
    profile.assign_attributes(profile_params)

    if profile.save
      Dating::Points.grant_signup_bonus!(current_user)
      render json: Dating::State.for(current_user)
    else
      render json: { errors: profile.errors.map(&:message).uniq }, status: 422
    end
  end

  def create_photo
    limit = SiteSetting.dating_max_photos.to_i
    if DatingPhoto.where(user_id: current_user.id).count >= limit
      return render_json_error(I18n.t("dating.errors.too_many_photos", count: limit), status: 422)
    end

    file = params[:file]
    unless file.respond_to?(:tempfile) && file.respond_to?(:original_filename)
      return render_json_error(I18n.t("dating.errors.photo_missing"), status: 422)
    end

    filename = file.original_filename.to_s
    extension = File.extname(filename).downcase
    content_type = ALLOWED_PHOTO_TYPES[extension]
    unless content_type
      return render_json_error(I18n.t("dating.errors.photo_type"), status: 422)
    end

    size = file.tempfile.size.to_i
    max_bytes = SiteSetting.max_image_size_kb.to_i.kilobytes
    if size <= 0 || (max_bytes.positive? && size > max_bytes)
      return render_json_error(
        I18n.t("dating.errors.photo_too_large", limit: SiteSetting.max_image_size_kb),
        status: 422,
      )
    end

    storage_key = "#{SecureRandom.uuid}.#{extension.delete_prefix(".")}"
    FileUtils.mkdir_p(DatingPhoto.storage_root)
    destination = File.join(DatingPhoto.storage_root, storage_key)
    File.open(destination, "wb") do |target|
      file.tempfile.rewind
      IO.copy_stream(file.tempfile, target)
    end

    position = DatingPhoto.where(user_id: current_user.id).maximum(:position).to_i + 1
    photo =
      DatingPhoto.new(
        user_id: current_user.id,
        storage_key: storage_key,
        content_type: content_type,
        byte_size: size,
        position: position,
      )
    if photo.save
      render json: Dating::State.for(current_user)
    else
      FileUtils.rm_f(destination)
      render json: { errors: photo.errors.map(&:message).uniq }, status: 422
    end
  rescue StandardError => e
    Rails.logger.warn("[discourse-dating] photo upload failed: #{e.class}: #{e.message}")
    render_json_error(I18n.t("dating.errors.photo_upload_failed"), status: 422)
  end

  def destroy_photo
    photo = DatingPhoto.find_by(id: params[:id], user_id: current_user.id)
    return render_json_error(I18n.t("dating.errors.photo_missing"), status: 404) unless photo

    photo.destroy!
    photo.delete_file!
    render json: Dating::State.for(current_user)
  end

  def unlock
    return unless ensure_matched!

    result = Dating::Unlocks.unlock!(viewer: current_user, profile: @target_profile)
    if result[:status] == :insufficient
      render json: {
               error_type: "insufficient_points",
               error: I18n.t(
                 "dating.errors.insufficient_points",
                 cost: result[:cost],
                 balance: result[:balance],
               ),
               balance: result[:balance],
               cost: result[:cost],
               points_rules: Dating::State.points_rules,
             }, status: 402
      return
    end

    render json: Dating::State.for(current_user).merge(notice: result[:status].to_s)
  end

  def relay
    return unless ensure_matched!

    thread = Dating::Relay.ensure_thread!(user: current_user, peer: @target_profile.user)
    render json: { topic_url: thread.topic.relative_url }
  rescue StandardError => e
    Rails.logger.warn("[discourse-dating] relay open failed: #{e.class}: #{e.message}")
    render_json_error(I18n.t("dating.errors.relay_unavailable"), status: 422)
  end

  def block
    return unless ensure_matched!

    DatingBlock.find_or_create_by!(blocker_id: current_user.id, blocked_id: @target_profile.user_id)
    render json: Dating::State.for(current_user)
  rescue ActiveRecord::RecordInvalid => e
    render_json_error(e.record.errors.map(&:message).uniq.join("；"), status: 422)
  end

  def unblock
    DatingBlock.where(blocker_id: current_user.id, blocked_id: @target_profile.user_id).destroy_all
    render json: Dating::State.for(current_user)
  end

  def report
    return unless ensure_matched!

    reason = params[:reason].to_s
    details = params[:details].to_s.strip
    unless DatingReport::REASONS.include?(reason)
      return render_json_error(I18n.t("dating.errors.invalid_report_reason"), status: 422)
    end

    report =
      DatingReport.new(
        reporter_id: current_user.id,
        reported_id: @target_profile.user_id,
        reason: reason,
        details: details,
      )
    if report.save
      render json: Dating::State.for(current_user).merge(report_submitted: true)
    else
      render json: { errors: report.errors.map(&:message).uniq }, status: 422
    end
  end

  private

  def ensure_dating_enabled
    raise Discourse::InvalidAccess unless SiteSetting.dating_enabled
  end

  def load_target_profile
    @target_profile = DatingProfile.find_by(public_id: params[:public_id].to_s)
    raise Discourse::NotFound if @target_profile.blank?
  end

  def ensure_matched!
    return true if Dating::Matcher.matched?(current_user, @target_profile.user)

    render_json_error(I18n.t("dating.errors.not_matched"), status: 403)
    false
  end

  def profile_params
    source = params[:profile].respond_to?(:permit) ? params[:profile] : params
    attrs = source.permit(*PROFILE_FIELDS).to_h
    answers = source[:mbti_answers]
    if answers.present?
      attrs[:mbti_answers] =
        if answers.respond_to?(:to_unsafe_h)
          answers.to_unsafe_h
        elsif answers.respond_to?(:to_h)
          answers.to_h
        else
          {}
        end
    end
    attrs
  end
end
