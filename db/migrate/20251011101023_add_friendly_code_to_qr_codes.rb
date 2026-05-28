class AddFriendlyCodeToQrCodes < ActiveRecord::Migration[8.0]
  def change
    add_column :qr_codes, :friendly_code, :string
    add_index :qr_codes, :friendly_code, unique: true
  end
end
