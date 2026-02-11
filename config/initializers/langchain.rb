if ENV["AZURE_OPENAI_API_KEY"].present?
  azure_uri_base = "#{ENV.fetch('AZURE_OPENAI_ENDPOINT')}/openai/deployments/#{ENV.fetch('AZURE_OPENAI_DEPLOYMENT')}"

  LANGCHAIN_LLM = Langchain::LLM::Azure.new(
    api_key: ENV.fetch("AZURE_OPENAI_API_KEY"),
    llm_options: {
      api_type: :azure,
      uri_base: azure_uri_base,
      api_version: ENV.fetch("AZURE_OPENAI_API_VERSION", "2024-02-15-preview")
    },
    default_options: {
      chat_model: ENV.fetch("AZURE_OPENAI_DEPLOYMENT"),
      temperature: 0.3
    }
  )
else
  LANGCHAIN_LLM = nil
  Rails.logger.warn("AZURE_OPENAI_API_KEY not set — LangChain LLM is unavailable")
end
