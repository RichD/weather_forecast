require 'rails_helper'

RSpec.describe AddressService, type: :service do
  describe '.call' do
    subject(:result) { described_class.call(address) }

    context 'valid address with zip' do
      before do
        allow(Geocoder).to receive(:search).and_return(
          [
            double(
              coordinates: [ 33.8139324, -118.3534432 ],
              postal_code: '90505',
              state: 'California',
              country: 'United States'
            )
          ]
        )
      end

      let(:address) { 'Torrance, CA 90505' }

      it 'returns success, coordinates, and zip' do
        expect(result[:status]).to eq(:success)
        expect(result[:latitude]).to eq(33.8139324)
        expect(result[:longitude]).to eq(-118.3534432)
        expect(result[:zip_code]).to eq('90505')
      end
    end

    context 'city only' do
      before do
        allow(Geocoder).to receive(:search).and_return(
          [
            double(
              coordinates: [ 41.85, -87.65 ],
              postal_code: nil,
              state: 'Illinois',
              country: 'United States'
            )
          ]
        )
      end

      let(:address) { 'Chicago' }

      it 'returns success with state and nil zip' do
        expect(result[:status]).to eq(:success)
        expect(result[:state]).to eq('Illinois')
        expect(result[:zip_code]).to be_nil
      end
    end

    context 'zip code only' do
      before do
        allow(Geocoder).to receive(:search).and_return(
          [
            double(
              coordinates: [ 33.8139, -118.3534 ],
              postal_code: '90505',
              state: 'California',
              country: 'United States'
            )
          ]
        )
      end

      let(:address) { '90505' }

      it 'returns success with coordinates, state, and zip' do
        expect(result[:status]).to eq(:success)
        expect(result[:state]).to eq('California')
        expect(result[:zip_code]).to eq('90505')
      end

      it 'searches with USA appended for zip-only input' do
        expect(Geocoder).to receive(:search).with('90505, USA')
        result
      end
    end

    context 'blank address' do
      let(:address) { ' ' }

      it 'returns an error' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to include('invalid')
      end
    end

    context 'non-US address' do
      before do
        allow(Geocoder).to receive(:search).and_return(
          [
            double(
              coordinates: [ 51.5074, -0.1278 ],
              postal_code: nil,
              state: nil,
              country: 'United Kingdom'
            )
          ]
        )
      end

      let(:address) { 'London' }

      it 'returns an error' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to include('not supported')
      end
    end

    context 'service timeout' do
      before do
        allow(Geocoder).to receive(:search).and_raise(Geocoder::LookupTimeout)
      end 

      let(:address) { 'Address' }

      it 'returns an error' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to eq('geocoding service unavailable')
      end
    end

    context 'non-timeout error' do
      before do
        allow(Geocoder).to receive(:search).and_raise(Geocoder::Error)
      end 

      let(:address) { 'Address' }

      it 'returns an error' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to eq('geocoding service unavailable')
      end
    end
  end
end
