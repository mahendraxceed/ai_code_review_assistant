class CodeReviewMessagesController < ApplicationController
  before_action :set_code_review

  def create
    question = params[:message]&.strip

    if question.blank?
      head :unprocessable_entity
      return
    end

    unless @code_review.completed?
      head :unprocessable_entity
      return
    end

    # Create the user message immediately so it appears in the UI
    user_message = @code_review.messages.create!(role: "user", content: question)

    # Broadcast the user message to the chat stream
    broadcast_message(user_message)

    # Broadcast a typing/thinking indicator
    broadcast_thinking

    # Process the AI response in the background
    ChatMessageJob.perform_later(@code_review.id)

    head :ok
  end

  private

  def set_code_review
    @code_review = CodeReview.find(params[:code_review_id])
  end

  def broadcast_message(message)
    Turbo::StreamsChannel.broadcast_append_to(
      "code_review_#{@code_review.id}_chat",
      target: "chat_messages",
      partial: "code_review_messages/message",
      locals: { message: message }
    )
  end

  def broadcast_thinking
    Turbo::StreamsChannel.broadcast_append_to(
      "code_review_#{@code_review.id}_chat",
      target: "chat_messages",
      html: '<div id="chat_thinking" class="chat-message chat-assistant"><div class="chat-bubble"><div class="typing-indicator"><span></span><span></span><span></span></div></div></div>'
    )
  end
end
