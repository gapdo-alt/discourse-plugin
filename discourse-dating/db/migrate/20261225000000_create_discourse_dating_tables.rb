# frozen_string_literal: true

class CreateDiscourseDatingTables < ActiveRecord::Migration[7.2]
  def up
    create_table :dating_profiles, if_not_exists: true do |t|
      t.integer :user_id, null: false
      t.string :public_id, null: false
      t.string :alias_name, null: false
      t.string :gender, null: false
      t.integer :birth_year, null: false
      t.integer :birth_month, null: false
      t.boolean :birth_private, null: false, default: false
      t.integer :height_cm, null: false
      t.integer :weight_kg, null: false
      t.integer :annual_income_wan, null: false, default: 0
      t.string :company, null: false, default: "other"
      t.string :company_name
      t.text :bio, null: false, default: ""
      t.string :mbti
      t.jsonb :mbti_answers, null: false, default: {}
      t.string :target_gender, null: false, default: "any"
      t.integer :target_age_min, null: false, default: 18
      t.integer :target_age_max, null: false, default: 99
      t.integer :target_height_min, null: false, default: 0
      t.integer :target_height_max, null: false, default: 250
      t.integer :target_income_min_wan, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :dating_profiles, :user_id, unique: true, if_not_exists: true
    add_index :dating_profiles, :public_id, unique: true, if_not_exists: true
    add_index :dating_profiles, :alias_name, unique: true, if_not_exists: true
    add_index :dating_profiles, :active, if_not_exists: true

    create_table :dating_photos, if_not_exists: true do |t|
      t.integer :user_id, null: false
      t.integer :upload_id, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :dating_photos, :user_id, if_not_exists: true
    add_index :dating_photos, :upload_id, unique: true, if_not_exists: true
    add_index :dating_photos, %i[user_id position], if_not_exists: true

    create_table :dating_blocks, if_not_exists: true do |t|
      t.integer :blocker_id, null: false
      t.integer :blocked_id, null: false
      t.timestamps
    end
    add_index :dating_blocks, %i[blocker_id blocked_id], unique: true, if_not_exists: true
    add_index :dating_blocks, :blocked_id, if_not_exists: true

    create_table :dating_reports, if_not_exists: true do |t|
      t.integer :reporter_id, null: false
      t.integer :reported_id, null: false
      t.string :reason, null: false
      t.text :details, null: false, default: ""
      t.string :status, null: false, default: "open"
      t.datetime :resolved_at
      t.integer :handled_by_id
      t.timestamps
    end
    add_index :dating_reports, :reporter_id, if_not_exists: true
    add_index :dating_reports, :reported_id, if_not_exists: true
    add_index :dating_reports, :status, if_not_exists: true
    add_index :dating_reports, :created_at, if_not_exists: true

    create_table :dating_unlocks, if_not_exists: true do |t|
      t.integer :viewer_id, null: false
      t.integer :target_user_id, null: false
      t.integer :points_spent, null: false, default: 0
      t.timestamps
    end
    add_index :dating_unlocks, %i[viewer_id target_user_id], unique: true, if_not_exists: true
    add_index :dating_unlocks, :target_user_id, if_not_exists: true

    create_table :dating_wallets, if_not_exists: true do |t|
      t.integer :user_id, null: false
      t.integer :balance, null: false, default: 0
      t.timestamps
    end
    add_index :dating_wallets, :user_id, unique: true, if_not_exists: true

    create_table :dating_point_entries, if_not_exists: true do |t|
      t.integer :user_id, null: false
      t.integer :amount, null: false
      t.string :reason, null: false
      t.string :reference, null: false
      t.string :note
      t.timestamps
    end
    add_index :dating_point_entries, %i[user_id reference], unique: true, if_not_exists: true
    add_index :dating_point_entries, :user_id, if_not_exists: true
    add_index :dating_point_entries, :created_at, if_not_exists: true

    create_table :dating_relay_threads, if_not_exists: true do |t|
      t.integer :user_id, null: false
      t.integer :peer_user_id, null: false
      t.integer :topic_id, null: false
      t.timestamps
    end
    add_index :dating_relay_threads, %i[user_id peer_user_id], unique: true, if_not_exists: true
    add_index :dating_relay_threads, :topic_id, unique: true, if_not_exists: true
    add_index :dating_relay_threads, :peer_user_id, if_not_exists: true
  end

  def down
    drop_table :dating_relay_threads, if_exists: true
    drop_table :dating_point_entries, if_exists: true
    drop_table :dating_wallets, if_exists: true
    drop_table :dating_unlocks, if_exists: true
    drop_table :dating_reports, if_exists: true
    drop_table :dating_blocks, if_exists: true
    drop_table :dating_photos, if_exists: true
    drop_table :dating_profiles, if_exists: true
  end
end
