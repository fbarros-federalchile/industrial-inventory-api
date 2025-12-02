FactoryBot.define do
  factory :inventory_movement do
    association :user
    association :product
    quantity { 10 }
    movement_type { :entry }
  end
end

