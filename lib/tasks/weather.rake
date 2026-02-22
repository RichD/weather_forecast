namespace :weather do
  def address_coords(address)
    geo = AddressService.call(address)
    
    if geo[:status] == :success
      [geo[:latitude], geo[:longitude]]
    else
      puts "[ERROR] #{geo[:message]}"
      exit
    end
  end

  desc 'current temperature'
  task :current, [:address] => :environment do |_, args|
    latitude, longitude = address_coords(args[:address])
    response = WeatherService.new.current(latitude:, longitude:)
    
    if response[:status] == :success
      puts "#{response[:temperature]}°F"
    else
      puts "[ERROR] #{response[:message]}"
    end
  end

  desc 'weather forecast'
  task :forecast, [:address] => :environment do |_, args|
    latitude, longitude = address_coords(args[:address])
    response = WeatherService.new.forecast(latitude:, longitude:)

    if response[:status] == :success
      response[:results].each do |date, temps|
        puts "#{date}: #{temps.join(' - ')}"
      end
    else
      puts "[ERROR] #{response[:message]}"
    end
  end
end
