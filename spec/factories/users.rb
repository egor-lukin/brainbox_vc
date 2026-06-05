FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password" }
    password_confirmation { "password" }
    role { :founder }
    first_name { "Jane" }
    last_name { "Doe" }

    trait :independent_mentor do
      role { :independent_mentor }
    end

    trait :partner_mentor do
      role { :partner_mentor }
    end

    trait :admin do
      role { :admin }
      first_name { "Admin" }
      last_name { "User" }
    end
  end
end
