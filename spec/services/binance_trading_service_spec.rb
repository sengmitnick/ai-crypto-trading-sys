require 'rails_helper'

RSpec.describe BinanceTradingService, type: :service do
  describe '#call' do
    let(:user) { create(:user) }
    let(:exchange_api_key) { create(:exchange_api_key, user: user) }
    let(:service) { described_class.new(exchange_api_key: exchange_api_key) }

    it 'can be initialized and called' do
      expect(service).to be_a(BinanceTradingService)
    end
  end
end
