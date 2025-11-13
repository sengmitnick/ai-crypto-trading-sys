require 'rails_helper'

RSpec.describe AiStrategyGeneratorService, type: :service do
  describe '#call' do
    let(:user) { create(:user) }
    let(:service) { described_class.new(user: user, strategy_params: { risk_profile: 'balanced', trading_pair: 'BTCUSDT' }) }

    it 'can be initialized and called' do
      expect(service).to respond_to(:call)
    end
  end
end
