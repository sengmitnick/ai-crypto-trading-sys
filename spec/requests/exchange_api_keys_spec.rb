require 'rails_helper'

RSpec.describe "Exchange api keys", type: :request do

  let(:user) { create(:user) }
  before { sign_in_as(user) }

  describe "GET /exchange_api_keys" do
    it "returns http success" do
      get exchange_api_keys_path
      expect(response).to be_success_with_view_check('index')
    end
  end


  describe "GET /exchange_api_keys/new" do
    it "returns http success" do
      get new_exchange_api_key_path
      expect(response).to be_success_with_view_check('new')
    end
  end
  
end
