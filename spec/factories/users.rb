FactoryBot.define do
  factory :user do
    email { Faker::Internet.email}
    password { 'password123' }
    password_confirmation { 'password123' }
    name { Faker::Name.unique.name }

    association :role
    association :organization

    trait :admin do
      association :role, factory: :role, name: 'Admin'
      organization { nil }
    end

    trait :project_manager do
      association :role, factory: :role, name: 'Project Manager'
    end

    trait :qa do
      association :role, factory: :role, name: 'QA'
    end

    trait :developer do
      association :role, factory: :role, name: 'Developer'
    end

    trait :with_avatar do
      after(:build) do |user|
        user.avatar.attach(
          io: File.open(Rails.root.join('spec', 'fixtures', 'files', 'avatar.png')),
          filename: 'avatar.png',
          content_type: 'image/png'
        )
      end
    end

    trait :invited_pending do
      invitation_token { SecureRandom.hex(10) }
      invitation_accepted_at { nil }
    end

    trait :invited_accepted do
      invitation_token { SecureRandom.hex(10) }
      invitation_accepted_at { Time.current }
    end
  end
end
