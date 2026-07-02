class CreateBazaarCore < ActiveRecord::Migration[7.2]
  def change
    # ── Shops (one per seller) ──────────────────────────────────────
    create_table :shops do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }, index: { unique: true }
      t.string   :name, null: false
      t.string   :slug, null: false
      t.text     :description
      t.integer  :status, null: false, default: 0        # enum: pending/active/suspended
      t.decimal  :commission_rate, precision: 5, scale: 2, null: false, default: "10.0"
      t.string   :country
      t.string   :city
      t.string   :address
      t.float    :latitude
      t.float    :longitude
      t.datetime :discarded_at
      t.timestamps
    end
    add_index :shops, :slug, unique: true
    add_index :shops, :status
    add_index :shops, :discarded_at

    # ── Categories (ancestry tree) ──────────────────────────────────
    create_table :categories do |t|
      t.string  :name, null: false
      t.string  :slug, null: false
      t.string  :ancestry
      t.integer :position
      t.timestamps
    end
    add_index :categories, :slug, unique: true
    add_index :categories, :ancestry

    # ── Products ────────────────────────────────────────────────────
    create_table :products do |t|
      t.references :shop, null: false, foreign_key: true
      t.references :category, null: true, foreign_key: true
      t.string   :title, null: false
      t.string   :slug, null: false
      t.text     :description
      t.integer  :status, null: false, default: 0        # draft/active/archived
      t.decimal  :average_rating, precision: 3, scale: 2, null: false, default: "0.0"
      t.integer  :reviews_count, null: false, default: 0
      t.datetime :published_at
      t.datetime :discarded_at
      t.timestamps
    end
    add_index :products, :slug, unique: true
    add_index :products, :status
    add_index :products, :discarded_at
    add_index :products, [ :shop_id, :status ]

    # ── Product variants (SKU / price / stock) ──────────────────────
    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string  :sku, null: false
      t.string  :name
      t.bigint  :price_cents, null: false, default: 0
      t.string  :price_currency, null: false, default: "JPY"
      t.integer :stock_quantity, null: false, default: 0
      t.integer :position
      t.jsonb   :options, null: false, default: {}
      t.datetime :discarded_at
      t.timestamps
    end
    add_index :product_variants, :sku, unique: true
    add_index :product_variants, [ :product_id, :position ]

    # ── Addresses ───────────────────────────────────────────────────
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true
      t.string  :full_name, null: false
      t.string  :phone
      t.string  :postal_code, null: false
      t.string  :prefecture, null: false
      t.string  :city, null: false
      t.string  :line1, null: false
      t.string  :line2
      t.string  :country, null: false, default: "JP"
      t.boolean :default, null: false, default: false
      t.timestamps
    end
    add_index :addresses, [ :user_id, :default ]

    # ── Carts ───────────────────────────────────────────────────────
    create_table :carts do |t|
      t.references :user, null: true, foreign_key: true, index: { unique: true }
      t.string  :guest_token, index: { unique: true }
      t.integer :status, null: false, default: 0        # active/converted/abandoned
      t.timestamps
    end

    create_table :cart_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 1
      t.timestamps
    end
    add_index :cart_items, [ :cart_id, :product_variant_id ], unique: true

    # ── Coupons ─────────────────────────────────────────────────────
    create_table :coupons do |t|
      t.references :shop, null: true, foreign_key: true   # null = platform-wide
      t.string   :code, null: false
      t.integer  :discount_type, null: false, default: 0  # percentage/fixed
      t.integer  :value, null: false, default: 0          # percent (0-100) or cents
      t.integer  :usage_limit
      t.integer  :used_count, null: false, default: 0
      t.datetime :expires_at
      t.timestamps
    end
    add_index :coupons, :code, unique: true

    # ── Orders (one order per shop; checkout splits the cart) ───────
    create_table :orders do |t|
      t.references :user, null: true, foreign_key: true   # buyer; nullify on user delete
      t.references :shop, null: false, foreign_key: true
      t.references :coupon, null: true, foreign_key: true
      t.string   :number, null: false
      t.integer  :state, null: false, default: 0          # aasm
      t.bigint   :subtotal_cents, null: false, default: 0
      t.bigint   :discount_cents, null: false, default: 0
      t.bigint   :shipping_cents, null: false, default: 0
      t.bigint   :tax_cents, null: false, default: 0
      t.bigint   :total_cents, null: false, default: 0
      t.string   :currency, null: false, default: "JPY"
      t.jsonb    :shipping_address, null: false, default: {}
      t.datetime :placed_at
      t.timestamps
    end
    add_index :orders, :number, unique: true
    add_index :orders, :state
    add_index :orders, [ :shop_id, :state ]

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.string  :title_snapshot, null: false
      t.string  :sku_snapshot, null: false
      t.integer :quantity, null: false, default: 1
      t.bigint  :unit_price_cents, null: false, default: 0
      t.string  :currency, null: false, default: "JPY"
      t.timestamps
    end

    # ── Payments ────────────────────────────────────────────────────
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.string   :provider, null: false, default: "stripe"
      t.string   :stripe_payment_intent_id
      t.integer  :state, null: false, default: 0          # aasm
      t.bigint   :amount_cents, null: false, default: 0
      t.string   :currency, null: false, default: "JPY"
      t.jsonb    :metadata, null: false, default: {}
      t.datetime :paid_at
      t.timestamps
    end
    add_index :payments, :stripe_payment_intent_id, unique: true

    # ── Shipments ───────────────────────────────────────────────────
    create_table :shipments do |t|
      t.references :order, null: false, foreign_key: true
      t.string   :carrier
      t.string   :tracking_number
      t.integer  :state, null: false, default: 0          # pending/shipped/delivered
      t.datetime :shipped_at
      t.datetime :delivered_at
      t.timestamps
    end

    # ── Reviews ─────────────────────────────────────────────────────
    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer  :rating, null: false, default: 5
      t.string   :title
      t.text     :body
      t.datetime :discarded_at
      t.timestamps
    end
    add_index :reviews, [ :product_id, :user_id ], unique: true

    # ── Payouts (seller earnings) ───────────────────────────────────
    create_table :payouts do |t|
      t.references :shop, null: false, foreign_key: true
      t.bigint  :amount_cents, null: false, default: 0
      t.string  :currency, null: false, default: "JPY"
      t.integer :state, null: false, default: 0           # pending/paid
      t.date    :period_start, null: false
      t.date    :period_end, null: false
      t.datetime :paid_at
      t.timestamps
    end

    # ── Favorites (wishlist) ────────────────────────────────────────
    create_table :favorites do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.timestamps
    end
    add_index :favorites, [ :user_id, :product_id ], unique: true
  end
end
