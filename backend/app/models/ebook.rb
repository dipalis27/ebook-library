class Ebook < ApplicationRecord
  MAX_FILE_SIZE = 25.megabytes
  SUPPORTED_CONTENT_TYPES = {
    "application/pdf" => "PDF",
    "application/epub+zip" => "EPUB"
  }.freeze

  has_one_attached :file

  validates :title, presence: true, length: { maximum: 120 }
  validates :author, length: { maximum: 120 }, allow_blank: true
  validates :original_filename, :file_type, :file_size, presence: true
  validate :file_is_attached
  validate :file_is_supported
  validate :file_size_is_allowed

  before_validation :populate_file_metadata

  scope :recent_first, -> { order(created_at: :desc) }
  scope :search, lambda { |query|
    term = "%#{sanitize_sql_like(query.to_s.strip.downcase)}%"
    where(
      "LOWER(title) LIKE :term OR LOWER(author) LIKE :term OR LOWER(original_filename) LIKE :term",
      term:
    )
  }

  def display_author
    author.presence || "Unknown author"
  end

  private

  def populate_file_metadata
    return unless file.attached?

    self.original_filename = file.filename.to_s
    self.file_size = file.byte_size
    self.file_type = SUPPORTED_CONTENT_TYPES[file.content_type] || file.filename.extension.upcase
    self.title = File.basename(original_filename, ".*").titleize if title.blank?
  end

  def file_is_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  def file_is_supported
    return unless file.attached?

    return if SUPPORTED_CONTENT_TYPES.key?(file.content_type)

    errors.add(:file, "must be a PDF or EPUB")
  end

  def file_size_is_allowed
    return unless file.attached?

    errors.add(:file, "must be smaller than 25 MB") if file.byte_size > MAX_FILE_SIZE
  end
end
