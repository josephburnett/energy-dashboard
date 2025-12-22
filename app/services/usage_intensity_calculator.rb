class UsageIntensityCalculator
  def initialize(property:, start_date:, end_date:)
    @property = property
    @start_date = start_date.to_date
    @end_date = end_date.to_date
  end

  def calculate
    consumers_with_consumption
      .map { |consumer, consumption| build_intensity_record(consumer, consumption) }
      .compact
      .sort_by { |record| -record[:intensity] }
  end

  private

  def consumers_with_consumption
    Consumer.includes(meters: :readings).map do |consumer|
      consumption = calculate_consumer_consumption(consumer)
      [ consumer, consumption ]
    end
  end

  def calculate_consumer_consumption(consumer)
    readings = consumer.readings
                       .canonical
                       .in_date_range(@start_date.beginning_of_day, @end_date.end_of_day)
                       .includes(:meter)
                       .where(meters: { meter_type: :consumption })

    readings.sum { |r| (r.calculated_relative_value || 0).abs }
  end

  def build_intensity_record(consumer, consumption)
    property_value = consumer.property_value(@property)&.to_f

    return nil if property_value.nil? || property_value.zero?

    intensity = consumption / property_value

    {
      consumer: consumer,
      consumption: consumption,
      property_name: @property,
      property_value: property_value,
      intensity: intensity,
      unit: intensity_unit
    }
  end

  def intensity_unit
    case @property
    when "square_feet" then "kWh/sq ft"
    when "occupants" then "kWh/person"
    when "operating_hours" then "kWh/hour"
    else "kWh/unit"
    end
  end
end
