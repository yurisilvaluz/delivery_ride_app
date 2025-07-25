require 'rails_helper'

RSpec.describe Request, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end

# spec/models/request_spec.rb
require 'rails_helper'

RSpec.describe Request, type: :model do
  describe 'Validações de Dados' do
    # Cenário de sucesso para entrega
    it 'é válido com atributos válidos para uma entrega' do
      request = Request.new(
        user_id: 1,
        start_address: 'Rua das Flores, 100',
        destination_address: 'Av. do Bosque, 200',
        item_description: 'Livros e cadernos',
        estimated_value: 50.00,
        request_type: 'delivery'
      )
      expect(request).to be_valid
    end

    # Cenário de sucesso para corrida
    it 'é válido com atributos válidos para uma corrida sem descrição de item' do
      request = Request.new(
        user_id: 2,
        start_address: 'Aeroporto Internacional',
        destination_address: 'Hotel Urbano',
        estimated_value: 120.50,
        request_type: 'ride'
      )
      expect(request).to be_valid
    end

    # Validação de user_id
    it 'não é válido sem um user_id' do
      request = Request.new(user_id: nil)
      request.valid?
      expect(request.errors[:user_id]).to include('não pode ser nulo ou vazio')
    end

    # Validação de start_address
    it 'não é válido com endereço de partida vazio' do
      request = Request.new(start_address: '')
      request.valid?
      expect(request.errors[:start_address]).to include('não pode ser vazio')
    end

    # Validação de destination_address
    it 'não é válido com endereço de destino vazio' do
      request = Request.new(destination_address: '')
      request.valid?
      expect(request.errors[:destination_address]).to include('não pode ser vazio')
    end

    # Validação de estimated_value
    it 'não é válido se estimated_value for zero ou menor' do
      request_zero = Request.new(estimated_value: 0)
      request_zero.valid?
      expect(request_zero.errors[:estimated_value]).to include('deve ser maior que zero')

      request_negative = Request.new(estimated_value: -10.0)
      request_negative.valid?
      expect(request_negative.errors[:estimated_value]).to include('deve ser maior que zero')
    end

    # Validação condicional para item_description
    it 'não é válido para entrega sem descrição de item' do
      request = Request.new(
        user_id: 1,
        start_address: 'Origem',
        destination_address: 'Destino',
        estimated_value: 10.0,
        request_type: 'delivery',
        item_description: nil
      )
      request.valid?
      expect(request.errors[:item_description]).to include('é obrigatório para pedidos de entrega')
    end

    # Validação de request_type
    it 'não é válido com um tipo de solicitação inválido' do
      request = Request.new(request_type: 'invalid_type')
      request.valid?
      expect(request.errors[:request_type]).to include('invalid_type não é um tipo de solicitação válido')
    end

    # Validação de request_time (automático)
    it 'define request_time automaticamente se não for fornecido' do
      request = Request.create!(
        user_id: 1,
        start_address: 'A',
        destination_address: 'B',
        estimated_value: 10.0,
        request_type: 'ride'
      )
      expect(request.request_time).to be_present
      expect(request.request_time).to be_within(1.minute).of(Time.current)
    end
  end
end
