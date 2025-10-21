require 'swagger_helper'

RSpec.describe 'Users API', type: :request do
  path '/usuarios' do
    get('list users') do
      tags 'Users'
      produces 'application/json'

      response(200, 'successful') do
        run_test! do |response|
          expect(response.status).to eq(200)
        end
      end
    end
  end
end

