class TradingStrategiesController < ApplicationController
  before_action :authenticate_user!

  def index
    @trading_strategies = Current.user.trading_strategies.order(created_at: :desc)
  end

  def show
    @trading_strategy = Current.user.trading_strategies.find(params[:id])
  end

  def new
    @trading_strategy = TradingStrategy.new
    @api_keys = Current.user.exchange_api_keys.order(created_at: :desc)
  end

  def create
    strategy_params_hash = {
      trading_pair: params[:trading_pair],
      risk_profile: params[:risk_profile],
      ai_model: params[:ai_model],
      timeframe: params[:timeframe],
      exchange_api_key_id: params[:exchange_api_key_id]
    }

    service = AiStrategyGeneratorService.new(user: Current.user, strategy_params: strategy_params_hash)
    @trading_strategy = service.call

    if @trading_strategy.persisted?
      redirect_to trading_strategy_path(@trading_strategy), notice: t('strategies.form.success_created')
    else
      @api_keys = Current.user.exchange_api_keys.order(created_at: :desc)
      flash[:alert] = t('strategies.form.error_generate')
      render :new
    end
  rescue => e
    @api_keys = Current.user.exchange_api_keys.order(created_at: :desc)
    @trading_strategy ||= TradingStrategy.new
    flash[:alert] = "#{t('strategies.form.error_generate')}: #{e.message}"
    render :new
  end

  def edit
    @trading_strategy = Current.user.trading_strategies.find(params[:id])
  end

  def update
    @trading_strategy = Current.user.trading_strategies.find(params[:id])
    
    if @trading_strategy.update(trading_strategy_params)
      redirect_to trading_strategy_path(@trading_strategy), notice: t('strategies.form.success_updated')
    else
      render :edit
    end
  end

  def destroy
    @trading_strategy = Current.user.trading_strategies.find(params[:id])
    @trading_strategy.destroy
    redirect_to trading_strategies_path, notice: t('strategies.form.success_deleted')
  end

  def activate
    @trading_strategy = Current.user.trading_strategies.find(params[:id])
    @trading_strategy.update!(status: 'active')
    redirect_to trading_strategies_path, notice: t('strategies.flash.activated')
  end

  def pause
    @trading_strategy = Current.user.trading_strategies.find(params[:id])
    @trading_strategy.update!(status: 'inactive')
    redirect_to trading_strategies_path, notice: t('strategies.flash.paused')
  end

  private

  def trading_strategy_params
    params.require(:trading_strategy).permit(:name, :description, :strategy_rules, :status)
  end
end
