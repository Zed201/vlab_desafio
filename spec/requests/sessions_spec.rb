require 'rails_helper'

RSpec.describe 'Sessions', type: :request do
  describe 'POST /login' do
    let!(:usuario) { Usuario.create(email: 'test@example.com', password: 'password') }

    context 'with valid credentials' do
      it 'returns a token' do
        post '/login', params: { email: 'test@example.com', password: 'password' }
        expect(response).to have_http_status(:ok)
        expect(json['token']).to be_present
      end
    end

    context 'with invalid credentials' do
      it 'returns an error' do
        post '/login', params: { email: 'test@example.com', password: 'wrong_password' }
        expect(response).to have_http_status(:unauthorized)
        expect(json['error']).to be_present
      end
    end
  end
end

def json
  JSON.parse(response.body)
end
