class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :event_name, null: false
      t.references :user, null: true, foreign_key: true
      t.json :metadata, default: {}

      t.timestamps
    end

    add_index :events, :event_name
    add_index :events, :created_at
  end
end
