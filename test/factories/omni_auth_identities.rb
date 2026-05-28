# == Schema Information
#
# Table name: omni_auth_identities
#
#  id         :bigint           not null, primary key
#  provider   :string
#  uid        :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_omni_auth_identities_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :omni_auth_identity do
    user
    provider { "google_oauth2" }
    uid { Faker::Alphanumeric.alphanumeric(number: 20) }

    trait :github do
      provider { "github" }
    end
  end
end
