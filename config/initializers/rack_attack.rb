# Rack::Attack — rate limiting & abuse protection
class Rack::Attack
  ### Throttle general traffic by IP (skip static assets) ###
  throttle("req/ip", limit: 300, period: 1.minute) do |req|
    req.ip unless req.path.start_with?("/assets", "/packs")
  end

  ### Protect the login endpoint ###
  throttle("logins/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.path == "/users/sign_in" && req.post?
  end

  ### Protect the JSON API ###
  throttle("api/ip", limit: 60, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/api/")
  end

  ### Custom throttled response ###
  self.throttled_responder = lambda do |request|
    retry_after = (request.env["rack.attack.match_data"] || {})[:period]
    [ 429, { "Content-Type" => "application/json", "Retry-After" => retry_after.to_s },
     [ { error: "Rate limit exceeded. Retry later." }.to_json ] ]
  end
end

Rails.application.config.middleware.use Rack::Attack
