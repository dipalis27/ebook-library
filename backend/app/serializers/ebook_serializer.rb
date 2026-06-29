class EbookSerializer
  class << self
    def collection(ebooks, request:, query: nil)
      {
        data: ebooks.map { |ebook| attributes(ebook, request:, query:) },
        meta: { count: ebooks.size, query: query.presence }
      }
    end

    def one(ebook, request:)
      { data: attributes(ebook, request:) }
    end

    private

    def attributes(ebook, request:, query: nil)
      {
        id: ebook.id,
        title: highlight(ebook.title, query),
        raw_title: ebook.title,
        author: highlight(ebook.display_author, query),
        raw_author: ebook.display_author,
        original_filename: ebook.original_filename,
        file_type: ebook.file_type,
        file_size: ebook.file_size,
        file_size_label: ActiveSupport::NumberHelper.number_to_human_size(ebook.file_size),
        uploaded_at: ebook.created_at&.iso8601,
        download_url: api_ebook_download_url(ebook, request),
        reader_url: api_ebook_download_url(ebook, request)
      }
    end

    def api_ebook_download_url(ebook, request)
      Rails.application.routes.url_helpers.download_api_ebook_url(
        ebook,
        host: request.host,
        port: request.optional_port,
        protocol: request.protocol
      )
    end

    def highlight(value, query)
      return value if query.blank?

      value.to_s.gsub(/(#{Regexp.escape(query)})/i, '<mark>\1</mark>')
    end
  end
end
