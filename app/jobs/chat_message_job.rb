class ChatMessageJob < ApplicationJob
  queue_as :default

  def perform(code_review_id)
    code_review = CodeReview.find(code_review_id)
    assistant_service = CodeReviewAssistantService.new(code_review)

    # Generate the assistant's response (user message is already in DB)
    assistant_service.respond

    # The service persisted the assistant message — find it to broadcast
    assistant_message = code_review.messages.where(role: "assistant").order(created_at: :desc).first

    # Remove the thinking indicator and append the real response
    Turbo::StreamsChannel.broadcast_remove_to(
      "code_review_#{code_review.id}_chat",
      target: "chat_thinking"
    )

    Turbo::StreamsChannel.broadcast_append_to(
      "code_review_#{code_review.id}_chat",
      target: "chat_messages",
      partial: "code_review_messages/message",
      locals: { message: assistant_message }
    )
  rescue StandardError => e
    Rails.logger.error("[ChatMessageJob] #{e.class}: #{e.message}\n#{e.backtrace&.first(5)&.join("\n")}")

    # Remove thinking indicator
    Turbo::StreamsChannel.broadcast_remove_to(
      "code_review_#{code_review_id}_chat",
      target: "chat_thinking"
    )

    # Show error message
    Turbo::StreamsChannel.broadcast_append_to(
      "code_review_#{code_review_id}_chat",
      target: "chat_messages",
      html: '<div class="chat-message chat-error"><div class="chat-bubble">Sorry, something went wrong processing your question. Please try again.</div></div>'
    )
  end
end
