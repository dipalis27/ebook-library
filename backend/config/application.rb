require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"

Bundler.require(*Rails.groups)

module EbookLibrary
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = true
    config.active_storage.variant_processor = :mini_magick

    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins ENV.fetch("FRONTEND_ORIGIN", "*")
        resource "/api/*",
                 headers: :any,
                 methods: %i[get post delete options],
                 expose: %w[Content-Disposition Content-Type]
      end
    end
  end
end
