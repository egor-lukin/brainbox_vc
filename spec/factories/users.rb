FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password" }
    password_confirmation { "password" }
    role { :founder }
    first_name { "Jane" }
    last_name { "Doe" }

    trait :mentor do
      role { :mentor }
    end
  end
end
