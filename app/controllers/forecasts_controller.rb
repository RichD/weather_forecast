# Handles address input, coordinates geocoding and weather lookups
class ForecastsController < ApplicationController
  before_action :set_address
  before_action :set_current
  before_action :set_forecast

  private

  def weather_client
    @weather_client ||= WeatherService.new
  end

  def set_address
    return unless params[:address].present?

    @address = AddressService.call(params[:address])

    if @address[:status] == :error
      flash.now[:alert] = @address[:message]
      render :index
    end
  end

  def set_current
    return if @address.nil?

    @current =
      weather_client.current(
        latitude: @address[:latitude],
        longitude: @address[:longitude]
      )
  end

  def set_forecast
    return if @address.nil?

    @forecast =
      weather_client.forecast(
        latitude: @address[:latitude],
        longitude: @address[:longitude]
      )
  end
end
