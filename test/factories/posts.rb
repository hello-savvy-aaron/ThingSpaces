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
FactoryBot.define do
  factory :post do
    title { "MyString" }
    slug { "MyString" }
    content { "MyText" }
    excerpt { "MyText" }
    meta_title { "MyString" }
    meta_description { "MyString" }
    keywords { "MyString" }
    author { "MyString" }
    category { "MyString" }
    published_at { "2025-10-11 04:02:13" }
    featured { false }
    read_time { 1 }
    content_format { "MyString" }
  end
end
