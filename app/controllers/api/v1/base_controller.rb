module Api
  module V1
    # JSON API: no sessions, no CSRF, one place that maps exceptions to HTTP.
    class BaseController < ActionController::API
      rescue_from ActiveRecord::RecordNotFound do
        render_error "NOT_FOUND", "Resource not found", :not_found
      end
      rescue_from ActionController::ParameterMissing do |e|
        render_error "BAD_REQUEST", e.message, :bad_request
      end
      rescue_from ActiveRecord::RecordInvalid do |e|
        render json: { code: "VALIDATION_FAILED", message: "Validation failed", errors: e.record.errors.to_hash }, status: :unprocessable_entity
      end
      rescue_from ActiveRecord::RecordNotDestroyed, ActiveRecord::DeleteRestrictionError do
        render_error "CONFLICT", "Resource has dependent records", :conflict
      end
      rescue_from Stock::Errors::Base do |e|
        render_error e.code, e.message, :unprocessable_entity
      end

      private

      def render_error(code, message, status)
        render json: { code: code, message: message }, status: status
      end
    end
  end
end
