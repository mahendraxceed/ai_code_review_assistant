class CodeReviewService
  def initialize(code_review)
    @code_review = code_review
  end

  def call
    raise "LangChain LLM is not configured" if LANGCHAIN_LLM.nil?

    @code_review.processing!

    parser = CodeReviewPrompt.parser
    language = @code_review.language

    # Build system message with few-shot examples
    system_instructions = CodeReviewPrompt::SYSTEM_TEMPLATE.format(language: language)
    few_shot_examples = CodeReviewPrompt.few_shot_prompt(language).format
    system_message = "#{system_instructions}\n\n#{few_shot_examples}"

    user_message = CodeReviewPrompt::USER_TEMPLATE.format(
      language: language,
      code: @code_review.code,
      format_instructions: parser.get_format_instructions
    )

    response = LANGCHAIN_LLM.chat(
      messages: [
        { role: "system", content: system_message },
        { role: "user", content: user_message }
      ]
    )

    raw_output = response.chat_completion
    structured = parse_response(raw_output, parser)

    @code_review.update!(
      feedback: raw_output,
      structured_feedback: structured,
      overall_score: structured["overall_score"]&.to_i,
      prompt_tokens: response.prompt_tokens,
      completion_tokens: response.completion_tokens,
      total_tokens: response.total_tokens,
      status: :completed
    )

    # Seed conversation memory with the initial code + review exchange
    seed_conversation_history(raw_output)
  rescue StandardError => e
    @code_review.update!(
      feedback: "Review failed: #{e.message}",
      status: :failed
    )
    Rails.logger.error("[CodeReviewService] #{e.class}: #{e.message}")
  end

  private

  def seed_conversation_history(review_feedback)
    @code_review.messages.create!(
      role: "user",
      content: "Please review my #{@code_review.language} code:\n\n```#{@code_review.language}\n#{@code_review.code}\n```"
    )

    @code_review.messages.create!(
      role: "assistant",
      content: review_feedback
    )
  rescue StandardError => e
    Rails.logger.warn("[CodeReviewService] Failed to seed conversation: #{e.message}")
  end

  def parse_response(raw_output, parser)
    parser.parse(raw_output)
  rescue Langchain::OutputParsers::OutputParserException => e
    Rails.logger.warn("[CodeReviewService] Output parse failed, trying auto-fix: #{e.message}")
    fix_parser = CodeReviewPrompt.fix_parser(LANGCHAIN_LLM)
    fix_parser.parse(raw_output)
  rescue StandardError => e
    Rails.logger.warn("[CodeReviewService] Structured parse failed entirely: #{e.message}")
    { "overall_score" => nil, "summary" => raw_output }
  end
end
