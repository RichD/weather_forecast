require 'rails_helper'

RSpec.describe WeatherService, type: :service do
  let(:client) { instance_double(WeatherGovApi::Client) }
  let(:latitude) { 33.81393234 }
  let(:longitude) { -118.35344456 }

  before { allow(WeatherGovApi::Client).to receive(:new).and_return(client) }

  describe '#current' do
    subject(:result) { described_class.new.current(latitude:, longitude:) }

    before do
      allow(client).to receive(:current_weather).and_return(
        double(
          data: {
            'properties' => { 'temperature' => { 'value' => 20.0 } }
          }
        )
      )
    end

    it 'returns temperature in Fahrenheit' do
      expect(result[:status]).to eq(:success)
      expect(result[:temperature]).to eq(68.0)
    end

    it 'rounds coordinates to 4 decimal places' do
      expect(client)
        .to receive(:current_weather)
        .with(latitude: 33.8139, longitude: -118.3534)

      result
    end

    context 'when the api returns an error' do
      before do
        allow(client)
          .to receive(:current_weather)
          .and_raise(WeatherGovApi::ApiError)
      end

      it 'returns an error' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to eq('weather service unavailable')
      end
    end
  end

  describe '#forecast' do
    subject(:result) { described_class.new.forecast(latitude:, longitude:) }

    before do
      allow(client).to receive(:forecast).and_return(
        double(data: {
          'properties' => {
            'periods' => [
              { 'startTime' => '2026-02-22T06:00:00-08:00', 'temperature' => 62 },
              { 'startTime' => '2026-02-22T18:00:00-08:00', 'temperature' => 55 },
              { 'startTime' => '2026-02-23T06:00:00-08:00', 'temperature' => 65 }
            ]
          }
        })
      )
    end

    it 'returns temperatures grouped by date' do
      expect(result[:status]).to eq(:success)
      expect(result[:results]['2026-02-22']).to eq([ 62, 55 ])
      expect(result[:results]['2026-02-23']).to eq([ 65 ])
    end

    context 'when the api returns an error' do
      before do
        allow(client)
          .to receive(:forecast)
          .and_raise(WeatherGovApi::ApiError)
      end

      it 'returns an error' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to eq('weather service unavailable')
      end
    end
  end
end
