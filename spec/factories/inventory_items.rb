FactoryBot.define do
  factory :inventory_item do
    association :warehouse
    association :product
    quantity { 100 }
  end
end

