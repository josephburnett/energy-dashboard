class Reading < ApplicationRecord
  belongs_to :meter

  validates :timestamp, presence: true
  validates :who, presence: true
  validates :confidence, presence: true,
            numericality: { greater_than_or_equal_to: 0.0, less_than_or_equal_to: 1.0 }
  validate :exactly_one_value_present

  scope :canonical, -> { joins(:meter).where(meters: { canonical: true }) }
  scope :in_date_range, ->(start_date, end_date) { where(timestamp: start_date..end_date) }
  scope :ordered_by_timestamp, -> { order(:timestamp) }

  def calculated_relative_value
    return value_rel if value_rel.present?

    previous_reading = meter.readings
                            .where("timestamp < ?", timestamp)
                            .where.not(value_abs: nil)
                            .order(timestamp: :desc)
                            .first

    return nil unless previous_reading&.value_abs.present?

    delta = value_abs - previous_reading.value_abs
    delta * meter.sign_multiplier
  end

  private

  def exactly_one_value_present
    if value_abs.present? && value_rel.present?
      errors.add(:base, "Only one of value_abs or value_rel can be present")
    elsif value_abs.blank? && value_rel.blank?
      errors.add(:base, "Either value_abs or value_rel must be present")
    end
  end
end
