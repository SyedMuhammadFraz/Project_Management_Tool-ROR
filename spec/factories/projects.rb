FactoryBot.define do
  factory :project do
    name { Faker::App.name }
    description { Faker::Lorem.sentence(word_count: 10) }
    association :organization
  end
end
