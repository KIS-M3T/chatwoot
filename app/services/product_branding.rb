# Branding provvisorio del prodotto (nome tecnico, NON il marchio definitivo).
#
# Imposta le InstallationConfig (configurazione a runtime di Chatwoot Community) per mostrare
# un nome e dei loghi originali al posto di quelli di Chatwoot. Non modifica file upstream.
# Il marchio definitivo verra' scelto dopo la verifica commerciale e dei marchi esistenti.
#
# I crediti di licenza (MIT, Copyright Chatwoot Inc.) restano in LICENSE e in docs/product/NOTICE.md.
class ProductBranding
  DEFAULT_NAME = 'Assistenza Desk'.freeze
  DEFAULT_BASE_URL = 'http://localhost:3000'.freeze

  def initialize(name: ENV.fetch('PRODUCT_NAME', DEFAULT_NAME), base_url: ENV.fetch('PRODUCT_BASE_URL', DEFAULT_BASE_URL))
    @name = name
    @base_url = base_url.chomp('/')
  end

  def configs
    {
      'INSTALLATION_NAME' => @name,
      'BRAND_NAME' => @name,
      'BRAND_URL' => @base_url,
      'WIDGET_BRAND_URL' => @base_url,
      'TERMS_URL' => "#{@base_url}/legal/termini",
      'PRIVACY_URL' => "#{@base_url}/legal/privacy",
      'LOGO' => '/product-assets/logo.svg',
      'LOGO_DARK' => '/product-assets/logo_dark.svg',
      'LOGO_THUMBNAIL' => '/product-assets/logo_thumbnail.svg'
    }
  end

  def perform!
    configs.each do |key, value|
      config = InstallationConfig.find_or_initialize_by(name: key)
      config.value = value
      config.locked = false
      config.save!
    end
    GlobalConfig.clear_cache
  end
end
