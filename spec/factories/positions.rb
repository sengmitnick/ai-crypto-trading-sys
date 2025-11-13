FactoryBot.define do
  factory :position do

    association :user
    association :trading_strategy
    association :exchange_api_key
    symbol { "MyString" }
    side { "MyString" }
    entry_price { 9.99 }
    current_price { 9.99 }
    quantity { 9.99 }
    unrealized_pnl { 9.99 }
    status { "MyString" }
    opened_at { Time.current }

  end
end
