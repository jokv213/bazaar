class JsonWebToken
  ALGO = "HS256".freeze

  def self.secret
    Rails.application.secret_key_base
  end

  def self.encode(payload, exp = 24.hours.from_now)
    JWT.encode(payload.merge(exp: exp.to_i), secret, ALGO)
  end

  def self.decode(token)
    body = JWT.decode(token, secret, true, algorithm: ALGO).first
    ActiveSupport::HashWithIndifferentAccess.new(body)
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end
end
