# frozen_string_literal: true

# Copyright The OpenTelemetry Authors
#
# SPDX-License-Identifier: Apache-2.0

require 'test_helper'
require_relative '../../../../../lib/opentelemetry/instrumentation/rack'

describe OpenTelemetry::Instrumentation::Rack::Util::HttpServerMetrics do
  let(:described_class) { OpenTelemetry::Instrumentation::Rack::Util::HttpServerMetrics }
  let(:env) { { 'REQUEST_METHOD' => 'GET', 'rack.url_scheme' => 'https', 'SERVER_PROTOCOL' => 'HTTP/2' } }

  describe '.attributes' do
    it 'includes response attributes for a successful response' do
      _(described_class.attributes(env, 200, nil)).must_equal(
        'http.request.method' => 'GET',
        'url.scheme' => 'https',
        'network.protocol.version' => '2',
        'http.response.status_code' => 200
      )
    end

    it 'does not set error.type for a 4xx response' do
      _(described_class.attributes(env, 404, nil).key?('error.type')).must_equal false
    end

    it 'sets error.type to the status code for a 5xx response' do
      _(described_class.attributes(env, 500, nil)['error.type']).must_equal '500'
    end

    it 'prefers the error class over the status code' do
      _(described_class.attributes(env, 500, 'RuntimeError')['error.type']).must_equal 'RuntimeError'
    end

    it 'omits response attributes without a response' do
      attributes = described_class.attributes(env, nil, 'RuntimeError')
      _(attributes.key?('http.response.status_code')).must_equal false
      _(attributes['error.type']).must_equal 'RuntimeError'
    end

    it 'uses _OTHER for unknown methods' do
      _(described_class.attributes(env.merge('REQUEST_METHOD' => 'FOO'), 200, nil)['http.request.method']).must_equal '_OTHER'
    end

    it 'omits the protocol version when SERVER_PROTOCOL is missing' do
      _(described_class.attributes(env.except('SERVER_PROTOCOL'), 200, nil).key?('network.protocol.version')).must_equal false
    end
  end
end
