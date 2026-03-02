class TokenService
  ACCESS_TOKEN_EXPIRY = 15.minutes
  REFRESH_TOKEN_EXPIRY = 30.days
  ALGORITHM = "HS256"

  class << self
    def encode(user_id)
      payload = {
        user_id: user_id,
        exp: ACCESS_TOKEN_EXPIRY.from_now.to_i,
        iat: Time.current.to_i
      }
      JWT.encode(payload, secret_key, ALGORITHM)
    end

    def decode(token)
      decoded = JWT.decode(token, secret_key, true, { algorithm: ALGORITHM })
      decoded.first.symbolize_keys
    rescue JWT::ExpiredSignature
      raise AuthenticationError, "Token has expired"
    rescue JWT::DecodeError
      raise AuthenticationError, "Invalid token"
    end

    def create_refresh_token(user, request = nil)
      raw_token = SecureRandom.hex(32)
      digest = Digest::SHA256.hexdigest(raw_token)

      user.refresh_tokens.create!(
        token_digest: digest,
        expires_at: REFRESH_TOKEN_EXPIRY.from_now,
        ip_address: request&.remote_ip,
        user_agent: request&.user_agent
      )

      raw_token
    end

    def refresh(raw_token)
      digest = Digest::SHA256.hexdigest(raw_token)
      token = RefreshToken.active.find_by(token_digest: digest)

      raise AuthenticationError, "Invalid refresh token" unless token

      token.revoke!

      user = token.user
      new_access_token = encode(user.id)
      new_refresh_token = create_refresh_token(user)

      { access_token: new_access_token, refresh_token: new_refresh_token }
    end

    def revoke(raw_token)
      digest = Digest::SHA256.hexdigest(raw_token)
      token = RefreshToken.find_by(token_digest: digest)
      token&.revoke!
    end

    def revoke_all(user)
      user.refresh_tokens.active.update_all(revoked_at: Time.current)
    end

    private

    def secret_key
      ENV.fetch("JWT_SECRET_KEY") { Rails.application.secret_key_base }
    end
  end
end
