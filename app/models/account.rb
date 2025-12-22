class Account < ApplicationRecord
  has_many :meters, dependent: :destroy
  has_many :readings, through: :meters

  validates :name, presence: true
end
