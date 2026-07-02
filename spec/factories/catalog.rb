FactoryBot.define do
  factory :shop do
    association :owner, factory: :user
    sequence(:name) { |n| "Shop #{n}" }
    status { :active }
    commission_rate { 10.0 }
    city { "Tokyo" }
  end

  factory :category do
    sequence(:name) { |n| "Category #{n}" }
  end

  factory :product do
    shop
    category
    sequence(:title) { |n| "Product #{n}" }
    description { "A fine handcrafted product." }
    status { :active }

    trait :with_variant do
      after(:create) { |p| create(:product_variant, product: p) }
    end
  end

  factory :product_variant do
    product
    sequence(:sku) { |n| "SKU-#{n}" }
    name { "Default" }
    price_cents { 1980 }
    stock_quantity { 10 }
  end
end
