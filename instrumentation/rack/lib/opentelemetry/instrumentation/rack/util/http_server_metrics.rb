# frozen_string_literal: true

# Copyright The OpenTelemetry Authors
#
# SPDX-License-Identifier: Apache-2.0

module OpenTelemetry
  module Instrumentation
    module Rack
      module Util
        # Builds attributes for the stable `http.server.request.duration` metric
        # @api private
        module HttpServerMetrics
          KNOWN_METHODS = %w[CONNECT DELETE GET HEAD OPTIONS PATCH POST PUT TRACE].freeze
          SERVER_ERROR_RANGE = (500..599)

          # @param env [Hash] the Rack env
          # @param status [Integer, nil] the response status, if a response was produced
          # @param error_type [String, nil] the class name of a raised error, if any
          # @return [Hash] the metric attributes
          def self.attributes(env, status, error_type)
            method = env['REQUEST_METHOD']
            attributes = {
              'http.request.method' => KNOWN_METHODS.include?(method) ? method : '_OTHER',
              'url.scheme' => env['rack.url_scheme']
            }

            protocol = env['SERVER_PROTOCOL']
            attributes['network.protocol.version'] = protocol.delete_prefix('HTTP/') if protocol&.start_with?('HTTP/')

            if status
              attributes['http.response.status_code'] = status
              error_type ||= status.to_s if SERVER_ERROR_RANGE.cover?(status)
            end
            attributes['error.type'] = error_type if error_type
            attributes
          end

          # @return [Float] a monotonic timestamp in seconds
          def self.now
            Process.clock_gettime(Process::CLOCK_MONOTONIC)
          end
        end
      end
    end
  end
end
