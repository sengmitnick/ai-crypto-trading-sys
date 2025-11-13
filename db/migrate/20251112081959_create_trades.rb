class CreateTrades < ActiveRecord::Migration[7.2]
  def change
    create_table :trades do |t|
      t.references :user
      t.references :trading_strategy
      t.references :exchange_api_key
      t.string :symbol
      t.string :side, default: "buy"
      t.decimal :entry_price, default: 0.0
      t.decimal :exit_price
      t.decimal :quantity, default: 0.0
      t.decimal :profit_loss, default: 0.0
      t.string :status, default: "open"
      t.datetime :opened_at
      t.datetime :closed_at
      t.text :notes


      t.timestamps
    end
  end
end
