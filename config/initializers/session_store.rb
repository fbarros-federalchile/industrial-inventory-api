# frozen_string_literal: true

# Disable session storage for API-only applications
# This ensures Devise always uses JWT authentication and prevents
# accidental cookie-based authentication
Rails.application.config.session_store :disabled

