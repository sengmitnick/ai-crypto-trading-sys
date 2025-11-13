# 🚀 CryptoAI Trader - Quick Start Guide

## Prerequisites
- Rails 7.2
- PostgreSQL
- Node.js & npm

## Installation & Setup

### 1. Start the Development Server
```bash
bin/dev
```

This starts:
- Rails server (port 3000)
- CSS compiler (Tailwind)
- JavaScript bundler (esbuild)

### 2. Access the Application
Open your browser: **http://localhost:3000**

### 3. Login with Demo Account
```
Email: demo@cryptoai.com
Password: demo1234
```

---

## 🎯 Key Features Tour

### Dashboard
```
URL: http://localhost:3000/dashboards
```
- View portfolio value
- See active trades count
- Monitor daily P&L
- Check win rate

### Generate Trading Strategy
```
URL: http://localhost:3000/trading_strategies/new
```

Steps:
1. Select trading pair (BTC/USDT, ETH/USDT, BNB/USDT)
2. Choose risk profile (Conservative, Balanced, Aggressive)
3. Pick AI model (Gemini 2.5 Flash recommended)
4. Optional: Set preferred timeframe
5. Click "Generate Strategy"

The AI will analyze market conditions and create a customized strategy!

### Add Exchange API Keys
```
URL: http://localhost:3000/exchange_api_keys/new
```

**Important Notes:**
- Start with **Testnet** for safe testing
- Binance Testnet: https://testnet.binance.vision
- Get testnet API keys (no real money)
- Switch to mainnet only when confident

### View Trading Strategies
```
URL: http://localhost:3000/trading_strategies
```
- See all your strategies
- View performance metrics
- Edit or delete strategies
- Check recent trades

---

## 🔧 Development Commands

### Testing
```bash
# Run all tests
rake test

# Run specific test
bundle exec rspec spec/requests/trading_strategies_spec.rb --format documentation

# Validate Stimulus controllers
bundle exec rspec spec/javascript/simple_stimulus_validator_spec.rb
```

### Database
```bash
# Run migrations
rails db:migrate

# Seed database with demo data
rails db:seed

# Reset database (CAUTION: Deletes all data)
rails db:reset
```

### API Token for curl Testing
```bash
# Generate token for a user
rails dev:token[demo@cryptoai.com]

# Returns token and example curl command
# Token: 1
# curl -H 'Authorization: Bearer 1' http://localhost:3000/endpoint
```

### Quick Restart
```bash
# After config changes or generator runs
touch tmp/restart.txt
```

---

## 📡 API Testing with curl

### Get Dashboard
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/dashboards
```

### List Trading Strategies
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/trading_strategies
```

### View Strategy Details
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/trading_strategies/1
```

### List API Keys
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/exchange_api_keys
```

---

## 🎨 Customization

### Change Application Name
```bash
echo "MyTradingApp" > config/appname.txt
```

### Update Colors
Edit `app/assets/stylesheets/application.css`:
```css
--color-primary: 220 85% 55%;      /* Change primary color */
--color-success: 145 75% 42%;      /* Change success/profit color */
--color-danger: 0 75% 58%;         /* Change danger/loss color */
```

Then rebuild CSS:
```bash
npm run build:css
```

### Configure LLM
Edit `config/application.yml`:
```yaml
LLM_BASE_URL: "https://your-llm-provider.com/v1"
LLM_API_KEY: "your-api-key"
LLM_MODEL: "gemini-2.5-flash"
```

---

## 🐛 Troubleshooting

### CSS Not Loading
```bash
npm run build:css
touch tmp/restart.txt
```

### Database Errors
```bash
rails db:reset
rails db:seed
```

### Port Already in Use
```bash
# Find process using port 3000
lsof -ti:3000

# Kill the process
kill -9 $(lsof -ti:3000)

# Or use different port
bin/rails server -p 3001
```

### Tests Failing
```bash
# Reset test database
RAILS_ENV=test rails db:reset

# Run tests again
rake test
```

---

## 📊 Understanding the System

### Testnet vs Live Trading

| Feature | Testnet | Live Trading |
|---------|---------|--------------|
| Real Money | ❌ No | ✅ Yes |
| API Keys | Testnet keys | Mainnet keys |
| Risk | Zero | High |
| Purpose | Testing | Real trading |
| URL | testnet.binance.vision | api.binance.com |

**Recommendation**: Always test strategies on testnet first!

### Trading Flow
```
1. User generates strategy (AI)
   ↓
2. User adds Binance API key (testnet)
   ↓
3. User activates strategy
   ↓
4. TradeExecutorService executes trades
   ↓
5. Trades recorded in database
   ↓
6. Performance metrics updated
   ↓
7. User views results on dashboard
```

### AI Strategy Generation
```
User inputs (pair, risk, timeframe)
   ↓
AiStrategyGeneratorService
   ↓
LlmService (calls Gemini/GPT/Claude)
   ↓
Parse JSON response
   ↓
Create TradingStrategy record
   ↓
User can view/edit strategy
```

---

## 🔐 Security Best Practices

### ✅ DO
- Use testnet for strategy testing
- Keep API keys encrypted (automatic)
- Use strong passwords
- Test thoroughly before live trading
- Monitor trades regularly

### ❌ DON'T
- Commit API keys to git
- Share your secret API keys
- Start with live trading
- Ignore test failures
- Deploy with failing tests

---

## 🎓 Learning Resources

### Project Structure
```
app/
├── controllers/          # Request handlers
├── models/              # Database models
├── services/            # Business logic
│   ├── binance_trading_service.rb
│   ├── ai_strategy_generator_service.rb
│   └── trade_executor_service.rb
├── views/               # HTML templates
│   ├── dashboards/
│   ├── trading_strategies/
│   └── exchange_api_keys/
└── javascript/          # Stimulus controllers

config/
├── routes.rb            # URL routing
├── application.yml      # Environment variables
└── database.yml         # Database config

db/
├── migrate/             # Database migrations
└── seeds.rb             # Sample data
```

### Key Concepts

**Stimulus**: JavaScript framework for behavior
- Controllers in `app/javascript/controllers/`
- No inline JavaScript allowed
- Data attributes connect HTML to JS

**Turbo Streams**: Server-side rendering
- Partial page updates
- No JSON API needed
- Fast, reactive UI

**ActionCable**: WebSockets for real-time
- Channels in `app/channels/`
- Real-time updates (future feature)

---

## 📞 Common Tasks

### Create New User
```bash
rails runner "User.create!(email: 'user@example.com', password: 'password123', verified: true)"
```

### Generate Auth Token
```bash
rails dev:token[user@example.com]
```

### View Routes
```bash
rails routes | grep trading
```

### Check Database
```bash
rails runner "puts User.count"
rails runner "puts TradingStrategy.count"
rails runner "puts Trade.count"
```

### Clear All Data
```bash
rails db:reset
rails db:seed
```

---

## 🚦 Status Indicators

### Trading Strategy Status
- **inactive**: Strategy not running
- **active**: Currently trading
- **testing**: Backtesting mode

### Trade Status
- **open**: Position currently held
- **closed**: Trade completed

### ExchangeApiKey
- **is_testnet**: true = testnet, false = live
- **is_active**: true = in use, false = disabled

---

## 💡 Pro Tips

1. **Always test on testnet first**
   - Zero risk
   - Real API behavior
   - Validate strategy logic

2. **Monitor performance metrics**
   - Win rate should be > 50%
   - Performance score indicates profitability
   - Review recent trades regularly

3. **Start conservative**
   - Use conservative risk profile first
   - Small position sizes
   - Gradual strategy adjustment

4. **Leverage AI effectively**
   - Try different AI models
   - Experiment with risk profiles
   - Regenerate strategies with new market data

5. **Security first**
   - Use strong passwords
   - Never share API keys
   - Enable 2FA on Binance
   - Review API key permissions

---

## ✨ Next Steps

After getting familiar with the system:

1. ✅ Generate your first AI strategy
2. ✅ Add testnet API keys
3. ✅ Run simulated trades
4. ✅ Monitor performance for 1-2 weeks
5. ✅ Adjust strategy based on results
6. ✅ When confident, switch to live trading
7. ✅ Start with small amounts
8. ✅ Scale gradually

**Remember**: Cryptocurrency trading involves risk. Always trade responsibly!

---

## 📚 Documentation Files

- **PROJECT_SUMMARY.md** - Comprehensive technical overview
- **QUICK_START.md** - This file (quick reference)
- **.clackyrules** - Development guidelines
- **README.md** - Project README

---

## 🎉 You're Ready!

The system is fully operational. Start with:
```bash
bin/dev
```

Then visit: **http://localhost:3000**

Login with: `demo@cryptoai.com` / `demo1234`

Happy Trading! 🚀📈
