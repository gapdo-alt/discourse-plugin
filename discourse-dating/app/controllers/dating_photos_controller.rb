# frozen_string_literal: true

class DatingPhotosController < ::ApplicationController
  requires_login
  skip_before_action :check_xhr, only: :show
  before_action :ensure_dating_enabled

  def show
    photo = DatingPhoto.find_by(id: params[:id])
    return render plain: "Not Found", status: 404 unless photo

    allowed = photo.user_id == current_user.id
    unless allowed
      target_user = User.find_by(id: photo.user_id)
      allowed =
        target_user.present? &&
          Dating::Matcher.matched?(current_user, target_user) &&
          DatingUnlock.exists?(viewer_id: current_user.id, target_user_id: target_user.id)
    end
    return render plain: "Forbidden", status: 403 unless allowed

    path = photo.file_path
    return render plain: "Not Found", status: 404 unless File.file?(path)

    response.headers["Cache-Control"] = "private, no-store"
    extension = File.extname(photo.storage_key).downcase
    send_file(
      path,
      type: photo.content_type,
      disposition: "inline",
      filename: "dating-photo-#{photo.id}#{extension}",
    )
  end

  private

  def ensure_dating_enabled
    raise Discourse::InvalidAccess unless SiteSetting.dating_enabled
  end
end
