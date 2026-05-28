# == Schema Information
#
# Table name: beta_signups
#
#  id            :bigint           not null, primary key
#  confirmed_at  :datetime
#  email_address :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
# Indexes
#
#  index_beta_signups_on_email_address  (email_address) UNIQUE
#
class BetaSignup < ApplicationRecord
  validates :email_address, presence: true,
                            uniqueness: { case_sensitive: false },
                            format: { with: URI::MailTo::EMAIL_REGEXP }

  normalizes :email_address, with: ->(email) { email.strip.downcase }

  def confirmed?
    confirmed_at.present?
  end

  def mark_as_confirmed!
    update(confirmed_at: Time.current)
  end
end
