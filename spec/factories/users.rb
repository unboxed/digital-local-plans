# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    association :organisation
    approved_at { Time.current }

    trait :admin do
      admin { true }
    end

    trait :pending_approval do
      approved_at { nil }
    end
  end
end
