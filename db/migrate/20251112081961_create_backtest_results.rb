class CreateBacktestResults < ActiveRecord::Migration[7.2]
  def change
    create_table :backtest_results do |t|
      t.references :trading_strategy
      t.string :symbol
      t.datetime :start_date
      t.datetime :end_date
      t.decimal :initial_capital, default: 10000.0
      t.decimal :final_capital, default: 10000.0
      t.decimal :total_return, default: 0.0
      t.decimal :win_rate, default: 0.0
      t.decimal :max_drawdown, default: 0.0
      t.decimal :sharpe_ratio
      t.integer :total_trades, default: 0
      t.integer :profitable_trades, default: 0
      t.jsonb :results_data, default: {}


      t.timestamps
    end
  end
end
