# app/models/request.rb
class Request < ApplicationRecord
  validates :user_id, presence: { message: "não pode ser nulo ou vazio" }
  validates :start_address, presence: { message: "não pode ser vazio" }
  validates :destination_address, presence: { message: "não pode ser vazio" }
  validates :estimated_value, numericality: { greater_than: 0, message: "deve ser maior que zero" }
  validates :request_type, presence: true, inclusion: { in: %w[delivery ride], message: "%{value} não é um tipo de solicitação válido" }

  # Validação condicional: item_description é obrigatório apenas para pedidos de entrega
  validates :item_description, presence: { message: "é obrigatório para pedidos de entrega" },
                               if: -> { request_type == 'delivery' }

  # Hook para definir request_time como o tempo atual se não for fornecido
  before_create :set_request_time

  private

  def set_request_time
    self.request_time = Time.current if request_time.nil?
  end
end