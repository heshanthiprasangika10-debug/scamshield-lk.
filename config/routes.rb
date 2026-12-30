Rails.application.routes.draw do
  root "checks#index"
  post "/", to: "checks#index"
end
