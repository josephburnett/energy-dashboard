class ConsumersController < ApplicationController
  before_action :set_consumer, only: [ :show, :edit, :update, :destroy ]

  def index
    @consumers = Consumer.includes(:meters).all
  end

  def show
    @meters = @consumer.meters.includes(:account)
  end

  def new
    @consumer = Consumer.new
  end

  def create
    @consumer = Consumer.new(consumer_params)

    if @consumer.save
      redirect_to @consumer, notice: "Consumer was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @consumer.update(consumer_params)
      redirect_to @consumer, notice: "Consumer was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @consumer.destroy
    redirect_to consumers_url, notice: "Consumer was successfully deleted."
  end

  private

  def set_consumer
    @consumer = Consumer.find(params[:id])
  end

  def consumer_params
    params.require(:consumer).permit(:name, properties: {})
  end
end
