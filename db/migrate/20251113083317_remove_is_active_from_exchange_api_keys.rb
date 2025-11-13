class RemoveIsActiveFromExchangeApiKeys < ActiveRecord::Migration[7.2]
  def change
    remove_column :exchange_api_keys, :is_active, :boolean
  end
end
