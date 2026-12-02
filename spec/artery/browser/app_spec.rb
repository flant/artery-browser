# frozen_string_literal: true

require 'rack/test'
require 'rack/lint'
require 'artery/browser/app'

RSpec.describe Artery::Browser::App do
  include Rack::Test::Methods

  let(:app) { Rack::Lint.new(described_class.build) }

  describe 'GET / with a trailing slash in the mount path' do
    before { get '/', {}, 'REQUEST_URI' => '/artery/' }

    it 'serves the index page' do
      expect(last_response.status).to eq(200)
      expect(last_response.headers['content-type']).to eq('text/html;charset=utf-8')
      expect(last_response.body).to eq(described_class::INDEX_HTML)
    end
  end

  describe 'GET / without a trailing slash in the mount path' do
    before { get '/', {}, 'REQUEST_URI' => '/artery' }

    it 'redirects to the path with the slash' do
      expect(last_response.status).to eq(302)
      expect(last_response.headers['location']).to eq('/artery/')
    end
  end

  describe 'GET a bundled static file' do
    before { get '/logo.svg' }

    it 'serves the file' do
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include('<svg')
    end
  end

  describe 'GET /subscriptions' do
    before do
      allow(Artery).to receive(:subscriptions).and_return({})
      get '/subscriptions'
    end

    it 'lists subscriptions as JSON' do
      expect(last_response.status).to eq(200)
      expect(last_response.headers['content-type']).to eq('application/vnd.api+json')
      expect(JSON.parse(last_response.body)).to eq([])
    end
  end

  describe 'PUT /listeners/:listener_id' do
    let(:info) { double('subscription info', update!: true) }
    let(:info_class) { double('subscription info class') }
    let(:listener) { double('listener', info: info) }

    before do
      allow(info).to receive(:with_lock).and_yield
      allow(info).to receive(:attributes).and_return('id' => 'a/b', 'latest_index' => 5)
      allow(info_class).to receive(:find).with('a/b').and_return(info)
      allow(Artery).to receive_messages(subscription_info_class: info_class,
                                        subscriptions: { 'bush.users' => [listener] })

      put '/listeners/a%2Fb', JSON.dump(latest_index: 7, other: 1), 'CONTENT_TYPE' => 'application/json'
    end

    it 'updates the latest index of the listener' do
      expect(info).to have_received(:update!).with('latest_index' => 7)
    end

    it 'responds with the listener id' do
      expect(last_response.status).to eq(200)
      expect(JSON.parse(last_response.body)).to eq('id' => 'a/b')
    end
  end

  describe 'GET an unknown path' do
    before { get '/unknown' }

    it 'responds with 404' do
      expect(last_response.status).to eq(404)
    end
  end
end
