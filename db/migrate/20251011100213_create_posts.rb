class CreatePosts < ActiveRecord::Migration[8.0]
  def change
    create_table :posts do |t|
      t.string :title
      t.string :slug
      t.text :content
      t.text :excerpt
      t.string :meta_title
      t.string :meta_description
      t.string :keywords
      t.string :author
      t.string :category
      t.datetime :published_at
      t.boolean :featured
      t.integer :read_time
      t.string :content_format

      t.timestamps
    end
    add_index :posts, :slug, unique: true
    add_index :posts, :published_at
    add_index :posts, :featured
    add_index :posts, :category
  end
end
