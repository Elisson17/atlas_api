require "rails_helper"

RSpec.describe FileService do
  describe ".upload" do
    let(:user) { create(:user) }

    let(:valid_file) do
      fixture_file_upload(
        Rails.root.join("spec", "fixtures", "files", "test_avatar.png"),
        "image/png"
      )
    end

    before do
      # Ensure the fixture file exists for tests
      fixture_dir = Rails.root.join("spec", "fixtures", "files")
      FileUtils.mkdir_p(fixture_dir)

      file_path = fixture_dir.join("test_avatar.png")
      unless File.exist?(file_path)
        # Create a minimal valid PNG file (1x1 pixel)
        png_data = "\x89PNG\r\n\x1a\n" \
                   "\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02" \
                   "\x00\x00\x00\x90wS\xDE\x00\x00\x00\x0cIDATx" \
                   "\x9cc\xF8\x0F\x00\x00\x01\x01\x00\x05\x18\xD8N" \
                   "\x00\x00\x00\x00IEND\xAEB`\x82"
        File.binwrite(file_path, png_data)
      end
    end

    it "attaches file to record" do
      expect {
        described_class.upload(user, :avatar, valid_file, config_key: :avatar)
      }.to change { user.avatar.attached? }.from(false).to(true)
    end

    it "raises ValidationError for oversized files" do
      oversized_file = instance_double(
        ActionDispatch::Http::UploadedFile,
        size: 6.megabytes,
        content_type: "image/png",
        present?: true
      )

      expect {
        described_class.upload(user, :avatar, oversized_file, config_key: :avatar)
      }.to raise_error(FileService::ValidationError, /File too large/)
    end

    it "raises ValidationError for invalid content types" do
      invalid_file = instance_double(
        ActionDispatch::Http::UploadedFile,
        size: 1.kilobyte,
        content_type: "application/exe",
        present?: true
      )

      expect {
        described_class.upload(user, :avatar, invalid_file, config_key: :avatar)
      }.to raise_error(FileService::ValidationError, /File type not allowed/)
    end

    it "raises ValidationError when no file is provided" do
      expect {
        described_class.upload(user, :avatar, nil, config_key: :avatar)
      }.to raise_error(FileService::ValidationError, "No file provided")
    end
  end

  describe ".delete" do
    let(:user) { create(:user) }

    before do
      fixture_dir = Rails.root.join("spec", "fixtures", "files")
      FileUtils.mkdir_p(fixture_dir)

      file_path = fixture_dir.join("test_avatar.png")
      unless File.exist?(file_path)
        png_data = "\x89PNG\r\n\x1a\n" \
                   "\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02" \
                   "\x00\x00\x00\x90wS\xDE\x00\x00\x00\x0cIDATx" \
                   "\x9cc\xF8\x0F\x00\x00\x01\x01\x00\x05\x18\xD8N" \
                   "\x00\x00\x00\x00IEND\xAEB`\x82"
        File.binwrite(file_path, png_data)
      end
    end

    it "purges attachment" do
      file = fixture_file_upload(
        Rails.root.join("spec", "fixtures", "files", "test_avatar.png"),
        "image/png"
      )
      user.avatar.attach(file)
      expect(user.avatar).to be_attached

      described_class.delete(user, :avatar)

      expect(user.avatar).not_to be_attached
    end

    it "does not raise when no attachment exists" do
      expect { described_class.delete(user, :avatar) }.not_to raise_error
    end
  end

  describe ".url" do
    let(:user) { create(:user) }

    it "returns nil for unattached" do
      expect(described_class.url(user.avatar)).to be_nil
    end

    it "returns a URL for attached files" do
      fixture_dir = Rails.root.join("spec", "fixtures", "files")
      FileUtils.mkdir_p(fixture_dir)

      file_path = fixture_dir.join("test_avatar.png")
      unless File.exist?(file_path)
        png_data = "\x89PNG\r\n\x1a\n" \
                   "\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02" \
                   "\x00\x00\x00\x90wS\xDE\x00\x00\x00\x0cIDATx" \
                   "\x9cc\xF8\x0F\x00\x00\x01\x01\x00\x05\x18\xD8N" \
                   "\x00\x00\x00\x00IEND\xAEB`\x82"
        File.binwrite(file_path, png_data)
      end

      file = fixture_file_upload(
        Rails.root.join("spec", "fixtures", "files", "test_avatar.png"),
        "image/png"
      )
      user.avatar.attach(file)

      url = described_class.url(user.avatar)
      expect(url).to be_a(String)
      expect(url).to include("test_avatar.png")
    end
  end
end
