namespace :address do
  #### test cases ####
  # bin/rails "address:info['Redondo Beach, CA']" ### zip code included
  # bin/rails "address:info[Chicago]" ### zip code missing because it has multiple
  # bin/rails "address:info[90505]" ### zip code only
  # bin/rails "address:info[]" ### invalid address
  # bin/rails "address:info[London]" ### non-US address
  desc "Get address latitude, longitude, state, and zip_code"
  task :info, [ :address ] => :environment do |_, args|
    puts AddressService.call(args[:address]).to_yaml
  end
end
