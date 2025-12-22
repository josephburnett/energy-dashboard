class ReadingsController < ApplicationController
  before_action :set_reading, only: [ :show, :edit, :update, :destroy ]
  before_action :set_meter, only: [ :index, :new, :create ]

  def index
    @readings = @meter.readings.ordered_by_timestamp
  end

  def show
  end

  def new
    @reading = @meter.readings.new(timestamp: Time.current, who: current_user.username)
  end

  def create
    @reading = @meter.readings.new(reading_params)

    if @reading.save
      respond_to do |format|
        format.html { redirect_to @reading.meter, notice: "Reading was successfully recorded." }
        format.turbo_stream
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @reading.update(reading_params)
      redirect_to @reading.meter, notice: "Reading was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    meter = @reading.meter
    @reading.destroy
    redirect_to meter, notice: "Reading was successfully deleted."
  end

  private

  def set_reading
    @reading = Reading.find(params[:id])
  end

  def set_meter
    @meter = Meter.find(params[:meter_id])
  end

  def reading_params
    params.require(:reading).permit(:timestamp, :value_abs, :value_rel, :who, :confidence)
  end
end
