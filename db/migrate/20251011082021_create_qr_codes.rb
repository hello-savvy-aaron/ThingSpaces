class CreateQrCodes < ActiveRecord::Migration[8.0]
  def change
    create_table :qr_codes do |t|
      t.references :user, null: true, foreign_key: true
      t.string :code, null: false
      t.json :metadata, default: {}

      t.timestamps
    end

    add_index :qr_codes, :code, unique: true
    add_index :qr_codes, :created_at
  end
end
