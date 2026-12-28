namespace :product do
  desc 'Branding provvisorio: nome e loghi originali. Env opzionali: PRODUCT_NAME, PRODUCT_BASE_URL'
  task branding: :environment do
    branding = ProductBranding.new
    branding.perform!
    puts "Branding applicato: #{branding.configs['INSTALLATION_NAME']}"
  end

  desc 'Preset assistenza tecnica: attributi, etichette, risposte rapide e lingua italiana. Uso: product:assistenza_preset[ACCOUNT_ID]'
  task :assistenza_preset, [:account_id] => :environment do |_task, args|
    account = Account.find(args[:account_id])
    account.update!(locale: 'it')
    AssistenzaPreset.new(account).perform!
    puts "Preset assistenza tecnica applicato all'account #{account.id} (#{account.name})."
  end
end
