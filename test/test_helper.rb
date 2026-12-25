ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"

# 테스트 중 업로드된 파일 정리 (저장 위치는 config/initializers/carrierwave.rb)
Minitest.after_run { FileUtils.rm_rf(Rails.root.join("tmp/test_public")) }

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end

module ProductionEnvHelper
  # 운영 환경에서만 타는 로봇 확인(Turnstile) 분기를 테스트할 때 사용
  def in_production(controller, turnstile:)
    # 업로더는 로드 시점의 환경으로 저장소를 정하므로, 환경을 바꾸기 전에 미리 로드
    Rails.autoloaders.main.eager_load_dir(Rails.root.join("app/uploaders"))

    original_env = Rails.env
    controller.define_method(:verify_turnstile) { turnstile }
    Rails.env = "production"
    yield
  ensure
    Rails.env = original_env
    controller.remove_method(:verify_turnstile)
  end
end

ActionDispatch::IntegrationTest.include ProductionEnvHelper
ActionDispatch::IntegrationTest.include SessionTestHelper
