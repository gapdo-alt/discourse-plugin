# frozen_string_literal: true

# name: discourse-dating
# about: 恋爱交友 — 匿名资料、MBTI、华为员工验证、双向匹配、点数解锁与匿名私信中转
# version: 0.1.0
# authors: Gap.do
# required_version: 3.0.0

enabled_site_setting :dating_enabled

register_asset "stylesheets/common/dating.scss"

add_admin_route "admin.plugins.dating.title", "dating", use_new_show_route: true

module ::Dating
  PLUGIN_NAME = "discourse-dating"
end

after_initialize do
  require_relative "lib/dating/mbti"
  require_relative "lib/dating/employee_verification"
  require_relative "lib/dating/blocks"
  require_relative "lib/dating/points"
  require_relative "lib/dating/points_awards"
  require_relative "lib/dating/matcher"
  require_relative "lib/dating/unlocks"
  require_relative "lib/dating/relay"
  require_relative "lib/dating/state"

  require_relative "app/models/dating_profile"
  require_relative "app/models/dating_photo"
  require_relative "app/models/dating_block"
  require_relative "app/models/dating_report"
  require_relative "app/models/dating_unlock"
  require_relative "app/models/dating_wallet"
  require_relative "app/models/dating_point_entry"
  require_relative "app/models/dating_relay_thread"

  require_relative "app/controllers/dating_controller"
  require_relative "app/controllers/dating_photos_controller"
  require_relative "app/controllers/dating/admin_controller"

  on(:post_created) do |post, _opts, user|
    next unless SiteSetting.dating_enabled

    begin
      Dating::PointsAwards.after_post_created(post, user)
    rescue StandardError => e
      Rails.logger.warn("[discourse-dating] points post hook: #{e.class}: #{e.message}")
    end

    begin
      Dating::Relay.deliver_post(post)
    rescue StandardError => e
      Rails.logger.warn("[discourse-dating] relay post hook: #{e.class}: #{e.message}")
    end
  end

  on(:like_created) do |post_action, _creator|
    next unless SiteSetting.dating_enabled

    begin
      Dating::PointsAwards.after_like_created(post_action)
    rescue StandardError => e
      Rails.logger.warn("[discourse-dating] points like hook: #{e.class}: #{e.message}")
    end
  end
end

Discourse::Application.routes.append do
  get "/dating" => "dating#index"
  get "/dating/state" => "dating#state"
  put "/dating/profile" => "dating#update_profile"
  post "/dating/photos" => "dating#create_photo"
  delete "/dating/photos/:id" => "dating#destroy_photo"
  get "/dating/photos/:id" => "dating_photos#show"
  post "/dating/matches/:public_id/unlock" => "dating#unlock"
  post "/dating/matches/:public_id/relay" => "dating#relay"
  post "/dating/matches/:public_id/block" => "dating#block"
  delete "/dating/blocks/:public_id" => "dating#unblock"
  post "/dating/matches/:public_id/report" => "dating#report"

  get "/admin/dating/reports" => "dating/admin#reports", :constraints => AdminConstraint.new
  put "/admin/dating/reports/:id" => "dating/admin#update_report", :constraints => AdminConstraint.new
end
