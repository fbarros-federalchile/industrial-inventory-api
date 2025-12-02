FactoryBot.define do
  factory :product do
    name { "Test Product" }
    sequence(:sku) { |n| "SKU#{n.to_s.rjust(3, '0')}" }
    description { "Test description" }
  end
end

