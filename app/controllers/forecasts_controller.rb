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

  def cache_key(type = :current)
    "#{type}_#{@address[:zip_code]}" if
       @address&.dig(:status) == :success &&
       @address[:zip_code].present?
  end

  def set_current
    return if @address.nil?

    ckey = cache_key(:current)

    if ckey.present?
      cached = Rails.cache.read(ckey)
      @current = JSON.parse(cached, symbolize_names: true) if cached
      @cached_current = true if @current.present?
    end

    return if @cached_current

    @current =
      weather_client.current(
        latitude: @address[:latitude],
        longitude: @address[:longitude]
      )

    if @current[:status] == :success && ckey.present?
      Rails.cache.write(ckey, @current.to_json, expires_in: 30.minutes)
    end
  end

  def set_forecast
    return if @address.nil?

    ckey = cache_key(:forecast)

    if ckey.present?
      cached = Rails.cache.read(ckey)
      @forecast = JSON.parse(cached, symbolize_names: true) if cached
      @cached_forecast = true if @forecast.present?
    end

    return if @cached_forecast

    @forecast =
      weather_client.forecast(
        latitude: @address[:latitude],
        longitude: @address[:longitude]
      )

    if @forecast[:status] == :success && ckey.present?
      Rails.cache.write(ckey, @forecast.to_json, expires_in: 30.minutes)
    end
  end
end
