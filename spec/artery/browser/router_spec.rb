# frozen_string_literal: true

require 'rack'
require 'artery/browser'

RSpec.describe Artery::Browser::Router do
  subject(:router) { described_class.new }

  def request(method, path)
    Rack::Request.new(Rack::MockRequest.env_for(path, method: method))
  end

  it 'passes unescaped named segments and query params to the handler' do
    router.add_route('PUT', '/listeners/:listener_id') { |params, _request| params }

    expect(router.handle(request('PUT', '/listeners/a%20b?force=1'))).to eq('listener_id' => 'a b', 'force' => '1')
  end

  it 'raises NoMatch when no route fits' do
    router.add_route('GET', '/subscriptions') { |_params, _request| :ok }

    expect { router.handle(request('PUT', '/subscriptions')) }.to raise_error(described_class::NoMatch)
  end
end
