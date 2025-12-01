puts "🌱 Loading seeds for #{Rails.env} environment..."

seeds_file = Rails.root.join("db/seeds/#{Rails.env}.rb")

if File.exist?(seeds_file)
  load(seeds_file)
else
  puts "⚠️ No seeds file found for #{Rails.env}"
end
