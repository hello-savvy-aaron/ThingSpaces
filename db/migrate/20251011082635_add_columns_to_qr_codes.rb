class AddColumnsToQrCodes < ActiveRecord::Migration[8.0]
  def change
    add_reference :qr_codes, :user, null: true, foreign_key: true unless column_exists?(:qr_codes, :user_id)
    add_column :qr_codes, :code, :string, null: false unless column_exists?(:qr_codes, :code)
    add_column :qr_codes, :metadata, :json, default: {} unless column_exists?(:qr_codes, :metadata)

    add_index :qr_codes, :code, unique: true unless index_exists?(:qr_codes, :code)
    add_index :qr_codes, :created_at unless index_exists?(:qr_codes, :created_at)
  end
end
