# frozen_string_literal: true

require 'rack/test'
require 'artery/browser/app'

RSpec.describe Artery::Browser::App do
  include Rack::Test::Methods

  let(:app) { described_class.build }

  it 'serves the index page at the mount root' do
    get '/', {}, 'REQUEST_URI' => '/artery/'

    expect(last_response.status).to eq(200)
    expect(last_response.headers['content-type']).to eq('text/html;charset=utf-8')
    expect(last_response.body).to eq(described_class::INDEX_HTML)
  end

  it 'redirects the mount path without a trailing slash' do
    get '/', {}, 'REQUEST_URI' => '/artery'

    expect(last_response.status).to eq(302)
    expect(last_response.headers['Location']).to eq('/artery/')
  end

  it 'serves bundled static files' do
    get '/logo.svg'

    expect(last_response.status).to eq(200)
    expect(last_response.body).to include('<svg')
  end

  it 'lists subscriptions as JSON' do
    allow(Artery).to receive(:subscriptions).and_return({})

    get '/subscriptions'

    expect(last_response.status).to eq(200)
    expect(last_response.headers['content-type']).to eq('application/vnd.api+json')
    expect(JSON.parse(last_response.body)).to eq([])
  end

  it 'responds with 404 to unknown paths' do
    get '/unknown'

    expect(last_response.status).to eq(404)
  end
end
