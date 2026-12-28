<p align="center">
  <img src="docs/images/banner.png" alt="ChainTrace: follows money across blockchains and shows the evidence for every step" width="100%">
</p>

<p align="center">
  <a href="https://github.com/arshannakhaei/chaintrace/actions/workflows/ci.yml"><img src="https://github.com/arshannakhaei/chaintrace/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/python-3.12%2B-A87236?style=flat-square&labelColor=0B0806" alt="python: 3.12+">
  <img src="https://img.shields.io/badge/react-19-A87236?style=flat-square&labelColor=0B0806" alt="react: 19">
  <img src="https://img.shields.io/badge/networks-10-A87236?style=flat-square&labelColor=0B0806" alt="networks: 10">
  <img src="https://img.shields.io/badge/license-All%20rights%20reserved-A87236?style=flat-square&labelColor=0B0806" alt="license: All rights reserved">
</p>

# ChainTrace

Give it a wallet address. ChainTrace reads the public blockchain, draws who paid whom, follows one amount from wallet to wallet until it reaches an exchange, and explains every suspicious pattern with the transactions behind it.

It is for the question a fraud victim or an analyst really has: *I only have the address I paid. Where is the money now?*

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/graph-light.jpg">
  <img src="docs/images/graph-dark.jpg" alt="Fund-flow graph of a demo wallet: many senders on the left, four intermediaries and their destinations on the right">
</picture>

<sub>Every screenshot shows the built-in demo scenario. The people, wallets and amounts in it are synthetic.</sub>

## What it does

- **Fund-flow graph.** Layer by layer in both directions, in time order: only money that left *after* it arrived is followed.
- **Amount tracing.** Follows one transfer forwards ("where did it go?") or backwards ("where did it come from?"), with a confidence for every step.
- **Risk findings with evidence.** Pass-through wallets, fast movement, collection and distribution patterns, structuring, address poisoning, contact with sanctioned addresses, frozen USDT.
- **Links between wallets.** Paste a list and see who paid whom, directly or through a middle wallet, and which counterparties they share.
- **Cases, watchlist and reports.** Notes and evidence in one place, alerts on new transactions, printable HTML reports with CSV and JSON.
- **Other ways in.** A Telegram bot and an MCP server use the same services as the dashboard.

Networks: Tron, Ethereum, BNB Chain, Polygon, Arbitrum, Optimism, Base, Avalanche, Bitcoin and Solana. The interface is in Persian and English, light and dark.

## Try the demo

Needs Python 3.12+ and Node 22+. The demo needs no API keys and works offline; only live prices are missing then.

```bash
git clone https://github.com/arshannakhaei/chaintrace.git && cd chaintrace
cd frontend && npm ci && npm run build && cd ..
python -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
DEMO_MODE=true python run.py                         # PowerShell: $env:DEMO_MODE="true"; python run.py
```

The dashboard opens on <http://127.0.0.1:8765>. The scenario: 14 people pay a scammer, the money is split over four wallets, runs through a peel chain, and ends at an exchange and at a sanctioned address.

For real wallets, copy `.env.example` to `.env`. Every key is optional; free ones only raise the rate limits.

## How tracing works

Inside a wallet, coins are not separable: if 1,000 USDT came from one person and 200 from another, no one can say which coins left first. ChainTrace models it and says how sure it is.

1. **Exact match.** About the same amount leaves within 72 hours: that transfer carried the money. Confidence 95 %.
2. **Lots.** Everything else is queued as lots and spent first-in-first-out or last-in-first-out, as chosen. Confidence 70 %.

Confidence multiplies along the path, and branches that meet again are merged. Exchanges, mixers and very busy wallets end a branch, because money of many people mixes there.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/trace-light.jpg">
  <img src="docs/images/trace-dark.jpg" alt="Tracing 2,500 demo USDT: 83 percent reached an exchange, 17 percent is still in a wallet">
</picture>

## Architecture

```mermaid
flowchart LR
    subgraph IN["Public data"]
        P["Chain providers<br/>rate limits, retries"]
        L["Labels<br/>exchanges, OFAC list"]
    end
    subgraph CORE["Services"]
        W["Wallet history"] --> G["Graph"]
        W --> T["Tracer"]
        W --> K["Risk"]
        W --> N["Links"]
    end
    subgraph OUT["Interfaces"]
        A["REST API"] --> D["React dashboard"]
        B["Telegram bot"]
        M["MCP server"]
        H["HTML reports"]
    end
    P --> W
    L --> CORE
    W <--> S[("SQLite<br/>cache, cases")]
    CORE --> A & B & M & H

    classDef n fill:#1A120D,stroke:#A87236,stroke-width:1.5px,color:#EDE3D3;
    classDef k fill:#0B0806,stroke:#2FD3C8,stroke-width:2px,color:#EDE3D3;
    class P,L,W,G,K,N,A,D,B,M,H,S n;
    class T k;
```

<details>
<summary><b>Where to look in the code</b></summary>

| File | What is there |
|---|---|
| [`services/tracer.py`](backend/app/services/tracer.py) | Exact matching, FIFO/LIFO lots, confidence, merging of branches |
| [`services/graph.py`](backend/app/services/graph.py) | Layered graph with time order and hub detection |
| [`services/risk.py`](backend/app/services/risk.py) | Every finding, its threshold and its evidence |
| [`services/links.py`](backend/app/services/links.py) | Direct, pass-through and shared links between up to 50 wallets |
| [`providers/`](backend/app/providers) | One adapter per chain family, with shared rate limiting |
| [`providers/demo.py`](backend/app/providers/demo.py) | The synthetic scenario |

</details>

<details>
<summary><b>Risk findings and evidence</b></summary>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/risk-light.jpg">
  <img src="docs/images/risk-dark.jpg" alt="Risk page of the demo wallet: score 30 of 100 with the evidence for each finding">
</picture>

The score (0 to 100) is for deciding what to look at first. It is not a verdict.

</details>

<details>
<summary><b>Tests</b></summary>

```bash
pip install -r requirements-dev.txt
ruff check .
python -m pytest -n auto --dist loadfile
```

Blockchain APIs are simulated, so the suite needs no internet. It includes property-based tests and a browser run of the built dashboard (skipped when no Chromium is found).

</details>

## Limits

- Tracing and scoring are models. Check the result against the blockchain before acting on it.
- Swaps and bridges between networks are not followed.
- Free APIs are rate limited, so very busy wallets are read up to a set number of transfers.
- Built-in exchange labels are few, and some are marked as unverified in the label files.

## فارسی

<div dir="rtl">

آدرس یک کیف پول را بدهید؛ ChainTrace تراکنش‌ها را از بلاکچین عمومی می‌خواند، گراف جریان پول را می‌کشد، مسیر یک مبلغ را تا صرافی دنبال می‌کند و هر الگوی مشکوک را با تراکنش‌های پشت آن نشان می‌دهد. رابط کاربری فارسی و انگلیسی است و حالت دمو بدون اینترنت و کلید، با داده‌ی ساختگی کار می‌کند.

</div>

## License

All rights reserved. The code is here to be read; see [LICENSE](LICENSE).

Built by [Arshan Nakhaei](https://github.com/arshannakhaei) · [arshandev.ir](https://arshandev.ir)
