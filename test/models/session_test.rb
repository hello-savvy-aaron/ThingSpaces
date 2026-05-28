# == Schema Information
#
# Table name: sessions
#
#  id         :bigint           not null, primary key
#  ip_address :string
#  user_agent :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_sessions_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
require "test_helper"

class SessionTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    session = build(:session)
    assert session.valid?
  end

  test "should belong to user" do
    user = create(:user)
    session = create(:session, user: user)
    assert_equal user, session.user
  end

  test "should require user" do
    session = build(:session, user: nil)
    assert_not session.valid?
  end
end
