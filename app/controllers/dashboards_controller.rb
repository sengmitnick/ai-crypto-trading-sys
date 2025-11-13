class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def index
    @portfolio_value = calculate_portfolio_value
    @daily_pnl = calculate_daily_pnl
    @active_trades_count = Current.user.trades.open_trades.count
    @win_rate = calculate_win_rate
    
    @active_strategies = Current.user.trading_strategies.active.limit(5)
    @recent_trades = Current.user.trades.recent.limit(10)
    @open_positions = Current.user.positions.open_positions.limit(10)
    @api_keys = Current.user.exchange_api_keys.limit(5)
  end

  private

  def calculate_portfolio_value
    total = 0.0
    Current.user.positions.open_positions.each do |position|
      total += position.entry_price * position.quantity + position.unrealized_pnl
    end
    total.round(2)
  end

  def calculate_daily_pnl
    today_trades = Current.user.trades.where('closed_at >= ?', 24.hours.ago)
    today_trades.sum(:profit_loss).round(2)
  end

  def calculate_win_rate
    total = Current.user.trades.closed_trades.count
    return 0.0 if total.zero?
    
    profitable = Current.user.trades.profitable.count
    ((profitable.to_f / total) * 100).round(2)
  end
end
