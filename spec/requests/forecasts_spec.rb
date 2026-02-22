require "rails_helper"

RSpec.describe "Forecasts", type: :request do
  describe "GET /" do
    context "without an address" do
      it "returns http success" do
        get "/"
        expect(response).to have_http_status(:success)
      end
    end

    context "with a valid address" do
      let(:weather_service) { instance_double(WeatherService) }

      before do
        allow(AddressService).to receive(:call).and_return({
          status: :success,
          latitude: 33.8139,
          longitude: -118.3534,
          state: "California",
          zip_code: "90505"
        })

        allow(WeatherService).to receive(:new).and_return(weather_service)

        allow(weather_service).to receive(:current).and_return({
          status: :success,
          temperature: 68.0
        })

        allow(weather_service).to receive(:forecast).and_return({
          status: :success,
          results: { "2026-02-22" => [62, 55] }
        })
      end

      it "returns http success" do
        get "/", params: { address: "90505" }
        expect(response).to have_http_status(:success)
      end
    end

    context "with an invalid address" do
      before do
        allow(AddressService).to receive(:call).and_return({
          status: :error,
          message: "invalid address"
        })
      end

      it "returns http success" do
        get "/", params: { address: "xyz" }
        expect(response).to have_http_status(:success)
      end
    end
  end
end
