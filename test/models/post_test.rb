# == Schema Information
#
# Table name: posts
#
#  id               :bigint           not null, primary key
#  author           :string
#  category         :string
#  content          :text
#  content_format   :string
#  excerpt          :text
#  featured         :boolean
#  keywords         :string
#  meta_description :string
#  meta_title       :string
#  published_at     :datetime
#  read_time        :integer
#  slug             :string
#  title            :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_posts_on_category      (category)
#  index_posts_on_featured      (featured)
#  index_posts_on_published_at  (published_at)
#  index_posts_on_slug          (slug) UNIQUE
#
require "test_helper"

class PostTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
