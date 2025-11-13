# Seed data for CryptoAI Trader development
# This file should contain all the record creation needed to seed the database with default values

puts "🌱 Starting seed process..."

# Create a demo user
demo_user = User.find_or_create_by!(email: 'demo@cryptoai.com') do |user|
  user.password = 'demo1234'
  user.verified = true
  user.name = 'Demo User'
end

puts "✅ Created demo user: #{demo_user.email}"

# Create sample trading strategies
strategies = [
  {
    name: 'Conservative BTC/USDT Strategy',
    description: 'Low-risk strategy for BTC/USDT with focus on capital preservation. Uses RSI and moving averages for entry/exit signals.',
    ai_model: 'gemini-2.5-flash',
    strategy_rules: 'Entry: RSI < 30, Exit: RSI > 70, Stop Loss: 2%, Take Profit: 5%',
    parameters: { rsi_period: 14, stop_loss_pct: 2.0, take_profit_pct: 5.0 },
    status: 'active'
  },
  {
    name: 'Aggressive ETH/USDT Momentum',
    description: 'High-risk momentum strategy for ETH/USDT. Capitalizes on strong price movements.',
    ai_model: 'gemini-2.5-flash',
    strategy_rules: 'Entry: Price breaks 20-day high, Exit: Price breaks 10-day low, Stop Loss: 5%',
    parameters: { breakout_period: 20, exit_period: 10, stop_loss_pct: 5.0 },
    status: 'inactive'
  }
]

strategies.each do |strategy_data|
  strategy = demo_user.trading_strategies.find_or_create_by!(name: strategy_data[:name]) do |s|
    s.description = strategy_data[:description]
    s.ai_model = strategy_data[:ai_model]
    s.strategy_rules = strategy_data[:strategy_rules]
    s.parameters = strategy_data[:parameters]
    s.status = strategy_data[:status]
    s.performance_score = rand(50.0..95.0).round(2)
    s.total_trades = rand(10..100)
    s.profitable_trades = (s.total_trades * rand(0.6..0.8)).to_i
  end
  puts "✅ Created trading strategy: #{strategy.name}"
end

# Create a sample testnet API key
api_key = demo_user.exchange_api_keys.find_or_create_by!(exchange_name: 'binance', is_testnet: true) do |key|
  key.api_key = 'demo_testnet_api_key_12345'
  key.api_secret = 'demo_testnet_secret_67890'
end

puts "✅ Created testnet API key for #{api_key.exchange_name}"

# Create sample trades
if demo_user.trading_strategies.any? && demo_user.exchange_api_keys.any?
  strategy = demo_user.trading_strategies.first
  api_key = demo_user.exchange_api_keys.first
  
  5.times do |i|
    trade = demo_user.trades.find_or_create_by!(
      trading_strategy: strategy,
      exchange_api_key: api_key,
      symbol: 'BTCUSDT',
      side: ['buy', 'sell'].sample,
      entry_price: rand(45000.0..55000.0).round(2),
      quantity: rand(0.01..0.1).round(4),
      status: 'closed',
      opened_at: i.days.ago
    ) do |t|
      t.exit_price = t.entry_price * (1 + rand(-0.05..0.10))
      t.profit_loss = (t.exit_price - t.entry_price) * t.quantity
      t.closed_at = (i.days.ago + rand(1..12).hours)
      t.notes = 'Simulated trade from seed data'
    end
    puts "✅ Created sample trade: #{trade.symbol} #{trade.side}"
  end
  
  strategy.update_performance!
end

puts "\n🎉 Seed process completed successfully!"
puts "👤 Demo user credentials:"
puts "   Email: demo@cryptoai.com"
puts "   Password: demo1234"
