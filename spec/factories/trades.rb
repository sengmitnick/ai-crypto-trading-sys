FactoryBot.define do
  factory :trade do

    association :user
    association :trading_strategy
    association :exchange_api_key
    symbol { "MyString" }
    side { "MyString" }
    entry_price { 9.99 }
    exit_price { 9.99 }
    quantity { 9.99 }
    profit_loss { 9.99 }
    status { "MyString" }
    opened_at { Time.current }
    closed_at { Time.current }
    notes { "MyText" }

  end
end
