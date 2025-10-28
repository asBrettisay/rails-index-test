namespace :db do
  desc "Seed database with 100,000 random business names"
  task seed_businesses: :environment do
    require "faker"

    total_records = 1_000_000
    batch_size = 1_000

    puts "Starting to seed #{total_records} business records..."
    puts "Using batches of #{batch_size} records"

    start_time = Time.current
    total_batches = (total_records / batch_size.to_f).ceil

    (1..total_batches).each do |batch_num|
      businesses = []

      batch_size.times do
        # Generate random business name with realistic suffix
        company_name = Faker::Company.name
        suffix = [ "Corp", "LLC", "Inc", "Ltd", "LLP", "Co", "Group", "Partners" ].sample

        # Sometimes the Faker name already has a suffix, sometimes we add one
        business_name = if company_name.match?(/(Corp|LLC|Inc|Ltd|LLP|Group|Partners)/)
          company_name
        else
          "#{company_name} #{suffix}"
        end

        businesses << { business_name: business_name, created_at: Time.current, updated_at: Time.current }

        # Break if we've reached the total
        break if (batch_num - 1) * batch_size + businesses.size >= total_records
      end

      TinLookup.insert_all(businesses)

      progress = ((batch_num.to_f / total_batches) * 100).round(2)
      puts "Batch #{batch_num}/#{total_batches} complete (#{progress}%)"
    end

    elapsed_time = Time.current - start_time
    final_count = TinLookup.count

    puts "\n✓ Seeding complete!"
    puts "Total records created: #{final_count}"
    puts "Time elapsed: #{elapsed_time.round(2)} seconds"
    puts "Average: #{(final_count / elapsed_time).round(2)} records/second"
  end
end
