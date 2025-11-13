class CreateTradingStrategies < ActiveRecord::Migration[7.2]
  def change
    create_table :trading_strategies do |t|
      t.references :user
      t.string :name, default: "Untitled"
      t.text :description
      t.string :ai_model, default: "gemini-2.5-flash"
      t.text :strategy_rules
      t.jsonb :parameters, default: {}
      t.string :status, default: "inactive"
      t.decimal :performance_score, default: 0.0
      t.integer :total_trades, default: 0
      t.integer :profitable_trades, default: 0


      t.timestamps
    end
  end
end
