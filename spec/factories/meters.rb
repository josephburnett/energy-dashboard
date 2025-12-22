FactoryBot.define do
  factory :meter do
    sequence(:name) { |n| "Meter #{n}" }
    meter_type { :consumption }
    canonical { true }
    account
    consumer { nil }

    trait :consumption do
      meter_type { :consumption }
    end

    trait :production do
      meter_type { :production }
    end

    trait :bank do
      meter_type { :bank }
    end

    trait :non_canonical do
      canonical { false }
    end

    trait :with_consumer do
      consumer
    end
  end
end
