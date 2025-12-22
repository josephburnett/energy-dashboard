FactoryBot.define do
  factory :consumer do
    sequence(:name) { |n| "Building #{n}" }
    properties { { "square_feet" => 10000, "occupants" => 50, "operating_hours" => 2400 } }

    trait :large do
      properties { { "square_feet" => 50000, "occupants" => 200, "operating_hours" => 8760 } }
    end

    trait :small do
      properties { { "square_feet" => 5000, "occupants" => 20, "operating_hours" => 2000 } }
    end
  end
end
