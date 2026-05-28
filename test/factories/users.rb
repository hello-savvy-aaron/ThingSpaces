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
FactoryBot.define do
  factory :user do
    email_address { Faker::Internet.email }
    password { "password123" }

    trait :with_google_oauth do
      after(:create) do |user|
        create(:omni_auth_identity, user: user, provider: "google_oauth2")
      end
    end

    trait :with_github_oauth do
      after(:create) do |user|
        create(:omni_auth_identity, user: user, provider: "github")
      end
    end
  end
end
