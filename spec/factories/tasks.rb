FactoryBot.define do
  factory :task do
    title { Faker::Lorem.sentence(word_count: 3) }
    description { Faker::Lorem.paragraph(sentence_count: 3) }
    status { :todo }
    due_date { Faker::Date.forward(days: 5) }
    estimated_time { Faker::Number.between(from: 30, to: 480) }
    project
    association :assignee, factory: :user
    association :qa, factory: [:user, :qa]

    after(:build) do |task|
      qa_role = Role.find_or_create_by!(name: "QA")
      task.qa ||= create(:user, role: qa_role)
      task.project.users << task.qa unless task.project.users.include?(task.qa)
    end
  end
end
