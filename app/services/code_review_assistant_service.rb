class CodeReviewAssistantService
  def initialize(code_review)
    @code_review = code_review
    @assistant = Langchain::Assistant.new(
      llm: LANGCHAIN_LLM,
      instructions: build_instructions
    )

    # Reload entire conversation history (including the latest user message)
    load_conversation_history
  end

  # Generate a response to the latest user message in the conversation.
  # Expects the user message to ALREADY be saved in the database.
  # Returns the assistant's reply text.
  def respond
    raise "LangChain LLM is not configured" if LANGCHAIN_LLM.nil?
    raise "Code review is not completed yet" unless @code_review.completed?

    # Ensure conversation is seeded with the initial review context
    seed_initial_context! unless @code_review.conversation_started?

    # Run the assistant — it already has all messages loaded, including the latest user question
    response = @assistant.run!
    assistant_reply = extract_reply

    # Persist the assistant's response to the database
    @code_review.messages.create!(
      role: "assistant",
      content: assistant_reply
    )

    assistant_reply
  rescue StandardError => e
    Rails.logger.error("[CodeReviewAssistantService] #{e.class}: #{e.message}")
    raise
  end

  # Seed the conversation with the original code + review for context.
  # Called automatically for reviews that were completed before Phase 4.
  def seed_initial_context!
    return if @code_review.conversation_started?

    @code_review.messages.create!(
      role: "user",
      content: build_initial_user_message
    )

    @code_review.messages.create!(
      role: "assistant",
      content: @code_review.feedback
    )

    # Reload so the assistant has the seeded context
    @assistant.clear_messages!
    load_conversation_history
  end

  private

  def build_instructions
    <<~INSTRUCTIONS
      You are an expert #{@code_review.language} code reviewer and programming mentor.

      You previously reviewed the user's code and provided detailed feedback.
      Now the user may ask follow-up questions about the review. Your role is to:

      1. Explain specific issues in more detail when asked
      2. Show corrected/improved versions of the code
      3. Explain WHY something is a problem (not just WHAT)
      4. Suggest alternative approaches or patterns
      5. Answer general programming questions in the context of the reviewed code

      Guidelines:
      - Be concise but thorough
      - Use code examples when helpful
      - Reference specific line numbers from the original code when relevant
      - If the user asks about something not in the original review, still try to help
      - Format code blocks with the appropriate language identifier
    INSTRUCTIONS
  end

  def build_initial_user_message
    <<~MESSAGE
      Please review my #{@code_review.language} code:

      ```#{@code_review.language}
      #{@code_review.code}
      ```
    MESSAGE
  end

  def load_conversation_history
    @code_review.messages.chronological.each do |msg|
      @assistant.add_message(role: msg.role, content: msg.content)
    end
  end

  def extract_reply
    last_message = @assistant.messages.last
    if last_message.respond_to?(:content)
      last_message.content
    else
      last_message.to_s
    end
  end
end
