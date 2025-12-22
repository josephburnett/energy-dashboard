FactoryBot.define do
  factory :reading do
    meter
    timestamp { Time.current }
    value_rel { -50.0 }
    value_abs { nil }
    who { "System" }
    confidence { 1.0 }

    trait :with_absolute do
      value_abs { 1000.0 }
      value_rel { nil }
    end

    trait :with_relative do
      value_rel { -100.0 }
      value_abs { nil }
    end

    trait :production do
      value_rel { 75.0 }
    end

    trait :low_confidence do
      confidence { 0.5 }
    end
  end
end
