# frozen_string_literal: true

class DatingProfile < ActiveRecord::Base
  self.table_name = "dating_profiles"

  GENDERS = %w[male female other].freeze
  TARGET_GENDERS = %w[any male female other].freeze
  COMPANIES = %w[huawei other].freeze
  ALIAS_WORDS = %w[小鹿 月兔 栗子 云朵 海盐 桂花 山茶 星星 奶糖 青柠 莓莓 松果 团子 桃桃].freeze

  belongs_to :user

  before_validation :prepare_identity, on: :create
  before_validation :normalize_fields
  before_validation :compute_mbti

  validates :user_id, presence: true, uniqueness: true
  validates :public_id, :alias_name, presence: true, uniqueness: true
  validate :validate_identity
  validate :validate_birth_date
  validate :validate_numbers
  validate :validate_targets
  validate :validate_text
  validate :validate_mbti
  validate :validate_huawei_verification

  def age(as_of = Time.zone.today)
    return nil unless birth_year && birth_month

    # Only year and month are collected.  Be conservative during the birth
    # month so nobody under 18 can pass the adult check by entering that month.
    years = as_of.year - birth_year.to_i
    years -= 1 if as_of.month <= birth_month.to_i
    years
  end

  def huawei_verified?
    company == "huawei" && Dating::EmployeeVerification.active?(user)
  end

  private

  def prepare_identity
    self.public_id ||= SecureRandom.uuid
    self.alias_name ||= generate_alias_name
  end

  def generate_alias_name
    loop do
      candidate = "#{ALIAS_WORDS.sample} #{SecureRandom.hex(2).upcase}"
      return candidate unless DatingProfile.exists?(alias_name: candidate)
    end
  end

  def normalize_fields
    self.gender = gender.to_s
    self.target_gender = target_gender.to_s
    self.company = company.to_s
    self.bio = bio.to_s.strip
    self.company_name = company_name.to_s.strip.presence
    self.company_name = nil if company == "huawei"
    self.birth_private = ActiveModel::Type::Boolean.new.cast(birth_private)
    self.active = ActiveModel::Type::Boolean.new.cast(active)
    # The UI asks for a minimum height only; keep the legacy column at its
    # neutral maximum so old records cannot still impose a hidden upper bound.
    self.target_height_max = 250
    self.mbti_answers = Dating::Mbti.normalize_answers(mbti_answers)
  end

  def compute_mbti
    self.mbti = Dating::Mbti.type_for(mbti_answers)
  end

  def validate_identity
    errors.add(:gender, I18n.t("dating.errors.invalid_gender")) unless GENDERS.include?(gender)
    unless TARGET_GENDERS.include?(target_gender)
      errors.add(:target_gender, I18n.t("dating.errors.invalid_target_gender"))
    end
    errors.add(:company, I18n.t("dating.errors.invalid_company")) unless COMPANIES.include?(company)
  end

  def validate_birth_date
    current_year = Time.zone.today.year
    unless birth_year.is_a?(Integer) && birth_year.between?(1900, current_year)
      errors.add(:birth_year, I18n.t("dating.errors.invalid_birth_date"))
      return
    end
    unless birth_month.is_a?(Integer) && birth_month.between?(1, 12)
      errors.add(:birth_month, I18n.t("dating.errors.invalid_birth_date"))
      return
    end
    errors.add(:birth_year, I18n.t("dating.errors.underage")) if age.to_i < 18
  end

  def validate_numbers
    unless height_cm.is_a?(Integer) && height_cm.between?(100, 250)
      errors.add(:height_cm, I18n.t("dating.errors.invalid_height"))
    end
    unless weight_kg.is_a?(Integer) && weight_kg.between?(25, 300)
      errors.add(:weight_kg, I18n.t("dating.errors.invalid_weight"))
    end
    unless annual_income_wan.is_a?(Integer) && annual_income_wan.between?(0, 100_000)
      errors.add(:annual_income_wan, I18n.t("dating.errors.invalid_income"))
    end
  end

  def validate_targets
    unless target_age_min.is_a?(Integer) && target_age_max.is_a?(Integer) &&
             target_age_min.between?(18, 120) && target_age_max.between?(18, 120) &&
             target_age_min <= target_age_max
      errors.add(:target_age_min, I18n.t("dating.errors.invalid_target_age"))
    end

    unless target_height_min.is_a?(Integer) && target_height_min.between?(0, 250)
      errors.add(:target_height_min, I18n.t("dating.errors.invalid_target_height"))
    end

    unless target_income_min_wan.is_a?(Integer) &&
             target_income_min_wan.between?(0, 100_000)
      errors.add(:target_income_min_wan, I18n.t("dating.errors.invalid_target_income"))
    end
  end

  def validate_text
    if bio.length > 500
      errors.add(:bio, I18n.t("dating.errors.bio_too_long"))
    end
    if company_name.present? && company_name.length > 80
      errors.add(:company_name, I18n.t("dating.errors.company_name_too_long"))
    end
  end

  def validate_mbti
    return if mbti.present? && Dating::Mbti::TYPES.include?(mbti)

    errors.add(:mbti_answers, I18n.t("dating.errors.mbti_incomplete"))
  end

  def validate_huawei_verification
    return unless company == "huawei"
    return if Dating::EmployeeVerification.active?(user)

    errors.add(:company, I18n.t("dating.errors.huawei_verification_required"))
  end
end
