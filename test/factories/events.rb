# == Schema Information
#
# Table name: events
#
#  id         :bigint           not null, primary key
#  event_name :string           not null
#  metadata   :json
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint
#
# Indexes
#
#  index_events_on_created_at  (created_at)
#  index_events_on_event_name  (event_name)
#  index_events_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :event do
    event_name { "MyString" }
    user { nil }
    metadata { "" }
  end
end
