# frozen_string_literal: true

require "fileutils"

class DatingPhoto < ActiveRecord::Base
  self.table_name = "dating_photos"

  belongs_to :user

  validates :user_id, :storage_key, :content_type, :byte_size, presence: true
  validates :storage_key, uniqueness: true
  validate :within_limit, on: :create

  def self.storage_root
    ENV.fetch("DATING_PHOTO_STORAGE_ROOT", "/shared/dating_photos")
  end

  def file_path
    File.join(self.class.storage_root, storage_key)
  end

  def delete_file!
    FileUtils.rm_f(file_path)
  end

  private

  def within_limit
    limit = SiteSetting.dating_max_photos.to_i
    if DatingPhoto.where(user_id: user_id).count >= limit
      errors.add(:base, I18n.t("dating.errors.too_many_photos", count: limit))
    end
  end
end
