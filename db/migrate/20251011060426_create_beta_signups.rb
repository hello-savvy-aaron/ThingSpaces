class CreateBetaSignups < ActiveRecord::Migration[8.0]
  def change
    create_table :beta_signups do |t|
      t.string :email_address
      t.datetime :confirmed_at

      t.timestamps
    end
    add_index :beta_signups, :email_address, unique: true
  end
end
