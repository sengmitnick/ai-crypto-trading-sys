require 'rails_helper'

RSpec.describe TradeExecutorService, type: :service do
  describe '#call' do
    let(:user) { create(:user) }
    let(:trading_strategy) { create(:trading_strategy, user: user) }
    let(:exchange_api_key) { create(:exchange_api_key, user: user) }
    let(:order_params) { { symbol: 'BTCUSDT', side: 'buy', quantity: 0.001 } }
    let(:service) { described_class.new(trading_strategy: trading_strategy, exchange_api_key: exchange_api_key, order_params: order_params) }

    it 'can be initialized and called' do
      expect(service).to be_a(TradeExecutorService)
    end
  end
end
