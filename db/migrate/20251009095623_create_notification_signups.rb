class CreateNotificationSignups < ActiveRecord::Migration[8.0]
  def change
    create_table :notification_signups do |t|
      t.string :email_address, null: false
      t.boolean :notified, default: false, null: false

      t.timestamps
    end
    add_index :notification_signups, :email_address, unique: true
  end
end
