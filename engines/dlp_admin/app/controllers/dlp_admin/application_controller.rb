# frozen_string_literal: true

module DlpAdmin
  class ApplicationController < ::ApplicationController
    layout "application"

    # The shared layout uses main app route helpers (e.g. home_path).
    # Inside the engine those don't exist, so fall back to main_app for them.
    helper do
      def method_missing(name, *args, **kwargs, &block)
        if main_app_route_helper?(name)
          main_app.public_send(name, *args, **kwargs, &block)
        else
          super
        end
      end

      def respond_to_missing?(name, include_private = false)
        main_app_route_helper?(name) || super
      end

      private

      def main_app_route_helper?(name)
        name.to_s.end_with?("_path", "_url") && main_app.respond_to?(name)
      end
    end
  end
end
