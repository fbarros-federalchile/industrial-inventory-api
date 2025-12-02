FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "123456" }
    full_name { "Test User" }
    role { :operator }

    trait :plant_manager do
      full_name { "Plant Manager" }
      role { :plant_manager }
    end

    trait :supervisor do
      full_name { "Supervisor" }
      role { :supervisor }
    end

    trait :operator do
      full_name { "Operator" }
      role { :operator }
    end
  end
end

