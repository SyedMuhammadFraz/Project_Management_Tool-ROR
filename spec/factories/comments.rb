FactoryBot.define do
  factory :comment do
    content { Faker::Lorem.sentence(word_count: 8) }
    association :user
    association :task
  end
end
