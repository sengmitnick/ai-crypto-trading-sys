class TradingStrategy < ApplicationRecord
  belongs_to :user
  belongs_to :exchange_api_key, optional: true
  has_many :trades, dependent: :destroy
  has_many :positions, dependent: :destroy
  has_many :backtest_results, dependent: :destroy

  validates :name, presence: true, length: { maximum: 255 }
  validates :ai_model, presence: true
  validates :status, inclusion: { in: %w[inactive active paused archived] }
  validates :performance_score, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(status: 'active') }
  scope :by_performance, -> { order(performance_score: :desc) }

  def win_rate
    return 0.0 if total_trades.zero?
    (profitable_trades.to_f / total_trades * 100).round(2)
  end

  def activate!
    update!(status: 'active')
  end

  def deactivate!
    update!(status: 'inactive')
  end

  def update_performance!
    self.total_trades = trades.count
    self.profitable_trades = trades.where('profit_loss > 0').count
    self.performance_score = calculate_performance_score
    save!
  end

  def update_last_executed_at!
    touch(:updated_at)
  end

  private

  def calculate_performance_score
    return 0.0 if total_trades.zero?
    
    total_pnl = trades.sum(:profit_loss)
    avg_pnl = total_pnl / total_trades
    win_rate_factor = win_rate / 100.0
    
    score = (avg_pnl * win_rate_factor * 100).round(2)
    [score, 0.0].max
  end
end
