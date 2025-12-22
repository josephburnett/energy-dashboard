class NetZeroCalculator
  def initialize(account_id: nil, consumer_id: nil, start_date:, end_date:)
    @account_id = account_id
    @consumer_id = consumer_id
    @start_date = start_date.to_date
    @end_date = end_date.to_date
  end

  def calculate
    {
      time_series: time_series_data,
      totals: calculate_totals,
      running_total: running_total_data
    }
  end

  private

  def base_readings_scope
    scope = Reading.canonical.in_date_range(@start_date.beginning_of_day, @end_date.end_of_day)
    scope = scope.joins(meter: :account).where(accounts: { id: @account_id }) if @account_id.present?
    scope = scope.joins(:meter).where(meters: { consumer_id: @consumer_id }) if @consumer_id.present?
    scope
  end

  def time_series_data
    readings = base_readings_scope.includes(:meter).order(:timestamp).to_a

    consumption_by_date = Hash.new(0)
    production_by_date = Hash.new(0)
    bank_by_date = Hash.new(0)

    readings.each do |reading|
      date = reading.timestamp.to_date
      value = reading.calculated_relative_value || 0

      case reading.meter.meter_type
      when "consumption"
        consumption_by_date[date] += value
      when "production"
        production_by_date[date] += value
      when "bank"
        bank_by_date[date] += value
      end
    end

    {
      consumption: (@start_date..@end_date).map { |date| [ date, consumption_by_date[date] ] },
      production: (@start_date..@end_date).map { |date| [ date, production_by_date[date] ] },
      bank: (@start_date..@end_date).map { |date| [ date, bank_by_date[date] ] }
    }
  end

  def calculate_totals
    readings = base_readings_scope.includes(:meter).to_a

    consumption = 0.0
    production = 0.0
    bank = 0.0

    readings.each do |reading|
      value = reading.calculated_relative_value || 0

      case reading.meter.meter_type
      when "consumption"
        consumption += value
      when "production"
        production += value
      when "bank"
        bank += value
      end
    end

    {
      consumption: consumption,
      production: production,
      bank: bank,
      net: consumption + production + bank
    }
  end

  def running_total_data
    readings = base_readings_scope
      .includes(:meter)
      .order(:timestamp)
      .to_a

    running_total = 0.0
    readings.map do |reading|
      value = reading.calculated_relative_value || 0
      running_total += value
      [ reading.timestamp, running_total ]
    end
  end
end
