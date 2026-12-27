require 'rails_helper'

RSpec.describe AssistenzaPreset do
  let(:account) { create(:account) }

  describe '#perform!' do
    it 'creates contact and conversation attributes' do
      described_class.new(account).perform!

      expect(account.custom_attribute_definitions.contact_attribute.pluck(:attribute_key))
        .to match_array(%w[ragione_sociale partita_iva codice_cliente])
      expect(account.custom_attribute_definitions.conversation_attribute.pluck(:attribute_key))
        .to include('impianto', 'matricola', 'modello_apparecchio', 'tipo_intervento')
    end

    it 'creates the list attribute with its values' do
      described_class.new(account).perform!

      tipo = account.custom_attribute_definitions.find_by(attribute_key: 'tipo_intervento')
      expect(tipo.attribute_display_type).to eq('list')
      expect(tipo.attribute_values).to include('Guasto', 'Manutenzione')
    end

    it 'creates labels and canned responses in Italian' do
      described_class.new(account).perform!

      expect(account.labels.pluck(:title)).to include('guasto', 'garanzia', 'ricambio', 'urgente')
      expect(account.canned_responses.pluck(:short_code)).to include('presa-in-carico', 'dati-impianto')
    end

    it 'is idempotent' do
      described_class.new(account).perform!

      expect { described_class.new(account).perform! }.not_to(change do
        [account.custom_attribute_definitions.count, account.labels.count, account.canned_responses.count]
      end)
    end

    it 'does not overwrite customizations made by the account' do
      described_class.new(account).perform!
      account.labels.find_by(title: 'guasto').update!(description: 'Personalizzata')

      described_class.new(account).perform!

      expect(account.labels.find_by(title: 'guasto').description).to eq('Personalizzata')
    end
  end
end
