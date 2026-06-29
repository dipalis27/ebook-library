require "test_helper"

module Api
  class EbooksControllerTest < ActionDispatch::IntegrationTest
    setup do
      @pdf = fixture_file_upload("sample.pdf", "application/pdf")
    end

    test "uploads a pdf ebook with metadata" do
      post api_ebooks_url, params: { title: "Design Systems", author: "Mira Rao", file: @pdf }

      assert_response :created
      body = JSON.parse(response.body)
      assert_equal "Design Systems", body.dig("data", "raw_title")
      assert_equal "Mira Rao", body.dig("data", "raw_author")
      assert_equal "PDF", body.dig("data", "file_type")
      assert_match "/api/ebooks/", body.dig("data", "download_url")
    end

    test "rejects missing file" do
      post api_ebooks_url, params: { title: "No File" }

      assert_response :unprocessable_entity
      assert_includes JSON.parse(response.body)["errors"], "File must be attached"
    end

    test "lists uploaded ebooks newest first" do
      post api_ebooks_url, params: { title: "First", file: @pdf }
      post api_ebooks_url, params: { title: "Second", file: fixture_file_upload("sample.pdf", "application/pdf") }

      get api_ebooks_url

      assert_response :success
      titles = JSON.parse(response.body)["data"].map { |ebook| ebook["raw_title"] }
      assert_equal %w[Second First], titles
    end

    test "searches by title author and filename" do
      post api_ebooks_url, params: { title: "Ruby Patterns", author: "Sandi", file: @pdf }

      get search_api_ebooks_url, params: { q: "sandi" }

      assert_response :success
      assert_equal 1, JSON.parse(response.body).dig("meta", "count")
    end

    test "downloads an uploaded ebook" do
      post api_ebooks_url, params: { title: "Downloadable", file: @pdf }
      ebook_id = JSON.parse(response.body).dig("data", "id")

      get download_api_ebook_url(ebook_id)

      assert_response :success
      assert_equal "application/pdf", response.media_type
      assert_match "attachment", response.headers["Content-Disposition"]
    end

    test "deletes an ebook" do
      post api_ebooks_url, params: { title: "Temporary", file: @pdf }
      ebook_id = JSON.parse(response.body).dig("data", "id")

      assert_difference("Ebook.count", -1) do
        delete api_ebook_url(ebook_id)
      end

      assert_response :no_content
    end
  end
end
