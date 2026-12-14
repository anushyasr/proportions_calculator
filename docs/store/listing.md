# Play Store listing (en-US)

## Title

Stock & Finance Calculator

26 / 30 characters.

## Short description

11 calculators for stocks, investing, loans and daily maths. Private, offline.

78 / 80 characters.

## Full description

1,580 / 4,000 characters.

```text
Stock & Finance Calculator puts 11 everyday money calculators in one app: for trades, investments, loans and quick maths. Results update as you type, and everything works offline.

TRADING
• Price change: the % change between two prices, or the price after a % move
• Average price: the average cost of several buys, or how much to buy to reach a target average
• Profit & loss: net profit after fees and tax, return % and break-even price
• Position size: how many units to buy for a set risk, with risk/reward

INVESTING
• CAGR: the compound annual growth rate between a start and an end value
• Compound interest: what a one-off amount grows to
• Recurring investment (SIP): what a monthly investment could grow to, with an optional yearly step-up

LOANS
• Loan instalment (EMI): monthly payment, total interest and repayment schedule

EVERYDAY
• Split an amount: divide a total by percentages or ratios
• Rule of three: solve A : B = C : D for the missing value
• Percentage: X% of a number, what % one is of another, or add and take off a %

FEATURES
• Each tool remembers what you last typed
• History of recent calculations, and saved ones with your own names
• Copy or share a result as plain text
• Favourites and search
• Light and dark themes
• A side-by-side layout on tablets
• Choose your currency, number format and decimal places

PRIVACY
Your inputs and history are stored on your device. No account, no ads, no data collected. If Android backup is on for your device, it may include them.

Results are estimates for information only and are not financial advice.
```

## What's new (2.0.0)

330 / 500 characters.

```text
A new version, redesigned from the ground up:
• A fresh look with light and dark themes and a tablet layout
• New tools: average price, profit & loss, position size, CAGR, compound interest, recurring investment (SIP) and percentage
• History and saved calculations
• Share or copy any result
• Your own currency and number format
```

## Data safety (DRAFT: owner to confirm in Play Console)

| Question | Proposed answer |
|----------|-----------------|
| Does the app collect or share any user data? | No. |
| Network access | None. The merged **release** manifest has no `android.permission.INTERNET`; only the debug and profile manifests add it, for Flutter's development tools. Its one `uses-permission` is the app's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (added by AndroidX). |
| Sharing | Only when the user taps Share, as plain text through the system share sheet. The user picks the destination. |
| Where data is kept | Inputs, history, saved calculations, favourites and settings are in the app's local preferences. |
| Android Auto Backup | On (the Android default: the manifest does not set `allowBackup`). The system may copy the preferences to the user's Google account; the developer cannot read them. |

## Category and tags

- Category: **Finance**.
- Tags (pick from the Play Console list; suggestions): Calculator, Loan calculator, Investing, Stocks, Personal finance.

## Screenshot captions

In listing order. `tool/render_store.py` reads these tables.

### Phone (`assets/store/phone/`)

| Capture | Caption |
|---------|---------|
| `phone_01_home` | Stock, investing and loan calculators in one place |
| `phone_02_loan` | See your loan, year by year |
| `phone_03_profit_loss` | Know your profit after fees and tax |
| `phone_04_sip` | Plan a growing monthly investment |
| `phone_05_position_size` | Size every trade to your risk |
| `phone_06_history` | Save calculations and find them again |
| `phone_07_compound_dark` | Watch compound interest add up |
| `phone_08_percentage` | Add or take off any percentage |

### Tablet (`assets/store/tablet/`)

| Capture | Caption |
|---------|---------|
| `tablet_01_sip` | Inputs, results and charts side by side |
| `tablet_02_loan_dark` | Your whole loan at a glance |
| `tablet_03_history` | Your recent calculations, always at hand |
| `tablet_04_home_portrait` | Eleven calculators for money and everyday maths |
