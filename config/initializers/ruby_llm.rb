RubyLLM.configure do |config|
  config.openrouter_api_key = ENV["OPENROUTER_API_KEY"]
  config.default_model = "deepseek/deepseek-v4-flash"
  config.use_new_acts_as = true
  config.model_registry_class = "Ai::Model"
end
