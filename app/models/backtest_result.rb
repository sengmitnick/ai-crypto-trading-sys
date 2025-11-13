class BacktestResult < ApplicationRecord
  belongs_to :trading_strategy

  validates :symbol, presence: true
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :initial_capital, numericality: { greater_than: 0 }
  
  validate :end_date_after_start_date

  scope :recent, -> { order(created_at: :desc) }
  scope :by_symbol, ->(symbol) { where(symbol: symbol) }

  def calculate_metrics!
    self.total_return = ((final_capital - initial_capital) / initial_capital * 100).round(2)
    self.win_rate = total_trades.zero? ? 0.0 : (profitable_trades.to_f / total_trades * 100).round(2)
    save!
  end

  def return_percentage
    return 0.0 if initial_capital.zero?
    ((final_capital - initial_capital) / initial_capital * 100).round(2)
  end

  def is_profitable?
    final_capital > initial_capital
  end

  def loss_rate
    100.0 - win_rate
  end

  def average_profit_per_trade
    return 0.0 if total_trades.zero?
    ((final_capital - initial_capital) / total_trades).round(2)
  end

  def duration_days
    return 0 if start_date.nil? || end_date.nil?
    ((end_date - start_date) / 1.day).to_i
  end

  private

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?
    
    if end_date < start_date
      errors.add(:end_date, "must be after the start date")
    end
  end
end
