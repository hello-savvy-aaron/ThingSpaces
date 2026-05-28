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
FactoryBot.define do
  factory :phone_verification do
    phone_number { "MyString" }
    code { "MyString" }
    expires_at { "2025-10-12 03:08:04" }
    verified_at { "2025-10-12 03:08:04" }
    ip_address { "MyString" }
    user_agent { "MyText" }
  end
end
