describe 'document requests', type: :request do
  let(:user) { create_editor }
  let(:document) { create(:document, name: 'Short name') }

  before { login_as(user, scope: :user) }
  after { logout(:user) }

  describe 'updating a source name that is too long' do
    let(:long_name) { 'a' * 256 }

    it 'shows the model validation error on the name field and does not save' do
      patch document_path(document), params: { document: { name: long_name } }

      expect(response).to have_http_status :unprocessable_entity
      expect(response.body).to include('id="document_name_error"')
      expect(response.body).to include('Name is too long (maximum is 255 characters)')
      expect(response.body).to include(long_name)
      expect(document.reload.name).to eq 'Short name'
    end
  end
end
