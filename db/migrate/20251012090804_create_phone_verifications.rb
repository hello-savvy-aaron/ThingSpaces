class CreatePhoneVerifications < ActiveRecord::Migration[8.0]
  def change
    create_table :phone_verifications do |t|
      t.string :phone_number, null: false
      t.string :code, null: false
      t.datetime :expires_at, null: false
      t.datetime :verified_at
      t.string :ip_address
      t.text :user_agent

      t.timestamps
    end

    add_index :phone_verifications, :phone_number
    add_index :phone_verifications, :code
    add_index :phone_verifications, :expires_at
  end
end
