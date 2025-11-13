class AddExchangeApiKeyIdToTradingStrategies < ActiveRecord::Migration[7.2]
  def change
    add_column :trading_strategies, :exchange_api_key_id, :bigint
    add_index :trading_strategies, :exchange_api_key_id
  end
end
