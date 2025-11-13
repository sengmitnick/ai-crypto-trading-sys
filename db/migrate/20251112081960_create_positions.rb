class CreatePositions < ActiveRecord::Migration[7.2]
  def change
    create_table :positions do |t|
      t.references :user
      t.references :trading_strategy
      t.references :exchange_api_key
      t.string :symbol
      t.string :side, default: "long"
      t.decimal :entry_price, default: 0.0
      t.decimal :current_price, default: 0.0
      t.decimal :quantity, default: 0.0
      t.decimal :unrealized_pnl, default: 0.0
      t.string :status, default: "open"
      t.datetime :opened_at


      t.timestamps
    end
  end
end
