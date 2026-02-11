class CodeReviewsController < ApplicationController
  def index
    @code_reviews = CodeReview.order(created_at: :desc)
  end

  def show
    @code_review = CodeReview.find(params[:id])
  end

  def new
    @code_review = CodeReview.new
  end

  def create
    @code_review = CodeReview.new(code_review_params)

    if @code_review.save
      CodeReviewJob.perform_later(@code_review.id)
      redirect_to @code_review, notice: "Code review submitted! Analyzing..."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def retry
    @code_review = CodeReview.find(params[:id])
    @code_review.update!(feedback: nil, status: :pending)
    CodeReviewJob.perform_later(@code_review.id)
    redirect_to @code_review, notice: "Retrying code review..."
  end

  private

  def code_review_params
    params.require(:code_review).permit(:title, :language, :code)
  end
end
