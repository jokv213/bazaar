FactoryBot.define do
  factory :address do
    user
    full_name  { "Taro Yamada" }
    postal_code { "150-0001" }
    prefecture { "Tokyo" }
    city       { "Shibuya" }
    line1      { "1-2-3 Jingumae" }
  end

  factory :review do
    user
    product
    rating { 5 }
    body   { "Excellent quality, would buy again." }
  end

  factory :favorite do
    user
    product
  end
end
