# == Schema Information
#
# Table name: notification_signups
#
#  id            :bigint           not null, primary key
#  email_address :string           not null
#  notified      :boolean          default(FALSE), not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
# Indexes
#
#  index_notification_signups_on_email_address  (email_address) UNIQUE
#
class NotificationSignup < ApplicationRecord
  validates :email_address, presence: true,
                            uniqueness: { case_sensitive: false },
                            format: { with: URI::MailTo::EMAIL_REGEXP }

  normalizes :email_address, with: ->(email) { email.strip.downcase }
end
