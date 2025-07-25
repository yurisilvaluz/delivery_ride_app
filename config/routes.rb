# config/routes.rb
Rails.application.routes.draw do
  get "pages/home"
  # Define a rota raiz para a página inicial do frontend
  root 'pages#home'

  # Define rotas RESTful para as ações de criação e listagem de requests
  resources :requests, only: [:create, :index]

  # Exemplo de uma rota mais explícita para consulta por user_id, se preferir
  # get '/requests/user_requests', to: 'requests#index'
end