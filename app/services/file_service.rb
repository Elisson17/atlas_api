class FileService
  class ValidationError < StandardError; end

  CONFIGS = {
    avatar: {
      max_size: 5.megabytes,
      content_types: %w[image/jpeg image/png image/webp]
    },
    cover: {
      max_size: 10.megabytes,
      content_types: %w[image/jpeg image/png image/webp]
    },
    attachment: {
      max_size: 25.megabytes,
      content_types: %w[
        image/jpeg image/png image/webp image/gif
        application/pdf
        application/msword application/vnd.openxmlformats-officedocument.wordprocessingml.document
        application/vnd.ms-excel application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
        text/plain text/csv
      ]
    }
  }.freeze

  class << self
    def upload(record, attachment_name, file, config_key: nil)
      config_key ||= attachment_name.to_sym
      config = CONFIGS.fetch(config_key) { CONFIGS[:attachment] }

      validate_file!(file, config)
      record.send(attachment_name).attach(file)
      record
    end

    def delete(record, attachment_name)
      attachment = record.send(attachment_name)
      attachment.purge if attachment.attached?
    end

    def url(attachment)
      return nil unless attachment.attached?

      if Rails.env.production?
        attachment.url(expires_in: 1.hour)
      else
        Rails.application.routes.url_helpers.rails_blob_url(attachment, only_path: true)
      end
    end

    private

    def validate_file!(file, config)
      raise ValidationError, "No file provided" unless file.present?

      if file.size > config[:max_size]
        max_mb = config[:max_size] / 1.megabyte
        raise ValidationError, "File too large (max #{max_mb}MB)"
      end

      unless config[:content_types].include?(file.content_type)
        raise ValidationError, "File type not allowed: #{file.content_type}"
      end
    end
  end
end
