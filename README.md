# Bazaar — Multi-Vendor Marketplace

A deliberately **library-heavy, multi-layered** Rails application: a multi-vendor
e-commerce marketplace where sellers run shops, buyers browse/search/checkout, and
admins oversee everything. Built to exercise a broad slice of the Rails ecosystem.

- **Ruby** 4.0.5 · **Rails** 7.2.3.1 · **PostgreSQL** 14 · **Redis** · **libvips**
- **Frontend**: Hotwire (Turbo + Stimulus), esbuild, Tailwind CSS v4

## Feature tour

| Area | What's there |
|---|---|
| **Storefront** | Home, product catalog with full-text search (pg_search) + sort + pagination (Pagy), product pages, shop & category pages, guest/loggedin cart, multi-shop checkout, order history, PDF invoices |
| **Checkout** | `Checkout::ProcessOrder` splits the cart into one order per shop, charges via `Payments::StripeCharge` (simulated unless `STRIPE_SECRET_KEY` is set), decrements stock, applies coupons, all in one transaction |
| **Seller dashboard** (`/seller`) | KPI cards, sales chart (Chartkick + Groupdate), orders-by-status donut, product CRUD with nested variants, order management (Ransack filter + AASM fulfil/ship/deliver), **xlsx export** (caxlsx), payouts, PublicActivity feed |
| **Admin** (`/admin`) | Avo admin with 10 auto-generated resources, gated to admins by a route constraint |
| **JSON API** (`/api/v1`) | JWT auth, jsonapi-serializer output, products/shops/orders endpoints, CORS + Rack::Attack rate limiting |
| **Engagement** | Noticed notifications (seller gets notified on new orders, with a header bell + notifications page), Turbo Stream live review posting, favorites/wishlist |
| **Background** | Sidekiq (order-confirmation mailer via letter_opener in dev), Sidekiq Web at `/sidekiq` (admin only) |

### Architecture layers

```
app/
  controllers/  storefront/ · seller/ · admin/(Avo) · api/v1/ · users/
  models/       15 domain models (AASM state machines, money-rails, friendly_id,
                pg_search, ancestry, discard, acts_as_list)
  services/     checkout/ · payments/ · invoices/ · json_web_token
  policies/     Pundit (ProductPolicy, OrderPolicy, …)
  serializers/  jsonapi-serializer
  decorators/   Draper (ProductDecorator)
  components/   ViewComponent (ProductCardComponent)
  notifiers/    Noticed (OrderPlacedNotifier)
```

## Getting started

```bash
# System dependencies (macOS/Homebrew)
brew install postgresql@14 redis vips
brew services start postgresql@14
redis-server --daemonize yes

# App
bundle install
yarn install
bin/rails db:create db:migrate db:seed
bin/dev            # boots Rails + esbuild + tailwind watchers (Procfile.dev)
```

Then open http://localhost:3000.

### Demo logins (password: `password123`)

| Role | Email |
|---|---|
| Admin | `admin@bazaar.test` |
| Sellers | `seller1@bazaar.test` … `seller6@bazaar.test` |
| Buyers | `buyer1@bazaar.test` … `buyer20@bazaar.test` |

Seed data: ~6 shops, ~50 products / ~96 variants, 40 orders across the lifecycle,
120 reviews, 90 activity records, 15 notifications.

## Testing & quality

```bash
bin/rspec                         # RSpec + FactoryBot + shoulda-matchers + Capybara
COVERAGE=1 bin/rspec              # + SimpleCov
bin/rubocop                       # rubocop-rails-omakase
bin/brakeman                      # security scan
bundle exec bundle-audit check    # dependency CVE scan
```

## API quick start

```bash
# Authenticate → JWT
TOKEN=$(curl -s -X POST localhost:3000/api/v1/auth \
  -H 'Content-Type: application/json' \
  -d '{"email":"buyer1@bazaar.test","password":"password123"}' | jq -r .token)

curl localhost:3000/api/v1/products
curl -H "Authorization: Bearer $TOKEN" localhost:3000/api/v1/orders
```

## Notes

- Payments are **simulated** in demo mode. Set `STRIPE_SECRET_KEY` to hit the real Stripe API.
- Geocoding (`geocoder`) is opt-in via `GEOCODE=1` to avoid hitting external APIs during seeds/tests.
- Rails 7.2 reaches end-of-life on 2026-08-09 (flagged by Brakeman) — pinned intentionally.
