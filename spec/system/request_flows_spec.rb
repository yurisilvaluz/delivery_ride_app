# spec/system/request_flow_spec.rb
require 'rails_helper'
require 'capybara/rails'

RSpec.describe 'Fluxo de Solicitação (Frontend)', type: :system, js: true do # js: true ativa o driver JavaScript
  before do
    # O DatabaseCleaner já está configurado no rails_helper.rb
  end

  describe 'Criação de Pedido/Corrida' do
    it 'permite ao usuário criar uma nova solicitação de entrega com sucesso' do
      visit root_path # Navega para a página inicial

      # Preenche os campos do formulário
      fill_in 'Identificador do Usuário', with: 10
      select 'Entrega (iFood)', from: 'Tipo de Solicitação'
      fill_in 'Endereço de Coleta/Partida', with: 'Rua dos Sonhos, 1'
      fill_in 'Endereço de Entrega/Destino', with: 'Av. da Alegria, 2'
      fill_in 'Descrição dos Itens (apenas para Entrega)', with: 'Um bolo de chocolate'
      fill_in 'Valor Estimado', with: 85.50

      click_button 'Criar Solicitação' # Clica no botão de submissão

      # Verifica se a mensagem de sucesso aparece
      expect(page).to have_css('#createRequestMessage.success', text: 'Solicitação criada com sucesso!', wait: 5)
      # Verifica se o pedido foi realmente salvo no banco de dados
      expect(Request.last).to have_attributes(
        user_id: 10,
        request_type: 'delivery',
        item_description: 'Um bolo de chocolate'
      )
    end

    it 'permite ao usuário criar uma nova solicitação de corrida com sucesso' do
      visit root_path

      fill_in 'Identificador do Usuário', with: 20
      select 'Corrida (Uber)', from: 'Tipo de Solicitação'
      fill_in 'Endereço de Coleta/Partida', with: 'Ponto A'
      fill_in 'Endereço de Entrega/Destino', with: 'Ponto B'
      fill_in 'Valor Estimado', with: 30.25

      click_button 'Criar Solicitação'

      expect(page).to have_css('#createRequestMessage.success', text: 'Solicitação criada com sucesso!', wait: 5)
      expect(Request.last).to have_attributes(
        user_id: 20,
        request_type: 'ride',
        item_description: nil # Para corrida, a descrição do item deve ser nula
      )
    end

    it 'exibe mensagens de erro de validação do backend no frontend' do
      visit root_path

      # Tenta enviar o formulário com dados inválidos (campos vazios, valor zero, etc.)
      fill_in 'Identificador do Usuário', with: '' # Inválido
      select 'Entrega (iFood)', from: 'Tipo de Solicitação'
      fill_in 'Endereço de Coleta/Partida', with: '' # Inválido
      fill_in 'Endereço de Entrega/Destino', with: 'Destino Válido'
      fill_in 'Descrição dos Itens (apenas para Entrega)', with: '' # Inválido para entrega
      fill_in 'Valor Estimado', with: '0' # Inválido

      click_button 'Criar Solicitação'

      # Espera as mensagens de erro retornadas pelo backend e exibidas no frontend
      expect(page).to have_css('#createRequestMessage.error', wait: 5)
      error_message_text = find('#createRequestMessage').text
      expect(error_message_text).to include('User não pode ser nulo ou vazio')
      expect(error_message_text).to include('Start address não pode ser vazio')
      expect(error_message_text).to include('Estimated value deve ser maior que zero')
      expect(error_message_text).to include('Item description é obrigatório para pedidos de entrega')
    end

    it 'oculta/mostra o campo de descrição de itens de acordo com o tipo de solicitação' do
      visit root_path

      # Inicialmente, o campo de descrição deve estar oculto
      expect(page).to have_css('#itemDescriptionField', visible: :hidden)

      select 'Entrega (iFood)', from: 'Tipo de Solicitação'
      # Após selecionar 'Entrega', o campo deve estar visível
      expect(page).to have_css('#itemDescriptionField', visible: :visible)

      select 'Corrida (Uber)', from: 'Tipo de Solicitação'
      # Após selecionar 'Corrida', o campo deve estar oculto novamente
      expect(page).to have_css('#itemDescriptionField', visible: :hidden)
    end
  end

  describe 'Consulta de Pedidos/Corridas' do
    # Cria dados de teste no banco para serem consultados
    before do
      @req1 = Request.create!(user_id: 100, start_address: 'Rua A', destination_address: 'Rua B', estimated_value: 25.0, request_type: 'ride', created_at: 2.days.ago)
      @req2 = Request.create!(user_id: 100, start_address: 'Rua C', destination_address: 'Rua D', estimated_value: 50.0, request_type: 'delivery', item_description: 'Livros', created_at: 1.day.ago)
      @req3 = Request.create!(user_id: 200, start_address: 'Rua E', destination_address: 'Rua F', estimated_value: 15.0, request_type: 'ride') # Outro usuário
    end

    it 'permite ao usuário consultar seus pedidos e os exibe' do
      visit root_path

      fill_in 'Identificador do Usuário', with: 100
      click_button 'Consultar'

      # Verifica se os pedidos do usuário 100 são exibidos (espera 2 pedidos)
      expect(page).to have_css('#requestsUl li', count: 2, wait: 5)
      expect(page).to have_content("Usuário: 100")
      expect(page).to have_content("Tipo: Corrida")
      expect(page).to have_content("Tipo: Entrega")
      expect(page).to have_content("Livros")
      expect(page).to have_content("R$ 50,00")
      expect(page).to have_content("R$ 25,00")

      # Verifica que o pedido do outro usuário não é exibido
      expect(page).not_to have_content("Usuário: 200")

      # Verifica se a ordenação está correta (o mais recente primeiro)
      list_items = all('#requestsUl li')
      expect(list_items[0]).to have_content("ID: #{@req2.id}")
      expect(list_items[1]).to have_content("ID: #{@req1.id}")
    end

    it 'exibe mensagem quando nenhum pedido é encontrado para o usuário' do
      visit root_path

      fill_in 'Identificador do Usuário', with: 999 # Usuário que não existe
      click_button 'Consultar'

      expect(page).to have_css('#noRequestsFound', text: 'Nenhuma solicitação encontrada para este usuário.', visible: :visible, wait: 5)
      expect(page).not_to have_css('#requestsUl li') # Garante que a lista de resultados esteja vazia
    end

    it 'exibe mensagem de erro se o ID do usuário para consulta for inválido' do
      visit root_path

      fill_in 'Identificador do Usuário', with: '' # ID inválido
      click_button 'Consultar'

      expect(page).to have_css('#queryRequestMessage.error', text: 'Por favor, informe um Identificador de Usuário válido (número maior que zero) para consultar.', wait: 5)
      expect(page).not_to have_css('#requestsUl li')
    end
  end
end