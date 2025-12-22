class Consumer < ApplicationRecord
  has_many :meters, dependent: :nullify
  has_many :readings, through: :meters

  validates :name, presence: true

  def square_feet
    properties["square_feet"]&.to_f
  end

  def occupants
    properties["occupants"]&.to_i
  end

  def operating_hours
    properties["operating_hours"]&.to_f
  end

  def property_value(key)
    properties[key.to_s]
  end
end
