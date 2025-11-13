class CreateExchangeApiKeys < ActiveRecord::Migration[7.2]
  def change
    create_table :exchange_api_keys do |t|
      t.references :user
      t.string :exchange_name, default: "binance"
      t.string :api_key_encrypted
      t.string :api_secret_encrypted
      t.boolean :is_testnet, default: true
      t.boolean :is_active, default: false
      t.datetime :last_used_at


      t.timestamps
    end
  end
end
