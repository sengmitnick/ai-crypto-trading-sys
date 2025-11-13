class StrategyExecutorJob < ApplicationJob
  queue_as :default

  def perform(strategy_id: nil)
    strategies = if strategy_id.present?
                   [TradingStrategy.find(strategy_id)]
                 else
                   TradingStrategy.where(status: 'active').includes(:user, :exchange_api_key)
                 end

    strategies.each do |strategy|
      execute_strategy(strategy)
    rescue => e
      Rails.logger.error("Failed to execute strategy #{strategy.id}: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
    end
  end

  private

  def execute_strategy(strategy)
    unless strategy.exchange_api_key.present?
      Rails.logger.warn("Strategy #{strategy.id} has no API key, skipping execution")
      return
    end

    # Use MarketAnalyzerService to analyze market conditions
    market_analysis = MarketAnalyzerService.call(
      symbol: extract_symbol_from_strategy(strategy),
      strategy: strategy,
      exchange_api_key: strategy.exchange_api_key
    )

    return unless market_analysis[:should_trade]

    # Execute trade based on market analysis
    trade_result = TradeExecutorService.call(
      trading_strategy: strategy,
      exchange_api_key: strategy.exchange_api_key,
      order_params: market_analysis[:order_params]
    )

    if trade_result[:success]
      log_execution(strategy, trade_result, 'success')
      strategy.update_last_executed_at!
    else
      log_execution(strategy, trade_result, 'failed')
    end
  end

  def extract_symbol_from_strategy(strategy)
    # Extract trading pair from strategy parameters or use a default
    strategy.parameters&.dig('trading_pair') || 
      strategy.strategy_rules&.match(/([A-Z]{3,}\/[A-Z]{3,})/i)&.captures&.first&.gsub('/', '') ||
      'BTCUSDT'
  end

  def log_execution(strategy, result, status)
    log_message = {
      strategy_id: strategy.id,
      strategy_name: strategy.name,
      status: status,
      mode: result[:mode],
      executed_at: Time.current
    }

    if result[:trade]
      log_message.merge!(
        trade_id: result[:trade].id,
        symbol: result[:trade].symbol,
        side: result[:trade].side,
        price: result[:trade].entry_price,
        quantity: result[:trade].quantity
      )
    end

    log_message[:error] = result[:error] if result[:error]

    Rails.logger.info("Strategy Execution: #{log_message.to_json}")
  end
end
