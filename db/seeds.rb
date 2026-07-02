require "faker"

puts "== Seeding Bazaar =="

if Rails.env.development?
  puts "  clearing existing data…"
  [ OrderItem, Payment, Shipment, Order, CartItem, Cart, Review, Favorite,
   ProductVariant, Product, Coupon, Payout, Category, Shop, Address ].each(&:delete_all)
  User.delete_all
  Role.delete_all
end

# ── Admin ─────────────────────────────────────────────────────────
admin = User.create!(email: "admin@bazaar.test", password: "password123",
                     first_name: "Admin", last_name: "User")
admin.add_role(:admin)
puts "  admin  → admin@bazaar.test / password123"

# ── Categories (2-level ancestry tree) ────────────────────────────
leaf_categories = []
%w[Electronics Fashion Home Beauty Sports Books Toys Food].each do |name|
  root = Category.create!(name: name)
  3.times do |i|
    label = %w[Premium Essentials Trending Classic Sale New].sample
    leaf_categories << Category.create!(name: "#{name} · #{label} #{i + 1}", parent: root)
  end
end
puts "  #{Category.count} categories"

# ── Sellers + Shops ───────────────────────────────────────────────
shops = []
6.times do |i|
  seller = User.create!(email: "seller#{i + 1}@bazaar.test", password: "password123",
                        first_name: Faker::Name.first_name, last_name: Faker::Name.last_name)
  seller.add_role(:seller)
  shops << Shop.create!(owner: seller, name: Faker::Company.unique.name.truncate(60),
                        status: :active, description: Faker::Company.catch_phrase,
                        commission_rate: [ 8, 10, 12, 15 ].sample,
                        city: Faker::Address.city, country: "JP")
end
puts "  #{shops.size} shops  → seller1..6@bazaar.test / password123"

# ── Products + Variants ───────────────────────────────────────────
product_counter = 0
all_variants = []
shops.each do |shop|
  rand(7..11).times do
    product_counter += 1
    product = Product.create!(
      shop: shop, category: leaf_categories.sample, status: :active,
      title: "#{Faker::Commerce.product_name} ##{product_counter}",
      description: Faker::Lorem.paragraphs(number: 2).join("\n\n")
    )
    rand(1..3).times do |vi|
      all_variants << ProductVariant.create!(
        product: product, sku: "BZ-#{shop.id}-#{product.id}-#{vi}",
        name: %w[Small Medium Large X-Large One-Size].sample,
        price_cents: rand(8..600) * 100, stock_quantity: rand(0..50)
      )
    end
  end
end
puts "  #{Product.count} products / #{ProductVariant.count} variants"

# ── Buyers + Addresses ────────────────────────────────────────────
buyers = []
20.times do |i|
  b = User.create!(email: "buyer#{i + 1}@bazaar.test", password: "password123",
                   first_name: Faker::Name.first_name, last_name: Faker::Name.last_name)
  Address.create!(user: b, full_name: b.full_name, phone: Faker::PhoneNumber.cell_phone,
                  postal_code: Faker::Address.zip_code,
                  prefecture: %w[Tokyo Osaka Kyoto Fukuoka Hokkaido Aichi].sample,
                  city: Faker::Address.city, line1: Faker::Address.street_address, default: true)
  buyers << b
end
puts "  #{buyers.size} buyers → buyer1..20@bazaar.test / password123"

# ── Coupons ───────────────────────────────────────────────────────
5.times do |i|
  Coupon.create!(shop: (i.even? ? nil : shops.sample), code: "BAZAAR#{i + 1}0",
                 discount_type: %i[percentage fixed].sample,
                 value: [ 5, 10, 15, 500, 1000 ].sample,
                 usage_limit: 100, expires_at: 30.days.from_now)
end

# ── Orders (with items, payments, lifecycle transitions) ──────────
in_stock = all_variants.select { |v| v.stock_quantity.positive? }
40.times do
  buyer   = buyers.sample
  variant = in_stock.sample
  shop    = variant.product.shop
  qty     = rand(1..3)
  unit    = variant.price_cents
  subtotal = unit * qty
  tax = (subtotal * 0.1).round

  order = Order.create!(
    user: buyer, shop: shop, subtotal_cents: subtotal, shipping_cents: 500,
    tax_cents: tax, total_cents: subtotal + 500 + tax,
    shipping_address: buyer.addresses.first&.to_shipping_hash || {}
  )
  OrderItem.create!(order: order, product_variant: variant,
                    title_snapshot: variant.product.title, sku_snapshot: variant.sku,
                    quantity: qty, unit_price_cents: unit)
  payment = Payment.create!(order: order, amount_cents: order.total_cents)

  stage = rand(4)
  if stage >= 0
    order.pay!
    payment.capture!
  end
  order.fulfill! if stage >= 1
  if stage >= 2
    Shipment.create!(order: order, carrier: %w[Yamato Sagawa JapanPost].sample,
                     tracking_number: Faker::Number.number(digits: 12).to_s).ship!
    order.ship!
  end
  if stage >= 3
    order.shipment.deliver!
    order.deliver!
  end
end
puts "  #{Order.count} orders (states: #{Order.group(:state).count})"

# ── Reviews ───────────────────────────────────────────────────────
Product.find_each do |product|
  buyers.sample(rand(0..5)).each do |buyer|
    Review.create!(user: buyer, product: product, rating: rand(3..5),
                   title: Faker::Lorem.sentence(word_count: 3),
                   body: Faker::Lorem.paragraph(sentence_count: 2))
  rescue ActiveRecord::RecordInvalid
    next
  end
end
puts "  #{Review.count} reviews"

# ── Favorites ─────────────────────────────────────────────────────
buyers.each do |b|
  Product.all.sample(rand(0..4)).each do |p|
    Favorite.create!(user: b, product: p)
  rescue ActiveRecord::RecordInvalid
    next
  end
end

# ── Payouts ───────────────────────────────────────────────────────
shops.each do |shop|
  Payout.create!(shop: shop, amount_cents: rand(10_000..200_000),
                 period_start: 1.month.ago.beginning_of_month,
                 period_end: 1.month.ago.end_of_month)
end

# ── Sample seller notifications ───────────────────────────────────
Order.order(Arel.sql("RANDOM()")).limit(15).each do |order|
  OrderPlacedNotifier.with(record: order).deliver(order.shop.owner)
rescue StandardError
  next
end
puts "  #{Noticed::Notification.count} notifications"

puts "== Seed complete: #{User.count} users · #{Shop.count} shops · " \
     "#{Product.count} products · #{Order.count} orders · #{Review.count} reviews =="
