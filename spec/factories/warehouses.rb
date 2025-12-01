FactoryBot.define do
  factory :warehouse do
    name { "Test Warehouse" }
    location { "Sector 1" }
    manager { nil }

    trait :with_manager do
      association :manager, factory: :user, role: :supervisor
    end
  end
end

