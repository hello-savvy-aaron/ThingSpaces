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
require 'rails_helper'

RSpec.describe NotificationSignup, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
