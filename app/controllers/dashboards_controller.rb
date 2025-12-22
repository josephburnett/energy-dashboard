class DashboardsController < ApplicationController
  def net_zero
    @accounts = Account.all
    @consumers = Consumer.all

    @selected_account_id = params[:account_id]
    @selected_consumer_id = params[:consumer_id]
    @start_date = params[:start_date]&.to_date || 1.year.ago.to_date
    @end_date = params[:end_date]&.to_date || Date.current

    @net_zero_data = NetZeroCalculator.new(
      account_id: @selected_account_id,
      consumer_id: @selected_consumer_id,
      start_date: @start_date,
      end_date: @end_date
    ).calculate
  end

  def usage_intensity
    @consumers = Consumer.all
    @property_options = [ "square_feet", "occupants", "operating_hours" ]

    @selected_property = params[:property] || "square_feet"
    @start_date = params[:start_date]&.to_date || 1.year.ago.to_date
    @end_date = params[:end_date]&.to_date || Date.current

    @intensity_data = UsageIntensityCalculator.new(
      property: @selected_property,
      start_date: @start_date,
      end_date: @end_date
    ).calculate
  end
end
