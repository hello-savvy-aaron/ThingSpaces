class AddNameToQrCodes < ActiveRecord::Migration[8.0]
  def change
    add_column :qr_codes, :name, :string
  end
end
