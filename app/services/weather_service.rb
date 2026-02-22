# Service that calls the weather.gov api for temperatures.
class WeatherService
  # Returns success hash with a temparature integer representing current temp in Fahrenheit.
  # @param latitude [Float] address latitude
  # @param longitude [Float] address longitude 
  def current(latitude:, longitude:)
    response = api_response(method: :current_weather, latitude:, longitude:)

    return response if response.is_a?(Hash) # not a WeatherGovApi object

    temperature = celsius_to_fahrenheit(
      response.data.dig('properties', 'temperature', 'value')
    )

    { status: :success, temperature: }
  end

  # Returns a success hash of dates each with an array of integers representing
  # high/low Fahrenheit temperatures for seven days including today, 14 periods
  # (day/night pairs). If it is late in the day local time, there might only be
  # a single integer for the current day and last day and will span eight dates.
  # @param latitude [Float] address latitude
  # @param longitude [Float] address longitude 
  def forecast(latitude:, longitude:)
    response = api_response(method: :forecast, latitude:, longitude:)

    return response if response.is_a?(Hash) # not a WeatherGovApi object

    results =
      response.data.dig('properties', 'periods').each_with_object({}) do |p, hash|
        date = Date.parse(p['startTime']).to_s
        hash[date] ||= []
        hash[date] << p['temperature']
      end

    { status: :success, results: }
  end

  private

  def weather_client
    @weather_client ||= WeatherGovApi::Client.new
  end

  def api_response(method:, latitude:, longitude:)
    response =
      weather_client.public_send(
        method,
        latitude: latitude.round(4),
        longitude: longitude.round(4)
      )

    Rails.logger.debug(
      [
        "WeatherService #{method} (#{latitude}, #{longitude}):",
        response.to_yaml
      ].join("\n")
    ) if ENV['DEBUG']

    response
  # https://github.com/JeffreyMPrice/weather_gov_api/blob/main/lib/weather_gov_api/api_errors.rb
  rescue WeatherGovApi::ApiError => e
    Rails.logger.error(
      "WeatherService #{method} error (#{latitude}, #{longitude}): #{e.class}: #{e.message}"
    )

    { status: :error, message: 'weather service unavailable' }
  end

  def celsius_to_fahrenheit(celsius)
    (celsius * 9.0 / 5) + 32
  end
end
