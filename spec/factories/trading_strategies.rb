FactoryBot.define do
  factory :trading_strategy do
    association :user
    name { "Test Strategy" }
    description { "A test trading strategy" }
    ai_model { "gemini-2.5-flash" }
    strategy_rules { "Entry: RSI < 30, Exit: RSI > 70" }
    parameters { { rsi_period: 14 } }
    status { "inactive" }
    performance_score { 75.5 }
    total_trades { 10 }
    profitable_trades { 7 }
  end
end
