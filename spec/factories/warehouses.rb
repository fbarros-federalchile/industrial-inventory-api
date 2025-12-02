FactoryBot.define do
  factory :warehouse do
    name { "Test Warehouse" }
    location { "Sector 1" }

    trait :with_manager do
      association :manager, factory: :user, role: :supervisor
    end
  end
end

