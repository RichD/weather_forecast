namespace :weather do
  def address_coords(address)
    geo = AddressService.call(address)
    
    if geo[:status] == :success
      [geo[:latitude].round(4), geo[:longitude].round(4)]
    else
      puts "[ERROR] #{geo[:message]}"
      exit
    end
  end

  def celsius_to_fahrenheit(celsius)
    (celsius * 9.0 / 5) + 32
  end

  desc 'current temperature'
  task :current, [:address] => :environment do |_, args|
    latitude, longitude = address_coords(args[:address])
    response = WeatherGovApi::Client.new.current_weather(latitude:, longitude:)
    Rails.logger.debug(response.to_yaml) if ENV['DEBUG']

    temp =
      celsius_to_fahrenheit(
        response.data.dig('properties', 'temperature', 'value')
      )

    puts "#{temp}°F"
  end

  desc 'weather forecast'
  task :forecast, [:address] => :environment do |_, args|
    latitude, longitude = address_coords(args[:address])
    response = WeatherGovApi::Client.new.forecast(latitude:, longitude:)
    Rails.logger.debug(response.to_yaml) if ENV['DEBUG']

    periods =
      response.data.dig('properties', 'periods').each_with_object({}) do |p, hash|
        date = Date.parse(p['startTime']).to_s
        hash[date] ||= []
        hash[date] << p['temperature']
      end

    periods.each do |date, temps|
      # late in the day you will only get one temp
      # if high temp is really needed get historical weather data
      puts "#{date}: #{temps.join(' - ')}"
    end
  end
end
