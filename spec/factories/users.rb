FactoryBot.define do
  factory :user do
    email { "user@example.com" }
    password { "123456" }
    full_name { "Test User" }
    role { :operator }

    trait :plant_manager do
      email { "plant_manager@inventory.com" }
      full_name { "Plant Manager" }
      role { :plant_manager }
    end

    trait :supervisor do
      email { "supervisor@inventory.com" }
      full_name { "Supervisor" }
      role { :supervisor }
    end

    trait :operator do
      email { "operator@inventory.com" }
      full_name { "Operator" }
      role { :operator }
    end
  end
end

