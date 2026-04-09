FactoryBot.define do
  factory :borrowing do
    borrowed_at { Time.current }
    returned_at { Time.current }
    user
    book
  end
end
