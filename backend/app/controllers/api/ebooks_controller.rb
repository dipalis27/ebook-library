module Api
  class EbooksController < ApplicationController
    include Rails.application.routes.url_helpers

    def index
      ebooks = apply_filters(Ebook.with_attached_file.recent_first)
      render json: EbookSerializer.collection(ebooks, request:)
    end

    def search
      query = params[:q].to_s
      ebooks = query.blank? ? Ebook.none : apply_filters(Ebook.with_attached_file.search(query).recent_first)
      render json: EbookSerializer.collection(ebooks, request:, query:)
    end

    def show
      render json: EbookSerializer.one(ebook, request:)
    end

    def create
      ebook = Ebook.new(ebook_params.except(:file))
      ebook.file.attach(ebook_params[:file]) if ebook_params[:file].present?

      if ebook.save
        render json: EbookSerializer.one(ebook, request:), status: :created
      else
        render json: { errors: ebook.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def download
      unless ebook.file.attached?
        render json: { error: "File is missing" }, status: :not_found
        return
      end

      send_data ebook.file.download,
                filename: ebook.original_filename,
                type: ebook.file.content_type,
                disposition: "attachment"
    end

    def destroy
      ebook.destroy!
      head :no_content
    end

    private

    def ebook
      @ebook ||= Ebook.find(params[:id])
    end

    def ebook_params
      params.permit(:title, :author, :file)
    end

    def apply_filters(scope)
      scope = scope.where(file_type: params[:file_type].to_s.upcase) if params[:file_type].present?

      case params[:sort]
      when "title"
        scope.order(:title)
      when "author"
        scope.order(:author, :title)
      else
        scope
      end
    end
  end
end
