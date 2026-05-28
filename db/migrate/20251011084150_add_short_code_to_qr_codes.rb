class AddShortCodeToQrCodes < ActiveRecord::Migration[8.0]
  def change
    add_column :qr_codes, :short_code, :string
    add_index :qr_codes, :short_code, unique: true
  end
end
