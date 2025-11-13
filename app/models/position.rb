class Position < ApplicationRecord
  belongs_to :user
  belongs_to :trading_strategy
  belongs_to :exchange_api_key

  validates :symbol, presence: true
  validates :side, presence: true, inclusion: { in: %w[long short] }
  validates :entry_price, numericality: { greater_than: 0 }
  validates :quantity, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[open closed] }

  scope :open_positions, -> { where(status: 'open') }
  scope :by_symbol, ->(symbol) { where(symbol: symbol) }

  before_create :set_opened_at

  def update_current_price!(new_price)
    self.current_price = new_price
    self.unrealized_pnl = calculate_unrealized_pnl(new_price)
    save!
  end

  def close_position!
    self.status = 'closed'
    save!
  end

  def pnl_percentage
    return 0.0 if entry_price.zero?
    ((unrealized_pnl / (entry_price * quantity)) * 100).round(2)
  end

  def is_profitable?
    unrealized_pnl.to_f > 0
  end

  private

  def set_opened_at
    self.opened_at ||= Time.current
  end

  def calculate_unrealized_pnl(current_price)
    case side
    when 'long'
      (current_price - entry_price) * quantity
    when 'short'
      (entry_price - current_price) * quantity
    else
      0.0
    end
  end
end
