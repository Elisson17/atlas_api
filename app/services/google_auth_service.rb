class GoogleAuthService
  class InvalidTokenError < StandardError; end

  class << self
    def verify(id_token)
      validator = GoogleIDToken::Validator.new
      payload = validator.check(id_token, ENV.fetch("GOOGLE_CLIENT_ID"))

      {
        uid: payload["sub"],
        email: payload["email"],
        first_name: payload["given_name"],
        last_name: payload["family_name"],
        avatar_url: payload["picture"],
        email_verified: payload["email_verified"]
      }
    rescue GoogleIDToken::ValidationError => e
      raise InvalidTokenError, e.message
    end

    def find_or_create_user(google_data)
      user = User.find_by(provider: "google_oauth2", uid: google_data[:uid])
      return user if user

      user = User.find_by(email: google_data[:email])

      if user
        user.update!(
          provider: "google_oauth2",
          uid: google_data[:uid],
          google_connected: true,
          confirmed_at: user.confirmed_at || Time.current
        )
        return user
      end

      User.create!(
        email: google_data[:email],
        first_name: google_data[:first_name] || "User",
        last_name: google_data[:last_name] || "",
        username: generate_username(google_data[:email]),
        password: Devise.friendly_token(32),
        provider: "google_oauth2",
        uid: google_data[:uid],
        google_connected: true,
        confirmed_at: Time.current
      )
    end

    def connect(user, id_token)
      google_data = verify(id_token)

      existing = User.where(provider: "google_oauth2", uid: google_data[:uid])
                     .where.not(id: user.id).exists?
      raise InvalidTokenError, "Google account already linked to another user" if existing

      user.update!(
        provider: "google_oauth2",
        uid: google_data[:uid],
        google_connected: true
      )
    end

    def disconnect(user)
      raise InvalidTokenError, "Cannot disconnect Google if it's the only auth method" if user.encrypted_password.blank?

      user.update!(provider: nil, uid: nil, google_connected: false)
    end

    private

    def generate_username(email)
      base = email.split("@").first.gsub(/[^a-zA-Z0-9_]/, "")
      base = base[0..20]
      username = base

      counter = 1
      while User.exists?(username: username)
        username = "#{base}#{counter}"
        counter += 1
      end

      username
    end
  end
end
