FactoryBot.define do
  factory :backtest_result do

    association :trading_strategy
    symbol { "MyString" }
    start_date { Time.current }
    end_date { Time.current }
    initial_capital { 9.99 }
    final_capital { 9.99 }
    total_return { 9.99 }
    win_rate { 9.99 }
    max_drawdown { 9.99 }
    sharpe_ratio { 9.99 }
    total_trades { 1 }
    profitable_trades { 1 }
    results_data { nil }

  end
end
