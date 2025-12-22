class MetersController < ApplicationController
  before_action :set_meter, only: [ :show, :edit, :update, :destroy ]
  before_action :set_account, only: [ :index, :new, :create ]

  def index
    @meters = @account.meters.includes(:consumer)
  end

  def show
    @readings = @meter.readings.ordered_by_timestamp.limit(50)
  end

  def new
    @meter = @account.meters.new
    @consumers = Consumer.all
  end

  def create
    @meter = @account.meters.new(meter_params)

    if @meter.save
      respond_to do |format|
        format.html { redirect_to @meter, notice: "Meter was successfully created." }
        format.turbo_stream
      end
    else
      @consumers = Consumer.all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @consumers = Consumer.all
  end

  def update
    if @meter.update(meter_params)
      redirect_to @meter, notice: "Meter was successfully updated."
    else
      @consumers = Consumer.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    account = @meter.account
    @meter.destroy
    redirect_to account_meters_url(account), notice: "Meter was successfully deleted."
  end

  private

  def set_meter
    @meter = Meter.find(params[:id])
  end

  def set_account
    @account = Account.find(params[:account_id])
  end

  def meter_params
    params.require(:meter).permit(:name, :meter_type, :canonical, :consumer_id)
  end
end
