# spec/requests/requests_spec.rb
require 'rails_helper'
require 'capybara/rails'

RSpec.describe 'Requests API', type: :request do
  describe 'POST /requests (Criação de Pedido/Corrida)' do
    context 'com parâmetros válidos para entrega' do
      let(:valid_delivery_attributes) {
        {
          request: {
            user_id: 101,
            start_address: 'Rua do Limoeiro, 50',
            destination_address: 'Praça da Árvore, 30',
            item_description: 'Documentos confidenciais',
            estimated_value: 35.75,
            request_type: 'delivery'
          }
        }
      }

      it 'cria uma nova solicitação de entrega' do
        expect {
          post requests_path, params: valid_delivery_attributes, as: :json
        }.to change(Request, :count).by(1) # Verifica se um novo registro foi criado
        expect(response).to have_http_status(:created) # Verifica o status HTTP 201
        json_response = JSON.parse(response.body)
        expect(json_response['user_id']).to eq(101)
        expect(json_response['request_type']).to eq('delivery')
        expect(json_response['item_description']).to eq('Documentos confidenciais')
      end

      it 'retorna a solicitação criada em formato JSON' do
        post requests_path, params: valid_delivery_attributes, as: :json
        json_response = JSON.parse(response.body)
        expect(json_response).to include(
          'id' => an_instance_of(Integer),
          'user_id' => 101,
          'start_address' => 'Rua do Limoeiro, 50',
          'destination_address' => 'Praça da Árvore, 30',
          'item_description' => 'Documentos confidenciais',
          'estimated_value' => '35.75', # Decimal pode vir como string
          'request_type' => 'delivery'
        )
      end
    end

    context 'com parâmetros válidos para corrida' do
      let(:valid_ride_attributes) {
        {
          request: {
            user_id: 202,
            start_address: 'Estação de Metrô Central',
            destination_address: 'Shopping Eldorado',
            estimated_value: 78.90,
            request_type: 'ride'
          }
        }
      }

      it 'cria uma nova solicitação de corrida' do
        expect {
          post requests_path, params: valid_ride_attributes, as: :json
        }.to change(Request, :count).by(1)
        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['user_id']).to eq(202)
        expect(json_response['request_type']).to eq('ride')
        expect(json_response['item_description']).to be_nil # Corridas não devem ter descrição de item
      end
    end

    context 'com parâmetros inválidos' do
      let(:invalid_attributes) {
        {
          request: {
            user_id: nil, # Inválido: nulo
            start_address: '', # Inválido: vazio
            destination_address: 'Rua Y',
            estimated_value: 0, # Inválido: zero
            request_type: 'delivery',
            item_description: nil # Inválido para delivery
          }
        }
      }

      it 'não cria uma solicitação' do
        expect {
          post requests_path, params: invalid_attributes, as: :json
        }.to_not change(Request, :count) # Verifica que nenhum registro foi criado
        expect(response).to have_http_status(:unprocessable_entity) # Verifica status HTTP 422
        json_response = JSON.parse(response.body)
        expect(json_response['errors']).to include('User não pode ser nulo ou vazio')
        expect(json_response['errors']).to include('Start address não pode ser vazio')
        expect(json_response['errors']).to include('Estimated value deve ser maior que zero')
        expect(json_response['errors']).to include('Item description é obrigatório para pedidos de entrega')
      end

      it 'retorna erros em formato JSON' do
        post requests_path, params: invalid_attributes, as: :json
        json_response = JSON.parse(response.body)
        expect(json_response).to include('errors' => an_instance_of(Array))
      end
    end
  end

  describe 'GET /requests (Consulta de Pedidos/Corridas)' do
    # Cria alguns dados de teste antes de cada cenário de consulta
    before do
      Request.destroy_all # Garante que o banco de dados esteja limpo
      @request1 = Request.create!(user_id: 100, start_address: 'A', destination_address: 'B', estimated_value: 10.0, request_type: 'delivery', item_description: 'Produto X')
      @request2 = Request.create!(user_id: 200, start_address: 'C', destination_address: 'D', estimated_value: 20.0, request_type: 'ride')
      @request3 = Request.create!(user_id: 100, start_address: 'E', destination_address: 'F', estimated_value: 30.0, request_type: 'ride')
    end

    context 'quando user_id é fornecido' do
      it 'retorna apenas solicitações do usuário especificado' do
        get requests_path, params: { user_id: 100 }, as: :json
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response.count).to eq(2) # Espera 2 solicitações para o user_id 100
        expect(json_response.map { |req| req['user_id'] }.uniq).to eq([100])
        expect(json_response.first['id']).to eq(@request3.id) # Verifica ordenação por created_at:desc
      end

      it 'retorna array vazio se nenhum pedido for encontrado para o usuário' do
        get requests_path, params: { user_id: 999 }, as: :json
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response).to be_empty # Espera um array vazio
      end
    end

    context 'quando user_id não é fornecido' do
      it 'retorna todas as solicitações (com base na configuração atual do controller)' do
        get requests_path, as: :json
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response.count).to eq(3) # Espera todas as 3 solicitações criadas
      end
    end
  end
end