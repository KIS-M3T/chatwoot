require 'rails_helper'

RSpec.describe ProductBranding do
  before { GlobalConfig.clear_cache }

  it 'sets the provisional product name and original logos' do
    described_class.new.perform!

    expect(InstallationConfig.find_by(name: 'INSTALLATION_NAME').value).to eq('Assistenza Desk')
    expect(InstallationConfig.find_by(name: 'BRAND_NAME').value).to eq('Assistenza Desk')
    expect(InstallationConfig.find_by(name: 'LOGO').value).to eq('/product-assets/logo.svg')
  end

  it 'no longer points to chatwoot urls' do
    described_class.new.perform!

    urls = %w[BRAND_URL WIDGET_BRAND_URL TERMS_URL PRIVACY_URL].map { |key| InstallationConfig.find_by(name: key).value }
    expect(urls.join).not_to include('chatwoot')
  end

  it 'accepts a custom name and base url' do
    described_class.new(name: 'Mio Servizio', base_url: 'https://assistenza.example.test/').perform!

    expect(InstallationConfig.find_by(name: 'INSTALLATION_NAME').value).to eq('Mio Servizio')
    expect(InstallationConfig.find_by(name: 'TERMS_URL').value).to eq('https://assistenza.example.test/legal/termini')
  end

  it 'is idempotent' do
    described_class.new.perform!

    expect { described_class.new.perform! }.not_to(change(InstallationConfig, :count))
  end

  it 'ships the logo files' do
    %w[logo.svg logo_dark.svg logo_thumbnail.svg].each do |file|
      expect(Rails.public_path.join('product-assets', file)).to exist
    end
  end
end
