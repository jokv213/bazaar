FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    first_name { "Taro" }
    last_name  { "Yamada" }

    trait :seller do
      after(:create) do |u|
        u.add_role(:seller)
        create(:shop, owner: u)
      end
    end

    trait :admin do
      after(:create) { |u| u.add_role(:admin) }
    end
  end
end
