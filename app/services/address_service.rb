# Service that geocodes a US address string via the Geocoder gem.
class AddressService
  PERMITTED_COUNTRY = 'United States'

  class << self
    # Returns a hash with coordinates and location metadata on success,
    # or an error hash with a message on invalid address, non-US address,
    # or service failure.
    # @param address [String] city, "city, state", zip code, full address
    def call(address)
      return error_json if address.blank?

      search = geocoder_search(address)

      # geocoder doesn't throw exceptions on bad input
      return error_json if search.empty?

      result = search.first

      # peek at the response json
      Rails.logger.debug(result.to_yaml) if ENV['DEBUG']

      return error_json("#{result.country} forecasts are not supported") unless
        result.country == PERMITTED_COUNTRY

      success_json(result)

    # https://github.com/alexreisner/geocoder/blob/master/lib/geocoder/exceptions.rb
    # most errors inherit from Geocoder::Error which inherits from StandardError
    rescue Geocoder::LookupTimeout, Geocoder::Error => e
      Rails.logger.error(
        "AddressService error [address: #{address}]: #{e.class}: #{e.message}"
      )

      error_json('geocoding service unavailable')
    end

    private

    def success_json(result)
      {
        status: :success,
        latitude: result.coordinates.first,
        longitude: result.coordinates.last,
        state: result.state,
        zip_code: result.postal_code
      }
    end

    def error_json(message = 'invalid address')
      { status: :error, message: }
    end

    def geocoder_search(address)
      # otherwise geocoder returns Estonia for 90505
      return Geocoder.search("#{address}, USA") if address.match?(/^\d{5}$/)

      Geocoder.search(address)
    end
  end
end
