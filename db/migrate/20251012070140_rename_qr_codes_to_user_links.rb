class RenameQrCodesToUserLinks < ActiveRecord::Migration[8.0]
  def change
    rename_table :qr_codes, :user_links
  end
end
