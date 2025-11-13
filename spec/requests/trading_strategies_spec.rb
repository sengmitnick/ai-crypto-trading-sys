require 'rails_helper'

RSpec.describe "Trading strategies", type: :request do

  let(:user) { create(:user) }
  before { sign_in_as(user) }

  describe "GET /trading_strategies" do
    it "returns http success" do
      get trading_strategies_path
      expect(response).to be_success_with_view_check('index')
    end
  end

  describe "GET /trading_strategies/:id" do
    let(:trading_strategy_record) { create(:trading_strategy, user: user) }


    it "returns http success" do
      get trading_strategy_path(trading_strategy_record)
      expect(response).to be_success_with_view_check('show')
    end
  end

  describe "GET /trading_strategies/new" do
    it "returns http success" do
      get new_trading_strategy_path
      expect(response).to be_success_with_view_check('new')
    end
  end
  
  describe "GET /trading_strategies/:id/edit" do
    let(:trading_strategy_record) { create(:trading_strategy, user: user) }


    it "returns http success" do
      get edit_trading_strategy_path(trading_strategy_record)
      expect(response).to be_success_with_view_check('edit')
    end
  end
end
