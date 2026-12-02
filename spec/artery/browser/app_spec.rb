# frozen_string_literal: true

require 'rack/test'
require 'artery/browser/app'

RSpec.describe Artery::Browser::App do
  include Rack::Test::Methods

  # Rack::Lint checks every response against the spec of the rack version in use.
  let(:app) { Rack::Lint.new(described_class.build) }

  it 'serves the index page' do
    get '/', {}, 'REQUEST_URI' => '/artery/'

    expect(last_response.status).to eq 200
    expect(last_response.headers['content-type']).to include 'text/html'
    expect(last_response.body).to eq described_class::INDEX_HTML
  end

  it 'redirects to the path with a trailing slash' do
    get '/', {}, 'REQUEST_URI' => '/artery'

    expect(last_response.status).to eq 302
    expect(last_response.headers['location']).to eq '/artery/'
  end

  it 'serves static assets' do
    get '/logo.svg'

    expect(last_response.status).to eq 200
    expect(last_response.body).to include '<svg'
  end

  it 'lists subscriptions' do
    route = instance_double(
      'Artery::Routing::URI',
      to_s: 'bush.user.update', service: 'bush', model: 'user', action: 'update', plural: 'users'
    )
    info = instance_double('Artery::SubscriptionInfo', attributes: { 'id' => 1, 'latest_index' => 5 })
    listener = instance_double(
      'Artery::Subscription', info: info, source?: false, latest_outgoing_message_index: 7
    )
    allow(Artery).to receive(:subscriptions).and_return(route => [listener])

    get '/subscriptions'

    expect(last_response.status).to eq 200
    expect(JSON.parse(last_response.body)).to eq [
      {
        'path' => 'bush.user.update', 'service' => 'bush', 'model' => 'user', 'action' => 'update',
        'plural' => 'users',
        'listeners' => [{ 'id' => 1, 'latest_index' => 5, 'source' => false, 'latest_outgoing_message_index' => 7 }]
      }
    ]
  end

  it 'responds with 404 to an unknown path' do
    get '/unknown'

    expect(last_response.status).to eq 404
  end
end
