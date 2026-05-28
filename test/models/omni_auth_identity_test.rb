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
require "test_helper"

class OmniAuthIdentityTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    identity = build(:omni_auth_identity)
    assert identity.valid?
  end

  test "should belong to user" do
    user = create(:user)
    identity = create(:omni_auth_identity, user: user)
    assert_equal user, identity.user
  end

  test "should require user" do
    identity = build(:omni_auth_identity, user: nil)
    assert_not identity.valid?
  end

  test "should support multiple providers for same user" do
    user = create(:user)
    google_identity = create(:omni_auth_identity, user: user, provider: "google_oauth2")
    github_identity = create(:omni_auth_identity, user: user, provider: "github")

    assert_equal 2, user.omni_auth_identities.count
    assert_includes user.omni_auth_identities.pluck(:provider), "google_oauth2"
    assert_includes user.omni_auth_identities.pluck(:provider), "github"
  end
end
