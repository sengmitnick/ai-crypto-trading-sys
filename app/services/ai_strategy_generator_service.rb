class AiStrategyGeneratorService < ApplicationService
  def initialize(user:, strategy_params: {})
    @user = user
    @strategy_params = strategy_params
    @risk_profile = strategy_params[:risk_profile] || 'balanced'
    @trading_pair = strategy_params[:trading_pair] || 'BTC/USDT'
    @ai_model = strategy_params[:ai_model] || ENV.fetch('LLM_MODEL', 'gemini-2.5-flash')
  end

  def call
    system_prompt = build_system_prompt
    user_prompt = build_user_prompt

    strategy_text = LlmService.new(
      prompt: user_prompt,
      system: system_prompt,
      model: @ai_model
    ).call_blocking

    parse_strategy(strategy_text)
  end

  private

  def build_system_prompt
    <<~SYSTEM
      You are an expert cryptocurrency trading strategy advisor.
      Your role is to generate detailed, actionable trading strategies based on user requirements.
      
      Output your strategy in the following JSON format:
      {
        "name": "Strategy Name",
        "description": "Detailed description of the strategy",
        "risk_level": "low|medium|high",
        "timeframe": "1m|5m|15m|1h|4h|1d",
        "rules": {
          "entry": ["List of entry conditions"],
          "exit": ["List of exit conditions"],
          "stop_loss": "Stop loss rule",
          "take_profit": "Take profit rule"
        },
        "indicators": ["List of technical indicators to use"],
        "position_sizing": "Position sizing rule",
        "max_positions": 3,
        "parameters": {
          "rsi_oversold": 30,
          "rsi_overbought": 70
        }
      }
      
      Keep strategies practical and executable. Focus on risk management.
    SYSTEM
  end

  def build_user_prompt
    <<~PROMPT
      Generate a cryptocurrency trading strategy with these requirements:
      
      - Trading Pair: #{@trading_pair}
      - Risk Profile: #{@risk_profile}
      - Investment Style: #{investment_style_description}
      
      Additional preferences:
      #{additional_preferences}
      
      Create a comprehensive strategy that includes:
      1. Clear entry and exit rules
      2. Risk management (stop loss, take profit)
      3. Position sizing guidelines
      4. Technical indicators to monitor
      5. Recommended parameters
      
      Make it suitable for automated execution via API.
    PROMPT
  end

  def investment_style_description
    case @risk_profile
    when 'conservative'
      'Conservative: Focus on capital preservation, low drawdown, steady returns'
    when 'balanced'
      'Balanced: Mix of growth and stability, moderate risk tolerance'
    when 'aggressive'
      'Aggressive: Maximum profit potential, willing to accept higher volatility'
    else
      'Balanced approach with moderate risk'
    end
  end

  def additional_preferences
    prefs = []
    prefs << "- Preferred timeframe: #{@strategy_params[:timeframe]}" if @strategy_params[:timeframe]
    prefs << "- Maximum drawdown limit: #{@strategy_params[:max_drawdown]}%" if @strategy_params[:max_drawdown]
    prefs << "- Preferred indicators: #{@strategy_params[:indicators].join(', ')}" if @strategy_params[:indicators]
    prefs.any? ? prefs.join("\n") : "- Use best practices for this risk profile"
  end

  def parse_strategy(strategy_text)
    json_match = strategy_text.match(/\{[\s\S]*\}/)
    
    if json_match
      strategy_data = JSON.parse(json_match[0])
    else
      strategy_data = {
        'name' => 'AI Generated Strategy',
        'description' => strategy_text,
        'risk_level' => @risk_profile,
        'rules' => {},
        'indicators' => [],
        'parameters' => {}
      }
    end

    parameters = (strategy_data['parameters'] || {}).merge('trading_pair' => @trading_pair.gsub('/', ''))
    
    TradingStrategy.create!(
      user: @user,
      name: strategy_data['name'],
      description: strategy_data['description'],
      ai_model: @ai_model,
      strategy_rules: format_rules(strategy_data['rules']),
      parameters: parameters,
      status: 'inactive',
      exchange_api_key_id: @strategy_params[:exchange_api_key_id]
    )
  rescue JSON::ParserError => e
    Rails.logger.error("Failed to parse strategy JSON: #{e.message}")
    
    TradingStrategy.create!(
      user: @user,
      name: "AI Strategy for #{@trading_pair}",
      description: strategy_text,
      ai_model: @ai_model,
      strategy_rules: strategy_text,
      parameters: { risk_profile: @risk_profile, trading_pair: @trading_pair },
      status: 'inactive',
      exchange_api_key_id: @strategy_params[:exchange_api_key_id]
    )
  end

  def format_rules(rules)
    return '' if rules.blank?
    
    formatted = []
    formatted << "Entry Conditions:\n#{Array(rules['entry']).map { |r| "- #{r}" }.join("\n")}" if rules['entry']
    formatted << "\nExit Conditions:\n#{Array(rules['exit']).map { |r| "- #{r}" }.join("\n")}" if rules['exit']
    formatted << "\nStop Loss: #{rules['stop_loss']}" if rules['stop_loss']
    formatted << "\nTake Profit: #{rules['take_profit']}" if rules['take_profit']
    
    formatted.join("\n")
  end
end
