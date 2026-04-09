FactoryBot.define do
  factory :borrowing do
    borrowed_at { Faker::Date.backward(days: 14) }
    returned_at { Faker::Date.forward(days: 14) }
    user
    book
  end
end
