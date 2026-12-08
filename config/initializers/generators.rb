# Any model generated from now on gets a UUID primary key by default.
Rails.application.config.generators do |g|
  g.orm :active_record, primary_key_type: :uuid
end
