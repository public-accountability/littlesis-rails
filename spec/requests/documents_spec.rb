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
      expect(response.media_type).to eq 'text/html'
      expect(response.body).to include('id="document_name_error"')
      expect(response.body).to include('Name is too long (maximum is 255 characters)')
      expect(response.body).to include(long_name)
      expect(document.reload.name).to eq 'Short name'
    end

    it 'replaces the modal frame with the error for a turbo stream request' do
      patch document_path(document),
            params: { document: { name: long_name } },
            headers: { 'Accept' => 'text/vnd.turbo-stream.html, text/html, application/xhtml+xml' }

      expect(response).to have_http_status :unprocessable_entity
      expect(response.media_type).to eq 'text/vnd.turbo-stream.html'
      expect(response.body).to include(
        %(<turbo-stream action="replace" target="documents_edit_#{document.id}">)
      )
      expect(response.body).to include('document_name_error')
      expect(response.body).to include('Name is too long (maximum is 255 characters)')
      expect(document.reload.name).to eq 'Short name'
    end
  end
end
