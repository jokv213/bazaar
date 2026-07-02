source "https://rubygems.org"

# ═══════════════════════════════════════════════════════════════════
#  Bazaar — multi-vendor marketplace (Rails 7.2.3.1 / Ruby 4.0)
# ═══════════════════════════════════════════════════════════════════

gem "rails", "~> 7.2.3", ">= 7.2.3.1"

# ── Core / server / assets ──────────────────────────────────────────
gem "sprockets-rails"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "jsbundling-rails"
gem "cssbundling-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "bootsnap", require: false
gem "tzinfo-data", platforms: %i[ windows jruby ]

# ── Authentication / Authorization / Roles ──────────────────────────
gem "devise"
gem "omniauth-google-oauth2"
gem "omniauth-rails_csrf_protection"
gem "rolify"
gem "pundit"

# ── Background jobs / cache / scheduling ────────────────────────────
gem "sidekiq"
gem "redis", ">= 4.0.1"
gem "sidekiq-scheduler"

# ── Search / query / pagination ─────────────────────────────────────
gem "pg_search"
gem "ransack"
gem "pagy", "~> 43.5"

# ── Domain modeling ─────────────────────────────────────────────────
gem "aasm"                 # order / payment state machines
gem "ancestry"             # nested category tree
gem "acts_as_list"         # ordered collections
gem "friendly_id", "~> 5.5"
gem "discard", "~> 1.3"    # soft delete
gem "money-rails"          # money columns / currency

# ── Payments ────────────────────────────────────────────────────────
gem "stripe"

# ── Files / images / geocoding ──────────────────────────────────────
gem "image_processing", "~> 1.2"   # ActiveStorage variants via libvips
gem "active_storage_validations"
gem "geocoder"

# ── Notifications / activity feed ───────────────────────────────────
gem "noticed"
gem "public_activity"

# ── Presentation layer ──────────────────────────────────────────────
gem "view_component"
gem "draper"

# ── JSON API ────────────────────────────────────────────────────────
gem "jsonapi-serializer"
gem "jwt"
gem "rack-cors"
gem "rack-attack"

# ── Reporting / export ──────────────────────────────────────────────
gem "prawn"                # PDF invoices
gem "prawn-table"
gem "chartkick"            # seller analytics charts
gem "groupdate"
gem "caxlsx"               # xlsx export
gem "caxlsx_rails"

# ── Admin ───────────────────────────────────────────────────────────
gem "avo", ">= 3.2"

# ────────────────────────────────────────────────────────────────────
group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "dotenv-rails"
  gem "pry-rails"
end

group :test do
  gem "shoulda-matchers"
  gem "capybara"
  gem "selenium-webdriver"
  gem "simplecov", require: false
  gem "database_cleaner-active_record"
  gem "webmock"
  gem "vcr"
  gem "rspec-sidekiq"
end

group :development do
  gem "web-console"
  gem "annotaterb"
  gem "bullet"
  gem "rack-mini-profiler"
  gem "letter_opener"
  gem "foreman"
  gem "rubocop-rspec", require: false
  gem "bundler-audit", require: false
end
