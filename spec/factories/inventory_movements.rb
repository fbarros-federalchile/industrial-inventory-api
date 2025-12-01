FactoryBot.define do
  factory :inventory_movement do
    association :user
    association :product
    quantity { 10 }
    movement_type { :entry }
    warehouse_to { nil }
    warehouse_from { nil }
  end
end

