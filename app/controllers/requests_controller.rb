# app/controllers/requests_controller.rb
class RequestsController < ApplicationController
  # Desabilita a verificação de CSRF Token para chamadas de API JSON (para simplificar o frontend JavaScript puro)
  # Em uma aplicação de produção com sessão/cookies, é crucial manter a proteção CSRF.
  skip_before_action :verify_authenticity_token, only: [:create]

  # POST /requests
  # Cria um novo pedido ou corrida
  def create
    @request = Request.new(request_params)

    if @request.save
      render json: @request, status: :created # Retorna 201 Created com os dados da solicitação
    else
      render json: { errors: @request.errors.full_messages }, status: :unprocessable_entity # Retorna 422 Unprocessable Entity com mensagens de erro
    end
  end

  # GET /requests
  # GET /requests?user_id=123
  # Consulta pedidos ou corridas de um usuário específico, ou todos se user_id não for fornecido
  def index
    if params[:user_id].present?
      # Encontra solicitações por user_id, ordenadas pela data de criação
      @requests = Request.where(user_id: params[:user_id]).order(created_at: :desc)
    else
      # Em um cenário real, você provavelmente não permitiria consultar todos os pedidos sem autenticação.
      # Para este exercício, permitiremos, mas seria uma boa área para melhoria.
      @requests = Request.all.order(created_at: :desc)
    end
    render json: @requests # Retorna as solicitações em formato JSON
  end

  private

  # Método para Strong Parameters, prevenindo atribuição em massa de parâmetros não seguros
  def request_params
    params.require(:request).permit(
      :user_id,
      :start_address,
      :destination_address,
      :item_description,
      :estimated_value,
      :request_type
    )
    # request_time é definido automaticamente no model ou pelo created_at do ActiveRecord
  end
end