# frozen_string_literal: true

class AddLocalStorageToDatingPhotos < ActiveRecord::Migration[7.2]
  def up
    add_column :dating_photos, :storage_key, :string unless column_exists?(:dating_photos, :storage_key)
    add_column :dating_photos, :content_type, :string unless column_exists?(:dating_photos, :content_type)
    add_column :dating_photos, :byte_size, :integer unless column_exists?(:dating_photos, :byte_size)
    change_column_null :dating_photos, :upload_id, true
    add_index :dating_photos, :storage_key, unique: true, if_not_exists: true
  end

  def down
    remove_index :dating_photos, :storage_key, if_exists: true
    remove_column :dating_photos, :storage_key if column_exists?(:dating_photos, :storage_key)
    remove_column :dating_photos, :content_type if column_exists?(:dating_photos, :content_type)
    remove_column :dating_photos, :byte_size if column_exists?(:dating_photos, :byte_size)
  end
end
