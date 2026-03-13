FactoryBot.define do
  factory :role do
    sequence(:name) { |n| "Team Member #{n}" }

    initialize_with { Role.find_or_create_by(name:) }

    trait :admin_role do
      name { "Admin" }
    end

    trait :project_manager_role do
      name { "Project Manager" }
    end

    trait :qa_role do
      name { "QA" }
    end

    trait :member_role do
      name { "Team Member" }
    end
  end
end
