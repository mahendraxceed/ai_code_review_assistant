class CodeReviewJob < ApplicationJob
  queue_as :default

  def perform(code_review_id)
    code_review = CodeReview.find(code_review_id)
    CodeReviewService.new(code_review).call

    stream_name = "code_review_#{code_review.id}"

    # Update the AI feedback section (inner HTML)
    Turbo::StreamsChannel.broadcast_update_to(
      stream_name,
      target: "code_review_feedback",
      partial: "code_reviews/feedback",
      locals: { code_review: code_review }
    )

    # Update the header badges — status + score (inner HTML)
    Turbo::StreamsChannel.broadcast_update_to(
      stream_name,
      target: "header_meta",
      partial: "code_reviews/header_meta",
      locals: { code_review: code_review }
    )

    # Enable the chat panel — replaces "waiting" placeholder with live chat (inner HTML)
    Turbo::StreamsChannel.broadcast_update_to(
      stream_name,
      target: "chat_panel",
      partial: "code_reviews/chat_panel",
      locals: { code_review: code_review }
    )
  end
end
