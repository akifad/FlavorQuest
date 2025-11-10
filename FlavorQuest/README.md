# FlavorQuest Arena 👨‍🍳

![Version](https://img.shields.io/badge/version-1.0.0-orange.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![Cuisine](https://img.shields.io/badge/cuisine-blockchain-red.svg)

## 🍳 Overview

FlavorQuest Arena is a revolutionary blockchain-based cooking competition platform where chefs compete with secret ingredient lists and earn STX prizes. Built on the Stacks blockchain using Clarity smart contracts, this decentralized culinary arena brings the excitement of cooking shows to Web3.

## 🎮 How It Works

### The Cooking Competition

1. **Competition Organization**: A chef organizes a new dish challenge with secret ingredients
2. **Recipe Submission**: Competing chefs submit their ingredient combinations
3. **Competition Closure**: When time expires, the kitchen closes
4. **Dish Scoring**: Recipes are scored against the secret ingredient list
5. **Prize Collection**: Winning chefs claim their STX prizes

## 🌟 Key Features

- **Decentralized Kitchen**: Fully on-chain cooking competition system
- **Chef Portfolios**: Track your culinary career and achievements
- **Prize Pot System**: Automated reward distribution for winners
- **Winning Streaks**: Build impressive consecutive victory records
- **Head Chef Controls**: Emergency management capabilities

## 🏗️ Contract Architecture

### Global Variables
- `next-dish-id`: Sequential competition identifier
- `kitchen-entry-cost`: Required STX to organize or compete (default: 1 STX)
- `kitchen-vault`: Total STX held in kitchen contract

### Data Structures
- **cooking-competitions**: Complete competition details and status
- **chef-recipes**: Individual recipe submissions per chef
- **competition-victors**: Winning chefs for each competition
- **chef-portfolios**: Lifetime statistics and achievements

## 🥘 Core Functions

### For Competition Organizers
```clarity
(organize-competition 
  (dish-description (string-ascii 200)) 
  (secret-ingredient-list (string-ascii 100)) 
  (cooking-blocks uint))
```
Create a new cooking challenge with your secret ingredient combination.

### For Competing Chefs
```clarity
(submit-recipe 
  (dish-id uint) 
  (ingredient-submission (string-ascii 100)))
```
Submit your ingredient list to compete for the prize pot.

```clarity
(collect-prize (dish-id uint))
```
Claim your earned prizes after winning a competition.

### Competition Lifecycle
```clarity
(close-competition (dish-id uint))
(judge-competition (dish-id uint))
(score-dish (dish-id uint) (chef principal))
```

## 🔒 Security Features

- Principal-based authentication system
- Block height validated cooking windows
- Duplicate submission prevention
- Prize claim verification
- Head Chef emergency overrides

## 💰 Prize Economics

- **Entry Cost**: 1 STX (configurable by Head Chef)
- **Prize Distribution**: 50% of total pot split among winning chefs
- **Kitchen Vault**: Remaining funds for platform operations

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for entry costs
- Clarity development environment (optional)

### Deploy the Kitchen
```bash
clarinet contract deploy flavorquest-arena
```

### Example Competitions
```clarity
;; Organize your first competition
(contract-call? .flavorquest-arena organize-competition 
  "Perfect Italian Carbonara" 
  "EGGS-PECORINO-GUANCIALE-PEPPER" 
  u2500)

;; Submit your recipe
(contract-call? .flavorquest-arena submit-recipe 
  u1 
  "EGGS-PECORINO-GUANCIALE-PEPPER")
```

## 📊 Chef Statistics

Monitor your culinary career:
- **Competitions Entered**: Total dishes you've cooked
- **Competitions Won**: Successfully matched ingredient lists
- **Total Prizes**: Lifetime STX earnings
- **Winning Streak**: Current consecutive victories
- **Best Streak**: Longest winning streak achieved

## 🔍 Query Functions

Access competition data without gas:
- `get-cooking-competition`: Full competition details
- `get-competition-info`: Public competition information
- `get-chef-recipe`: Check your submission
- `get-chef-portfolio`: View your statistics
- `is-competition-active`: Check if accepting recipes
- `can-collect-prize`: Verify prize eligibility

## 🎯 Winning Strategies

1. **Study the Description**: Analyze dish descriptions for ingredient clues
2. **Research Authenticity**: Traditional recipes often win
3. **Time Your Submission**: Don't wait until the last block
4. **Build Your Reputation**: Consistent wins increase prestige

## ⚠️ Error Codes

| Code | Description |
|------|-------------|
| u100 | Head Chef-only function |
| u101 | Dish not found in kitchen |
| u102 | Already submitted for this dish |
| u103 | Competition is closed |
| u104 | Insufficient ingredients (STX) |
| u105 | Competition not closed yet |
| u400-u407 | Validation errors |

## 🏆 Leaderboard Categories

Chefs ranked by:
- Total competitions won
- Current winning streak
- Total prizes collected
- Win rate percentage
- Best streak record

## 🍽️ Popular Dish Categories

### Classic Cuisines
- **Italian**: Pasta, risotto, pizza
- **French**: Sauces, pastries, soufflés
- **Japanese**: Sushi, ramen, tempura
- **Mexican**: Tacos, mole, tamales
- **Indian**: Curry, biryani, tandoori

### Competition Types
- **Speed Rounds**: Quick ingredient matches (500 blocks)
- **Marathon Dishes**: Complex recipes (5000 blocks)
- **Regional Challenges**: Specific cuisine focus
- **Mystery Ingredients**: Unusual combinations
- **Celebrity Chef Specials**: High-stakes competitions

## 🛠️ Development

### Testing
```bash
clarinet test
clarinet console
```

### Integration
```typescript
import { FlavorQuestArenaContract } from './contracts';

const competition = await contract.organizeCompetition({
  description: "Authentic Thai Green Curry",
  ingredients: "COCONUT-BASIL-LIME-CHILI",
  duration: 3000
});
```

## 📝 License

MIT License - Cook up your own culinary platforms!

## 🤝 Contributing

Join our kitchen community:
1. Fork the repository
2. Create a feature branch
3. Test with Clarinet
4. Submit pull request

### Contribution Ideas
- New competition formats
- Enhanced scoring algorithms
- UI/UX improvements
- Recipe suggestion features

## 🆘 Support

- **GitHub Issues**: Bug reports and features
- **Discord**: Join the chef community
- **Documentation**: Complete API guide

## 🗺️ Roadmap

### Current Version (v1.0)
- ✅ Core competition mechanics
- ✅ Prize distribution system
- ✅ Chef portfolio tracking

### Next Release (v1.5)
- 🔲 Team competitions
- 🔲 Chef guilds and alliances
- 🔲 Recipe NFTs
- 🔲 Video proof submissions

### Future Vision (v2.0)
- 🔲 Cross-chain culinary battles
- 🔲 Celebrity chef partnerships
- 🔲 Recipe marketplace
- 🔲 Live streaming integration

## 👨‍🍳 Famous Chefs

Build your legacy and join the hall of fame!

### Achievement Badges
- 🥇 **Iron Chef**: 10 competition wins
- 🥈 **Master Chef**: 25 competition wins
- 🥉 **Culinary Legend**: 50 competition wins
- ⭐ **Streak Master**: 10 consecutive wins
- 💎 **Millionaire Chef**: 1,000,000 STX earned

## 🎨 Ingredient Notation

Common ingredient abbreviations:
- **Proteins**: BEEF, PORK, CHICKEN, FISH, TOFU
- **Vegetables**: ONION, GARLIC, TOMATO, PEPPER
- **Herbs**: BASIL, CILANTRO, PARSLEY, THYME
- **Spices**: CUMIN, PAPRIKA, TURMERIC, SAFFRON
- **Staples**: RICE, PASTA, FLOUR, SUGAR

## 🌍 Global Kitchen

Competitions from around the world:
- 🇮🇹 Italian Week
- 🇫🇷 French Classics
- 🇯🇵 Japanese Mastery
- 🇲🇽 Mexican Fiesta
- 🇮🇳 Indian Spice Challenge

## 📱 Mobile Kitchen

Optimized for mobile cooking experiences with:
- Touch-friendly ingredient selection
- Timer notifications
- Real-time competition updates
- Photo upload capabilities (future)

## 🌐 Community

- **Website**: [Coming Soon]
- **Twitter**: [@FlavorQuestArena]
- **Discord**: [Join Kitchen]
- **Instagram**: [Follow Dishes]
- **YouTube**: [Watch Competitions]

## 🎓 Culinary School

Learn from the best:
- Ingredient pairing guides
- Recipe analysis tutorials
- Competition strategy workshops
- Chef mentorship programs

---

**Built with 🍳 on Stacks Blockchain**

*"Every dish tells a story, every recipe earns a reward"*

Cook well, win big! 🏆👨‍🍳