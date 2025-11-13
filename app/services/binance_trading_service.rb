class BinanceTradingService < ApplicationService
  class BinanceError < StandardError; end
  class InvalidCredentialsError < BinanceError; end
  class InsufficientBalanceError < BinanceError; end
  class OrderFailedError < BinanceError; end

  TESTNET_BASE_URL = 'https://testnet.binance.vision/api/v3'
  MAINNET_BASE_URL = 'https://api.binance.com/api/v3'

  def initialize(exchange_api_key:)
    @exchange_api_key = exchange_api_key
    @api_key = exchange_api_key.decrypt_api_key
    @api_secret = exchange_api_key.decrypt_api_secret
    @base_url = exchange_api_key.is_testnet ? TESTNET_BASE_URL : MAINNET_BASE_URL
  end

  def call
    raise BinanceError, "Service requires specific method call (test_connection, get_balance, create_order, etc.)"
  end

  def test_connection
    response = make_request('/account', signed: true)
    exchange_api_key.update_last_used!
    { success: true, account_type: response['accountType'] }
  rescue => e
    { success: false, error: e.message }
  end

  def get_balance(asset = nil)
    response = make_request('/account', signed: true)
    balances = response['balances'].select { |b| b['free'].to_f > 0 || b['locked'].to_f > 0 }
    
    return balances unless asset
    balances.find { |b| b['asset'] == asset.upcase }
  end

  def get_price(symbol)
    response = make_request('/ticker/price', params: { symbol: symbol.upcase })
    response['price'].to_f
  end

  def get_ticker(symbol)
    response = make_request('/ticker/24hr', params: { symbol: symbol.upcase })
    {
      symbol: response['symbol'],
      price: response['lastPrice'].to_f,
      price_change: response['priceChange'].to_f,
      price_change_percent: response['priceChangePercent'].to_f,
      high: response['highPrice'].to_f,
      low: response['lowPrice'].to_f,
      volume: response['volume'].to_f
    }
  end

  def create_market_order(symbol:, side:, quantity:)
    params = {
      symbol: symbol.upcase,
      side: side.upcase,
      type: 'MARKET',
      quantity: quantity,
      timestamp: timestamp
    }

    response = make_request('/order', method: :post, params: params, signed: true)
    exchange_api_key.update_last_used!
    
    {
      order_id: response['orderId'],
      symbol: response['symbol'],
      side: response['side'],
      status: response['status'],
      executed_qty: response['executedQty'].to_f,
      cumulative_quote_qty: response['cummulativeQuoteQty'].to_f,
      fills: response['fills']
    }
  rescue => e
    raise OrderFailedError, "Order creation failed: #{e.message}"
  end

  def create_limit_order(symbol:, side:, quantity:, price:)
    params = {
      symbol: symbol.upcase,
      side: side.upcase,
      type: 'LIMIT',
      timeInForce: 'GTC',
      quantity: quantity,
      price: price,
      timestamp: timestamp
    }

    response = make_request('/order', method: :post, params: params, signed: true)
    exchange_api_key.update_last_used!
    
    {
      order_id: response['orderId'],
      symbol: response['symbol'],
      side: response['side'],
      price: response['price'].to_f,
      status: response['status']
    }
  rescue => e
    raise OrderFailedError, "Limit order creation failed: #{e.message}"
  end

  def cancel_order(symbol:, order_id:)
    params = {
      symbol: symbol.upcase,
      orderId: order_id,
      timestamp: timestamp
    }

    response = make_request('/order', method: :delete, params: params, signed: true)
    { success: true, order_id: response['orderId'] }
  rescue => e
    { success: false, error: e.message }
  end

  def get_order_status(symbol:, order_id:)
    params = {
      symbol: symbol.upcase,
      orderId: order_id,
      timestamp: timestamp
    }

    response = make_request('/order', params: params, signed: true)
    {
      order_id: response['orderId'],
      status: response['status'],
      executed_qty: response['executedQty'].to_f,
      price: response['price'].to_f
    }
  end

  def get_open_orders(symbol = nil)
    params = { timestamp: timestamp }
    params[:symbol] = symbol.upcase if symbol

    make_request('/openOrders', params: params, signed: true)
  end

  def get_recent_trades(symbol, limit: 100)
    params = { symbol: symbol.upcase, limit: limit }
    make_request('/trades', params: params)
  end

  private

  attr_reader :exchange_api_key, :api_key, :api_secret, :base_url

  def make_request(endpoint, method: :get, params: {}, signed: false)
    uri = URI("#{base_url}#{endpoint}")
    
    if signed
      params = params.merge(timestamp: timestamp)
      signature = generate_signature(params)
      params[:signature] = signature
    end

    if method == :get || method == :delete
      uri.query = URI.encode_www_form(params) if params.any?
    end

    request = case method
              when :post
                Net::HTTP::Post.new(uri)
              when :delete
                Net::HTTP::Delete.new(uri)
              else
                Net::HTTP::Get.new(uri)
              end

    request['X-MBX-APIKEY'] = api_key
    request['Content-Type'] = 'application/json'

    if method == :post
      request.body = params.to_json
    end

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    handle_response(response)
  end

  def handle_response(response)
    case response.code.to_i
    when 200, 201
      JSON.parse(response.body)
    when 400
      error = JSON.parse(response.body)
      raise BinanceError, "Bad Request: #{error['msg']}"
    when 401
      raise InvalidCredentialsError, "Invalid API key or signature"
    when 403
      raise BinanceError, "Access forbidden"
    when 429
      raise BinanceError, "Rate limit exceeded"
    else
      raise BinanceError, "HTTP #{response.code}: #{response.body}"
    end
  rescue JSON::ParserError
    raise BinanceError, "Invalid JSON response: #{response.body}"
  end

  def timestamp
    (Time.now.to_f * 1000).to_i
  end

  def generate_signature(params)
    query_string = URI.encode_www_form(params.sort)
    OpenSSL::HMAC.hexdigest('SHA256', api_secret, query_string)
  end
end
