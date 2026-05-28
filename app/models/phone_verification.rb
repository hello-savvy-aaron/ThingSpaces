# == Schema Information
#
# Table name: phone_verifications
#
#  id           :bigint           not null, primary key
#  code         :string           not null
#  expires_at   :datetime         not null
#  ip_address   :string
#  phone_number :string           not null
#  user_agent   :text
#  verified_at  :datetime
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_phone_verifications_on_code          (code)
#  index_phone_verifications_on_expires_at    (expires_at)
#  index_phone_verifications_on_phone_number  (phone_number)
#
class PhoneVerification < ApplicationRecord
  validates :phone_number, presence: true, format: { with: /\A\+?[1-9]\d{1,14}\z/ }
  validates :code, presence: true, length: { is: 6 }
  validates :expires_at, presence: true

  # Generate a 6-digit verification code
  def self.generate_code
    SecureRandom.random_number(900_000) + 100_000
  end

  # Create a new verification code for a phone number
  def self.create_for_phone(phone_number, ip_address: nil, user_agent: nil)
    # Clean up old unverified codes for this phone number
    where(phone_number: phone_number, verified_at: nil).where("expires_at < ?", Time.current).delete_all

    create!(
      phone_number: phone_number,
      code: generate_code.to_s,
      expires_at: 10.minutes.from_now,
      ip_address: ip_address,
      user_agent: user_agent
    )
  end

  # Verify a code for a phone number
  def self.verify_code(phone_number, code)
    verification = where(
      phone_number: phone_number,
      code: code,
      verified_at: nil
    ).where("expires_at > ?", Time.current).first

    if verification
      verification.update!(verified_at: Time.current)
      true
    else
      false
    end
  end

  # Check if code is valid
  def valid?
    verified_at.nil? && expires_at > Time.current
  end

  # Check if code is expired
  def expired?
    expires_at <= Time.current
  end

  # Check if code has been verified
  def verified?
    verified_at.present?
  end
end
