FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email_address { Faker::Internet.email }
    password { Faker::Internet.password(min_length: 8) }
  end
end
