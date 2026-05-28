# == Schema Information
#
# Table name: users
#
#  id                :bigint           not null, primary key
#  email_address     :string           not null
#  name              :string
#  password_digest   :string           not null
#  phone_number      :string
#  phone_verified_at :datetime
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#  index_users_on_phone_number   (phone_number) UNIQUE
#
class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :omni_auth_identities, dependent: :destroy
  has_many :user_roles, dependent: :destroy
  has_many :roles, through: :user_roles
  has_many :user_links, dependent: :destroy

  validates :email_address, presence: true,
            format: { with: URI::MailTo::EMAIL_REGEXP },
            uniqueness: { case_sensitive: false }
  validates :password, on: [ :registration, :password_change ],
            presence: true,
            length: { minimum: 8, maximum: 72 }
  validates :name, length: { maximum: 100 }, allow_blank: true
  validates :phone_number, format: { with: /\A\+?[1-9]\d{1,14}\z/, message: "must be a valid phone number" },
            uniqueness: true,
            allow_blank: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ->(n) { n.strip }
  normalizes :phone_number, with: ->(p) { p&.gsub(/[^\d+]/, "") }

  # Role checking methods
  def has_role?(role_name)
    roles.exists?(name: role_name)
  end

  def admin?
    has_role?(Role::ADMIN)
  end

  def add_role(role_name)
    role = Role.find_by(name: role_name)
    roles << role if role && !has_role?(role_name)
  end

  def self.create_from_oauth(auth)
    email = auth.info.email
    user = self.new email_address: email, password: SecureRandom.base64(64).truncate_bytes(64)
    user.save
    user
  end

  def signed_in_with_oauth(auth)
    save if name_changed?
  end

  # Phone authentication methods
  def phone_verified?
    phone_verified_at.present?
  end

  def self.find_or_create_by_phone(phone_number)
    find_or_initialize_by(phone_number: phone_number)
  end
end
