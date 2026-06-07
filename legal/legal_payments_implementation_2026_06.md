---
name: legal-payments-implementation-2026-06
description: "Implementation guide for receiving payments from EU + US B2B customers via Mercury + Stripe stack on Delaware C-corp. Covers: setup sequence (post-EIN), EU reverse-charge VAT mechanics, US sales tax nexus thresholds, invoice requirements (W-8BEN-E, reverse-charge wording), multi-currency handling, tools comparison, hidden gotchas. Use when implementing Stripe Billing / Mercury IO for AntAtlas first paid customer (Phase 3 Sept 7 onwards). Verified 2026-06-03 via WebSearch."
metadata: 
  node_type: memory
  type: project
  originSessionId: 9d0d77ac-9cb3-48cb-941e-f22b13d9c4e0
---

# Payments implementation guide — AntAtlas 2026-06

**Status:** Reference doc for Phase 3 (Sept 7+) implementation. Do NOT execute setup until after EIN received (Phase E in [[legal_execution_plan_2026_06]]).

**Stack chosen:** **Stripe Billing (subscriptions) → Mercury (banking).** Optional: Wise Business as multi-currency layer when EU customer wants EUR-denominated invoice.

**When to return to this file:**
- First paid customer signs (Phase 3, Sept 7+) → execute Setup checklist
- EU B2B customer asks for VAT-compliant invoice → reference EU mechanics
- US customer in CA / NY / TX / WA → check sales tax nexus
- Crossing $20K MRR → review sales tax automation needs
- Crossing $100K MRR in any US state → mandatory sales tax registration in that state

---

## The stack — why Stripe + Mercury

| Component | Role | Why this choice |
|---|---|---|
| **Stripe Billing** | Subscription mechanics, customer portal, card processing, dunning, proration | Industry default for SaaS recurring. $2,500 free credit via Atlas covers first ~$80K processed. |
| **Mercury** | Primary US banking, receives Stripe payouts, holds working capital, sends payments to vendors | $0 fees, foreign-founder-friendly, included in Atlas onboarding |
| **Wise Business** (optional) | Multi-currency receive (EUR, GBP) if customer insists on local currency | Free for receiving in supported currencies; add Phase 3+ only if real demand |
| **Stripe Tax** | Auto sales-tax calculation + filing US states | Add when triggering nexus in any state (~$20K MRR mark) |

**Flow for typical customer:**
```
Customer → Stripe (card/ACH/wire) → Stripe deposits Mercury → outgoing payments to vendors
```

---

## Setup checklist (after EIN received, Phase 3 trigger)

| Step | Action | Time | Cost | STATUS | Link |
|---|---|---|---|---|---|
| 1 | Create Stripe account on C-corp (use EIN, Mercury account for payouts) | 30min | $0 | ☐ | [stripe.com](https://stripe.com) |
| 2 | Connect Mercury account as Stripe payout destination | 15min | $0 | ☐ | Stripe Dashboard → Settings → Payouts |
| 3 | Enable Stripe Billing — set up Products (Team $390/mo, Business $1,490/mo, Enterprise custom) | 1h | $0 | ☐ | [stripe.com/billing](https://stripe.com/billing) |
| 4 | Create pricing in Stripe matching tiers (per [[project_pilot_pricing_2026_05]]) + annual variants | 30min | $0 | ☐ | Stripe Dashboard → Products |
| 5 | Configure customer portal (allows customer to manage subscription, update payment method) | 30min | $0 | ☐ | Stripe → Settings → Customer Portal |
| 6 | Set dunning policy (3-7-14 day retry for failed payments, then cancel) | 15min | $0 | ☐ | Stripe → Settings → Subscriptions |
| 7 | Prepare W-8BEN-E template (Stripe Atlas provides) — send to EU customers on request | 30min | $0 | ☐ | [IRS W-8BEN-E](https://www.irs.gov/forms-pubs/about-form-w-8-ben-e) |
| 8 | Build invoice template with reverse-charge wording (Stripe Invoicing auto-handles if configured) | 30min | $0 | ☐ | Stripe → Invoices → Settings |
| 9 | (Conditional) Add Wise Business if first EU customer asks for EUR invoice | 30min apply | $0 | ☐ | [wise.com/business](https://wise.com/business) |
| 10 | (Trigger at $20K MRR or first US state >$50K) Enable Stripe Tax | 1h | 0.5% per transaction | ☐ | [stripe.com/tax](https://stripe.com/tax) |

---

## EU customer mechanics — reverse charge VAT

AntAtlas sells **B2B** only (Team / Business / Enterprise tiers) — reverse charge applies cleanly.

### What you collect
**$0 VAT.** EU B2B customer self-accounts VAT in their country via reverse charge mechanism.

### What you need on the invoice
Mandatory elements:
- Your full company name: **AntAtlas, Inc.**
- Delaware registered address (from Atlas)
- Your EIN
- Invoice date + sequential invoice number
- Customer's full legal name + EU VAT identification number
- Service description (e.g., "AntAtlas Business Tier — September 2026")
- Amount in USD (or EUR with FX rate)
- **Mandatory wording:** *"VAT reverse charged in accordance with Article 196 of EU Council Directive 2006/112/EC"*

Stripe Invoicing auto-handles this if you configure customer's tax ID + select "reverse charge" treatment in customer record.

### EU customer often asks for
- **W-8BEN-E form** — your C-corp's US tax classification. Confirms customer doesn't need to withhold US tax. Form available at [IRS W-8BEN-E](https://www.irs.gov/forms-pubs/about-form-w-8-ben-e); standard 8-page form, fill once and reuse. Stripe Atlas provides pre-filled template via partner perks.
- **MSA / SaaS agreement** — your standard contract from Atlas templates or Cooley GO
- **DPA (Data Processing Agreement)** — required under GDPR; Vanta credit via Atlas includes DPA generator. Phase 3+.

### When EU mechanics fall apart
- **B2C in EU** — would require EU VAT registration via OSS (One-Stop-Shop) if cross-border B2C revenue >€10K/yr. **Not applicable to AntAtlas** (only B2B tiers).
- **EU customer without VAT ID** (rare for legitimate B2B) — treat as B2C → would trigger OSS rules if revenue scales.

### UK customers (post-Brexit)
Same reverse-charge logic. Customer needs UK VAT number (GB-prefixed). UK has separate tax authority but commercial mechanics are unchanged for B2B SaaS.

---

## US customer mechanics — sales tax nexus

### Threshold rule (verified 2026)
**Pre-revenue / sub-$100K in any single state = $0 sales tax obligation.** Economic nexus thresholds vary by state but most are $100K-500K annual sales OR 200 transactions.

### When you trigger nexus
- Hit revenue threshold in a state → register for sales tax permit in that state → start collecting sales tax on future invoices to customers in that state → file monthly/quarterly sales tax returns

### B2B SaaS taxability varies by state
| State | B2B SaaS taxable? |
|---|---|
| California | NO (B2B SaaS exempt) |
| New York | YES (B2B SaaS taxable) |
| Texas | YES (B2B SaaS taxable) |
| Washington | YES (B2B SaaS taxable) |
| Florida | NO |
| Most other states | Mixed — Stripe Tax knows |

### Automation tools (when needed)
| Tool | Cost | When to start |
|---|---|---|
| **Stripe Tax** | 0.5% per transaction | At first state nexus trigger (~$20-50K MRR) |
| **TaxJar** | from $19/mo | Alternative; less Stripe-native |
| **Anrok** | enterprise pricing | Phase 4+ when scaling |

### Don't pre-emptively register
**Anti-pattern:** registering for sales tax in 50 states before any revenue. Creates filing obligations + cost without benefit. **Trigger-based registration only.**

---

## Pricing tier invoice flow specifics

### Team tier ($390/mo or annual)
- Customer self-serves via website signup → Stripe Checkout → automatic monthly billing
- Card or ACH
- Customer portal handles upgrades / cancellations
- **No invoicing intervention from you**

### Business tier ($1,490/mo or annual)
- Often procurement-driven: PO + invoice flow (not self-serve)
- Stripe Invoicing → send PDF invoice → customer pays via Stripe-hosted page (card/ACH/wire)
- Often requires MSA + DPA + W-8BEN-E exchange
- Annual upfront preferred (cleaner accounting)

### Enterprise tier ($4,500+ or $2,900 BYOK)
- Always custom contract negotiated
- Direct wire to Mercury (no Stripe) for largest deals → $0 processing fee saved
- Net-30 or Net-60 payment terms typical
- Annual upfront preferred for cashflow

---

## Hidden gotchas

1. **Mercury is USD-only nativo.** If EU customer wires EUR → Mercury converts at receipt with ~1% FX spread. For EUR-denominated invoices needing local accounting → add Wise Business as secondary (free receive in EUR / GBP / CAD).

2. **W-8BEN-E form required by most EU procurement.** Pre-fill once, reuse for every EU customer. Don't blink when asked — standard request.

3. **Stripe holds new account payouts** for 7-14 days initial. After ~3 successful payouts, switches to T+2 schedule. Plan first-customer cash timing.

4. **Stripe fees compound on subscriptions:** 2.9% + $0.30 per transaction. On $1,490/mo × 12 = $17,880 annual → ~$520 in Stripe fees per Business customer per year. **Wire payments save this** for enterprise tier.

5. **EU customer may ask for EUR invoice with EU billing address.** Your C-corp Delaware address on invoice → customer accounting may reject as "non-EU vendor wrong format." Solution: use Stripe's customer-specific invoice settings OR issue manual EUR invoice via Mercury IO with FX rate shown.

6. **Refunds via Stripe** — 60-day return window for Stripe-processed payments. Refund + chargeback handling automatic but watch for fraud chargebacks (rare in B2B SaaS).

7. **Tax reporting at year-end** — Stripe issues 1099-K (US contractors), Form 1042-S (foreign payments). Foreign customers receive these by Mar 15. CPA handles.

8. **Customer ACH bounce** — 3 retries via dunning, then subscription pauses. Set policy: pause after 14 days, cancel after 30. Customer portal allows self-recovery.

9. **Stripe Connect for marketplace** — NOT relevant to AntAtlas (no third-party sellers). Don't accidentally enable.

10. **VAT MOSS for non-EU sellers** — Reverse charge handles B2B EU. **MOSS / OSS only applies if you sell B2C cross-border** — not your case until you launch a consumer product.

---

## Invoice template — minimum required elements

For Stripe Invoicing OR Mercury IO, ensure these fields appear:

**Header:**
- AntAtlas, Inc.
- [Delaware registered address from Atlas]
- EIN: XX-XXXXXXX

**Customer block:**
- Customer legal name
- Customer billing address
- Customer VAT ID (if EU) — formatted XX-XXXXXXXXX
- Customer email

**Invoice details:**
- Invoice number (sequential — e.g., INV-2026-001)
- Issue date
- Due date
- Currency (USD default; EUR if special arrangement)
- Service description
- Quantity / Period (e.g., "1 × AntAtlas Business — Sep 2026 (monthly)")
- Unit price
- Subtotal
- **VAT line:** "$0.00 — VAT reverse charged per Article 196 of EU Council Directive 2006/112/EC" (EU customers) OR "$X.XX — [state] sales tax" (US customers in nexus states)
- Total

**Payment instructions:**
- "Pay via [Stripe-hosted link]" OR Mercury ACH/wire details
- For wire: Mercury wire details (routing #, account #, bank name)

---

## Monitoring + recurring tasks

| Frequency | Task | Tool |
|---|---|---|
| Daily | Check Stripe dashboard for failed payments | Stripe |
| Weekly | Review Mercury balance + outgoing payments | Mercury |
| Monthly | Reconcile Stripe payouts against Mercury deposits | Mercury + Stripe + accounting |
| Quarterly | Check US sales tax nexus per state | Stripe Tax dashboard |
| Annually | Review pricing + payment processing costs as % of revenue | Founder review |
| Annually | Reissue W-8BEN-E if customer requests | Atlas / IRS |

---

## When to revisit this file

- Phase 3 starts → execute Setup checklist
- First EU B2B customer signs → confirm reverse-charge invoice + W-8BEN-E
- First Business tier ($1,490) customer signs → consider direct-wire option to skip Stripe fees
- $20K MRR mark → enable Stripe Tax
- $50K MRR in any US state → register sales tax permit there
- EU customer requests EUR invoice → activate Wise Business
- First refund/chargeback → review dunning policy

---

## Cross-references

- [[legal_entity_decision_2026_06]] — entity choice (Delaware C-corp) prerequisite for this stack
- [[legal_execution_plan_2026_06]] — EIN must be received before any Stripe / Mercury setup (Phase C)
- [[project_pilot_pricing_2026_05]] — tier prices to mirror in Stripe Products
- [[project_roadmap_to_paid_2026_06]] — Phase 3 (Sept 7+) trigger for executing this guide
- [[ref_sales_partner_kit]] — Sales Partner closes the deal; this file handles billing setup after

---

## Sources (verified 2026-06-03)

### Payment infrastructure
- [Stripe Billing — official](https://stripe.com/billing)
- [Stripe Tax — official](https://stripe.com/tax)
- [Stripe Invoicing — official](https://stripe.com/invoicing)
- [Stripe Atlas perks (Stripe credits)](https://stripe.com/atlas)
- [Mercury Business Banking](https://mercury.com/business-banking)
- [Mercury IO Invoicing](https://mercury.com/io)
- [Wise Business — multi-currency](https://wise.com/business)

### EU VAT / B2B
- [EU VAT B2B reverse charge — European Commission](https://taxation-customs.ec.europa.eu/taxation-1/value-added-tax-vat/eu-country-specific-information-vat_en)
- [EU Council Directive 2006/112/EC Article 196](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32006L0112)
- [IRS Form W-8BEN-E (foreign entities)](https://www.irs.gov/forms-pubs/about-form-w-8-ben-e)

### US sales tax
- [Stripe Tax state nexus map](https://stripe.com/guides/sales-tax)
- [TaxJar — sales tax automation](https://www.taxjar.com/)
- [Anrok — modern sales tax](https://www.anrok.com/)
- [Avalara — sales tax compliance](https://www.avalara.com/)

### Tax forms
- [IRS Form W-8BEN-E](https://www.irs.gov/forms-pubs/about-form-w-8-ben-e)
- [IRS Form 1042-S (foreign payments)](https://www.irs.gov/forms-pubs/about-form-1042-s)
- [IRS Form 1099-K (third-party payment networks)](https://www.irs.gov/forms-pubs/about-form-1099-k)
