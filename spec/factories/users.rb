# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    association :organisation

    trait :admin do
      admin { true }
    end
  end
end
