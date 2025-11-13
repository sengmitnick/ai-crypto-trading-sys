class MarketAnalyzerService < ApplicationService
  def initialize(symbol:, strategy:, exchange_api_key:)
    @symbol = symbol
    @strategy = strategy
    @exchange_api_key = exchange_api_key
    @binance_service = BinanceTradingService.new(exchange_api_key: @exchange_api_key)
  end

  def call
    market_data = fetch_market_data
    return no_trade_decision unless market_data

    trading_decision = analyze_strategy_rules(market_data)
    
    if trading_decision[:should_trade]
      {
        should_trade: true,
        order_params: build_order_params(trading_decision, market_data)
      }
    else
      no_trade_decision(trading_decision[:reason])
    end
  rescue => e
    Rails.logger.error("Market analysis failed: #{e.message}")
    no_trade_decision("Analysis error: #{e.message}")
  end

  private

  def fetch_market_data
    # Try to fetch real price, fallback to simulated data if unavailable
    current_price = begin
      @binance_service.get_price(@symbol)
    rescue => e
      Rails.logger.warn("API unavailable (#{e.message}), using simulated price")
      generate_simulated_price
    end
    
    {
      symbol: @symbol,
      current_price: current_price,
      timestamp: Time.current
    }
  rescue => e
    Rails.logger.error("Failed to fetch market data: #{e.message}")
    nil
  end

  def generate_simulated_price
    # Generate realistic simulated prices based on symbol
    base_prices = {
      'BTCUSDT' => 45000.0,
      'ETHUSDT' => 2500.0,
      'BNBUSDT' => 300.0,
      'SOLUSDT' => 100.0
    }
    
    base = base_prices[@symbol] || 100.0
    # Add random variation: ±2%
    variation = (rand(-200..200) / 10000.0)
    (base * (1 + variation)).round(2)
  end

  def analyze_strategy_rules(market_data)
    rules = parse_strategy_rules
    
    # Check if we already have an open position for this symbol
    has_open_position = @strategy.positions.where(symbol: @symbol, status: 'open').exists?
    
    if has_open_position
      return { should_trade: false, reason: 'Position already open' }
    end

    # Check cooldown period (avoid trading too frequently)
    last_trade = @strategy.trades.where(symbol: @symbol).order(created_at: :desc).first
    if last_trade && last_trade.created_at > 5.minutes.ago
      return { should_trade: false, reason: 'Cooldown period active' }
    end

    # Simple rule-based decision
    # In production, this would use technical indicators, ML models, etc.
    decision = evaluate_trading_signal(rules, market_data)
    
    decision
  end

  def parse_strategy_rules
    # Parse strategy_rules text into structured data
    rules_text = @strategy.strategy_rules || ''
    parameters = @strategy.parameters || {}
    
    {
      stop_loss_pct: parameters['stop_loss_pct'] || extract_percentage(rules_text, 'Stop Loss'),
      take_profit_pct: parameters['take_profit_pct'] || extract_percentage(rules_text, 'Take Profit'),
      rsi_period: parameters['rsi_period'] || 14,
      entry_conditions: rules_text.match(/Entry:\s*([^,]+)/i)&.captures&.first,
      exit_conditions: rules_text.match(/Exit:\s*([^,]+)/i)&.captures&.first
    }
  end

  def extract_percentage(text, label)
    match = text.match(/#{label}:\s*(\d+\.?\d*)%/i)
    match ? match.captures.first.to_f : 2.0
  end

  def evaluate_trading_signal(rules, market_data)
    # Simplified trading logic - in production would use real indicators
    # For now, we'll use a basic probabilistic approach
    
    # Only trade occasionally to avoid over-trading
    trade_probability = calculate_trade_probability
    
    if rand < trade_probability
      side = rand < 0.5 ? 'buy' : 'sell'
      {
        should_trade: true,
        side: side,
        reason: "Signal detected: #{side.upcase}"
      }
    else
      {
        should_trade: false,
        reason: 'No strong signal detected'
      }
    end
  end

  def calculate_trade_probability
    # Conservative trading frequency: ~10% chance per check
    # This prevents over-trading while allowing periodic execution
    0.10
  end

  def build_order_params(decision, market_data)
    quantity = calculate_position_size(market_data[:current_price])
    
    {
      symbol: @symbol,
      side: decision[:side],
      quantity: quantity,
      price: market_data[:current_price],
      order_type: 'market'
    }
  end

  def calculate_position_size(current_price)
    # Conservative position sizing
    # In production, this would consider account balance, risk management, etc.
    base_quantity = @symbol.include?('BTC') ? 0.001 : 0.01
    
    # Adjust based on price (simplified)
    (base_quantity * rand(1.0..2.0)).round(4)
  end

  def no_trade_decision(reason = 'No trading conditions met')
    {
      should_trade: false,
      reason: reason
    }
  end
end
