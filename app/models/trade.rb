class Trade < ApplicationRecord
  belongs_to :user
  belongs_to :trading_strategy
  belongs_to :exchange_api_key

  validates :symbol, presence: true
  validates :side, presence: true, inclusion: { in: %w[buy sell long short] }
  validates :entry_price, numericality: { greater_than: 0 }
  validates :quantity, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[open closed cancelled] }

  scope :open_trades, -> { where(status: 'open') }
  scope :closed_trades, -> { where(status: 'closed') }
  scope :profitable, -> { where('profit_loss > 0') }
  scope :recent, -> { order(opened_at: :desc) }

  before_create :set_opened_at

  def close!(exit_price)
    self.exit_price = exit_price
    self.profit_loss = calculate_profit_loss(exit_price)
    self.status = 'closed'
    self.closed_at = Time.current
    save!
    
    trading_strategy.update_performance!
  end

  def profit_loss_percentage
    return 0.0 if entry_price.zero?
    ((profit_loss / (entry_price * quantity)) * 100).round(2)
  end

  def duration
    return nil if opened_at.nil?
    end_time = closed_at || Time.current
    ((end_time - opened_at) / 1.hour).round(2)
  end

  def profitable?
    profit_loss.to_f > 0
  end

  private

  def set_opened_at
    self.opened_at ||= Time.current
  end

  def calculate_profit_loss(exit_price)
    case side
    when 'buy', 'long'
      (exit_price - entry_price) * quantity
    when 'sell', 'short'
      (entry_price - exit_price) * quantity
    else
      0.0
    end
  end
end
