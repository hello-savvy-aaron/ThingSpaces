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
require 'rails_helper'

RSpec.describe BetaSignup, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
