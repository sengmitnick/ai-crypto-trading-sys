class TradeExecutorService < ApplicationService
  class ExecutionError < StandardError; end

  def initialize(trading_strategy:, exchange_api_key:, order_params:)
    @trading_strategy = trading_strategy
    @exchange_api_key = exchange_api_key
    @order_params = order_params
    @user = trading_strategy.user
  end

  def call
    validate_execution_conditions!
    
    if @exchange_api_key.is_testnet
      execute_simulated_trade
    else
      execute_live_trade
    end
  end

  private

  def validate_execution_conditions!
    raise ExecutionError, "Strategy is not active" unless @trading_strategy.status == 'active'
    raise ExecutionError, "Missing required order parameters" unless valid_order_params?
  end

  def valid_order_params?
    @order_params[:symbol].present? &&
      @order_params[:side].present? &&
      @order_params[:quantity].present?
  end

  def execute_simulated_trade
    entry_price = @order_params[:price] || fetch_current_price
    
    trade = @user.trades.create!(
      trading_strategy: @trading_strategy,
      exchange_api_key: @exchange_api_key,
      symbol: @order_params[:symbol],
      side: @order_params[:side],
      entry_price: entry_price,
      quantity: @order_params[:quantity],
      status: 'open',
      notes: 'Simulated trade (testnet mode)'
    )

    position = @user.positions.create!(
      trading_strategy: @trading_strategy,
      exchange_api_key: @exchange_api_key,
      symbol: @order_params[:symbol],
      side: @order_params[:side] == 'buy' ? 'long' : 'short',
      entry_price: entry_price,
      current_price: entry_price,
      quantity: @order_params[:quantity],
      unrealized_pnl: 0.0,
      status: 'open'
    )

    { success: true, trade: trade, position: position, mode: 'simulation' }
  end

  def execute_live_trade
    binance_service = BinanceTradingService.new(exchange_api_key: @exchange_api_key)
    
    begin
      order_result = if @order_params[:order_type] == 'limit'
                       binance_service.create_limit_order(
                         symbol: @order_params[:symbol],
                         side: @order_params[:side],
                         quantity: @order_params[:quantity],
                         price: @order_params[:price]
                       )
                     else
                       binance_service.create_market_order(
                         symbol: @order_params[:symbol],
                         side: @order_params[:side],
                         quantity: @order_params[:quantity]
                       )
                     end

      entry_price = order_result[:fills]&.first&.dig('price').to_f || @order_params[:price]

      trade = @user.trades.create!(
        trading_strategy: @trading_strategy,
        exchange_api_key: @exchange_api_key,
        symbol: order_result[:symbol],
        side: order_result[:side].downcase,
        entry_price: entry_price,
        quantity: order_result[:executed_qty],
        status: order_result[:status] == 'FILLED' ? 'open' : 'pending',
        notes: "Binance Order ID: #{order_result[:order_id]}"
      )

      position = @user.positions.create!(
        trading_strategy: @trading_strategy,
        exchange_api_key: @exchange_api_key,
        symbol: order_result[:symbol],
        side: order_result[:side].downcase == 'buy' ? 'long' : 'short',
        entry_price: entry_price,
        current_price: entry_price,
        quantity: order_result[:executed_qty],
        unrealized_pnl: 0.0,
        status: 'open'
      )

      { success: true, trade: trade, position: position, mode: 'live', order: order_result }
    rescue => e
      Rails.logger.error("Trade execution failed: #{e.message}")
      { success: false, error: e.message }
    end
  end

  def fetch_current_price
    binance_service = BinanceTradingService.new(exchange_api_key: @exchange_api_key)
    binance_service.get_price(@order_params[:symbol])
  rescue => e
    Rails.logger.warn("Failed to fetch price, using default: #{e.message}")
    50000.0
  end
end
