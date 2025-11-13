ni# 🤖 CryptoAI Trader

An AI-powered cryptocurrency trading platform that leverages Large Language Models (LLMs) to automatically generate and execute trading strategies.

> **Live Demo**: `demo@cryptoai.com` / `demo1234`

---

## 🌟 Features

### ✅ Core Capabilities
- **AI Strategy Generation** - Select LLM models (Gemini, GPT-4, Claude) to auto-generate trading strategies
- **Dual Trading Modes** - Safe testnet simulation + live mainnet trading
- **Binance Integration** - Complete API integration with encrypted key storage
- **Real-time Dashboard** - Portfolio tracking, P&L monitoring, performance metrics
- **Strategy Management** - View, edit, and customize AI-generated strategies
- **Secure Authentication** - User accounts with session-based auth

### 🔐 Security
- AES-256-CBC encryption for API keys
- Bcrypt password hashing
- CSRF protection enabled
- Bearer token API authentication

---

## 🚀 Quick Start

### Prerequisites
- Ruby 3.3.5
- Rails 7.2
- PostgreSQL
- Node.js 18+ & npm

### Installation

1. **Install dependencies**
   ```bash
   ./bin/setup
   ```

2. **Start the server**
   ```bash
   bin/dev
   ```

3. **Access the application**
   - Web: http://localhost:3000
   - Admin: http://localhost:3000/admin

4. **Login with demo account**
   ```
   Email: demo@cryptoai.com
   Password: demo1234
   ```

---

## 📖 Documentation

| Document | Description |
|----------|-------------|
| [QUICK_START.md](QUICK_START.md) | Quick reference guide and common tasks |
| [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) | Complete technical documentation |
| [.clackyrules](.clackyrules) | Development guidelines and architecture rules |

---

## 🏗️ Tech Stack

### Backend
- **Ruby on Rails 7.2** - Web framework
- **PostgreSQL** - Database
- **Puma** - Web server
- **ActionCable** - WebSocket support (solid_queue)

### Frontend
- **Tailwind CSS 3** - Styling with custom design system
- **Stimulus** - JavaScript framework
- **Turbo** - Server-side rendering (Streams only, no Frames)
- **esbuild** - JavaScript bundler

### AI & Services
- **LLM Integration** - Gemini 2.5 Flash (default), GPT-4, Claude 3
- **Binance API** - Cryptocurrency exchange integration
- **Figaro** - Environment variable management

### Testing & Tools
- **RSpec** - Testing framework
- **FriendlyId** - SEO-friendly URLs
- **Kaminari** - Pagination

---

## 📂 Project Structure

```
app/
├── controllers/
│   ├── dashboards_controller.rb      # Portfolio dashboard
│   ├── trading_strategies_controller.rb
│   └── exchange_api_keys_controller.rb
├── models/
│   ├── user.rb
│   ├── trading_strategy.rb           # AI-generated strategies
│   ├── exchange_api_key.rb           # Encrypted API credentials
│   ├── trade.rb                       # Trade records
│   └── position.rb                    # Open positions
├── services/
│   ├── binance_trading_service.rb    # Binance API integration
│   ├── ai_strategy_generator_service.rb  # LLM strategy generation
│   └── trade_executor_service.rb     # Trade execution engine
└── views/
    ├── dashboards/
    ├── trading_strategies/
    └── exchange_api_keys/
```

---

## 🔧 Configuration

### Environment Variables
Edit `config/application.yml`:
```yaml
# LLM Configuration
LLM_BASE_URL: "https://generativelanguage.googleapis.com/v1beta"
LLM_API_KEY: "your-api-key"
LLM_MODEL: "gemini-2.5-flash"

# Database
DATABASE_URL: "postgresql://postgres:postgres@localhost/cryptoai_trader_development"
```

### Application Name
```bash
echo "CryptoAI Trader" > config/appname.txt
```

---

## 🧪 Testing

### Run All Tests
```bash
rake test
```

### Run Specific Tests
```bash
bundle exec rspec spec/requests/trading_strategies_spec.rb --format documentation
```

### Current Status
✅ **All tests passing** (37 examples, 0 failures)

---

## 📊 Key Features Details

### 1. AI Strategy Generation
Users select:
- Trading pair (BTC/USDT, ETH/USDT, BNB/USDT)
- Risk profile (Conservative, Balanced, Aggressive)
- AI model (Gemini, GPT-4, Claude)
- Optional timeframe

AI analyzes and generates:
- Entry/exit conditions
- Risk management rules
- Position sizing guidelines
- Trading parameters

### 2. Testnet vs Live Trading

| Mode | Description | Risk | API Keys |
|------|-------------|------|----------|
| **Testnet** (Default) | Simulation trading | Zero | Testnet keys |
| **Live** | Real trading | High | Mainnet keys |

**Recommendation**: Always test strategies on testnet first!

### 3. Exchange Integration

**Currently Supported:**
- ✅ Binance (testnet & mainnet)

**Easily Extensible:**
- Service-oriented architecture
- Unified exchange interface pattern
- Simple to add Coinbase, Kraken, etc.

---

## 🎯 User Journey

1. **Sign Up** → Create account
2. **Generate Strategy** → AI creates trading plan
3. **Add API Keys** → Connect Binance (testnet)
4. **Test Strategy** → Simulate trades
5. **Monitor Performance** → Track results
6. **Go Live** → Switch to mainnet (when ready)

---

## 🛠️ Development

### Start Development Server
```bash
bin/dev
```

This starts:
- Rails server (port 3000)
- Tailwind CSS watcher
- esbuild JavaScript bundler

### Database Operations
```bash
# Run migrations
rails db:migrate

# Load seed data (demo user + sample strategies)
rails db:seed

# Reset database (CAUTION: deletes all data)
rails db:reset
```

### Generate Auth Token (for API testing)
```bash
rails dev:token[demo@cryptoai.com]
# Output: Token: 1
# curl -H 'Authorization: Bearer 1' http://localhost:3000/dashboards
```

### Quick Restart
```bash
touch tmp/restart.txt
```

---

## 📡 API Examples

### Get Dashboard
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/dashboards
```

### List Strategies
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/trading_strategies
```

### Strategy Details
```bash
curl -H 'Authorization: Bearer 1' http://localhost:3000/trading_strategies/1
```

---

## 🔒 Admin Dashboard

**Access**: http://localhost:3000/admin

**Default Credentials**:
```
Username: admin
Password: admin
```

**Purpose**: Website management and monitoring only. Business logic belongs in user-facing controllers.

---

## 🎨 Design System

### Color Palette (HSL)
```css
--color-primary: 220 85% 55%;      /* Tech blue */
--color-secondary: 180 70% 50%;    /* Cyan */
--color-success: 145 75% 42%;      /* Profit green */
--color-danger: 0 75% 58%;         /* Loss red */
--color-info: 200 80% 50%;         /* Info blue */
```

### Semantic Tokens
Always use semantic tokens, never direct colors:
- ✅ `text-primary`, `bg-surface`, `border-border`
- ❌ `text-white`, `bg-black`, `text-blue-500`

---

## 🐛 Troubleshooting

### CSS Not Loading
```bash
npm run build:css
touch tmp/restart.txt
```

### Port Already in Use
```bash
kill -9 $(lsof -ti:3000)
```

### Database Connection Error
```bash
# Ensure PostgreSQL is running
brew services start postgresql

# Check credentials in config/database.yml
```

### Tests Failing
```bash
RAILS_ENV=test rails db:reset
rake test
```

---

## 🤝 Contributing

This project follows strict architectural guidelines defined in `.clackyrules`:

### Key Principles
- **Fail-fast**: No silent failures, validate early
- **Semantic tokens**: No direct color values
- **Stimulus only**: All JS interactions via Stimulus
- **Turbo Streams**: No Turbo Frames, no `turbo_stream_from`
- **No inline JS**: Everything through controllers

### Before Submitting
1. All tests must pass (`rake test`)
2. Follow existing code patterns
3. Update documentation if needed
4. Test on both testnet and mainnet

---

## 📈 Performance Metrics

### Strategy Performance Score
```ruby
score = (avg_pnl * win_rate_factor * 100).round(2)
# Minimum: 0.0
# Higher is better
```

### Win Rate
```ruby
win_rate = (profitable_trades / total_trades) * 100
# Target: > 50%
```

---

## 🔮 Roadmap

### Phase 1: Core Platform ✅ COMPLETE
- [x] User authentication
- [x] AI strategy generation
- [x] Binance integration (testnet + mainnet)
- [x] Trading execution
- [x] Portfolio dashboard

### Phase 2: Enhanced Features (Future)
- [ ] Multiple exchange support (Coinbase, Kraken)
- [ ] Strategy backtesting with historical data
- [ ] Real-time WebSocket price updates
- [ ] Mobile responsive design
- [ ] Strategy marketplace

### Phase 3: Advanced Trading (Future)
- [ ] Automated stop-loss/take-profit
- [ ] Portfolio rebalancing
- [ ] Risk management alerts
- [ ] Social trading features

---

## ⚠️ Disclaimer

**This platform is for educational and experimental purposes.**

- Cryptocurrency trading involves substantial risk
- Past performance doesn't guarantee future results
- AI-generated strategies are not financial advice
- Always start with testnet simulation
- Only trade what you can afford to lose
- Verify all trades and strategies carefully

**Use at your own risk. We are not responsible for any financial losses.**

---

## 📝 License

This project is built on the ClackyAI Rails 7 Starter Template.

---

## 📞 Support

- **Documentation**: See [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
- **Quick Start**: See [QUICK_START.md](QUICK_START.md)
- **Guidelines**: See [.clackyrules](.clackyrules)

---

## 🎉 Acknowledgments

- Rails 7.2 framework
- Tailwind CSS design system
- Stimulus JavaScript framework
- Binance API
- Google Gemini AI
- ClackyAI platform

---

**Built with ❤️ using Rails 7.2 and AI**

Demo: http://localhost:3000 | Login: `demo@cryptoai.com` / `demo1234`
