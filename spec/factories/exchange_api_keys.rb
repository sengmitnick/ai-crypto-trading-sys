FactoryBot.define do
  factory :exchange_api_key do
    association :user
    exchange_name { "binance" }
    api_key { "test_api_key_123456" }
    api_secret { "test_api_secret_789012" }
    is_testnet { true }
    last_used_at { Time.current }
  end
end
