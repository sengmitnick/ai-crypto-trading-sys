class ExchangeApiKeysController < ApplicationController
  before_action :authenticate_user!
  before_action :set_api_key, only: [:show, :edit, :update, :destroy]

  def index
    @api_keys = Current.user.exchange_api_keys.order(created_at: :desc)
  end

  def show
  end

  def new
    @api_key = ExchangeApiKey.new
  end

  def create
    @api_key = Current.user.exchange_api_keys.build(api_key_params)
    
    if @api_key.save
      redirect_to exchange_api_keys_path, notice: t('api_keys.flash.created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @api_key.update(api_key_update_params)
      redirect_to exchange_api_keys_path, notice: t('api_keys.flash.updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @api_key.destroy
    redirect_to exchange_api_keys_path, notice: t('api_keys.flash.deleted'), status: :see_other
  end

  private

  def set_api_key
    @api_key = Current.user.exchange_api_keys.find(params[:id])
  end

  def api_key_params
    params.require(:exchange_api_key).permit(:exchange_name, :api_key, :api_secret, :is_testnet)
  end
end
