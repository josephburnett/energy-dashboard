class Meter < ApplicationRecord
  belongs_to :account
  belongs_to :consumer, optional: true
  has_many :readings, dependent: :destroy

  enum :meter_type, { consumption: 0, production: 1, bank: 2 }

  validates :name, presence: true
  validates :meter_type, presence: true

  scope :canonical, -> { where(canonical: true) }
  scope :consumption_meters, -> { where(meter_type: :consumption) }
  scope :production_meters, -> { where(meter_type: :production) }
  scope :bank_meters, -> { where(meter_type: :bank) }

  def sign_multiplier
    case meter_type
    when "consumption" then -1
    when "production" then 1
    when "bank" then 1
    else 1
    end
  end
end
