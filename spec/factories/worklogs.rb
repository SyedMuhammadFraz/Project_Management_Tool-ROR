FactoryBot.define do
  factory :work_log do
    association :user
    association :task
    description { "Fixed a bug" }
    time_spent_human { "2h" }
    remaining_time_human { "1m" }
  end
end
