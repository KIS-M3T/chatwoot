# Preset "assistenza tecnica" per le PMI italiane.
#
# Crea, in modo idempotente (si puo' rieseguire senza duplicare), gli attributi personalizzati,
# le etichette e le risposte rapide tipiche di un'azienda di assistenza tecnica / post-vendita.
# Usa solo funzioni Community esistenti: nessun modello nuovo, nessun codice Enterprise.
class AssistenzaPreset
  CONTACT_ATTRIBUTES = [
    { key: 'ragione_sociale', name: 'Ragione sociale', type: :text },
    { key: 'partita_iva', name: 'Partita IVA', type: :text },
    { key: 'codice_cliente', name: 'Codice cliente', type: :text }
  ].freeze

  CONVERSATION_ATTRIBUTES = [
    { key: 'impianto', name: 'Impianto', type: :text },
    { key: 'matricola', name: 'Matricola', type: :text },
    { key: 'modello_apparecchio', name: 'Modello apparecchio', type: :text },
    { key: 'in_garanzia', name: 'In garanzia', type: :checkbox },
    { key: 'tipo_intervento', name: 'Tipo di intervento', type: :list,
      values: %w[Guasto Manutenzione Installazione Collaudo Ricambio] },
    { key: 'data_intervento', name: 'Data intervento', type: :date }
  ].freeze

  LABELS = [
    { title: 'guasto', description: 'Apparecchio guasto o non funzionante', color: '#e5484d' },
    { title: 'garanzia', description: 'Richiesta in garanzia', color: '#30a46c' },
    { title: 'ricambio', description: 'Richiesta o ordine di ricambi', color: '#f5a524' },
    { title: 'intervento-programmato', description: 'Intervento tecnico programmato', color: '#1f93ff' },
    { title: 'installazione', description: 'Nuova installazione', color: '#8e4ec6' },
    { title: 'manutenzione', description: 'Manutenzione ordinaria o programmata', color: '#12a594' },
    { title: 'urgente', description: 'Richiesta da gestire con priorita\'', color: '#d6409f' }
  ].freeze

  CANNED_RESPONSES = [
    { short_code: 'presa-in-carico',
      content: 'Buongiorno, abbiamo preso in carico la sua richiesta di assistenza. ' \
               'Un nostro tecnico la ricontattera\' al piu\' presto.' },
    { short_code: 'dati-impianto',
      content: 'Per poterla assistere, puo\' indicarci l\'indirizzo dell\'impianto, il modello ' \
               'dell\'apparecchio e il numero di matricola (si trova sulla targhetta)?' },
    { short_code: 'fissa-intervento',
      content: 'Possiamo fissare un intervento tecnico. Quali giorni e fasce orarie le sono comodi?' },
    { short_code: 'intervento-confermato',
      content: 'Il suo intervento e\' confermato. Il tecnico sara\' da lei nella data concordata; ' \
               'la contatteremo prima dell\'arrivo.' },
    { short_code: 'richiesta-chiusa',
      content: 'La sua richiesta risulta risolta. Se il problema dovesse ripresentarsi puo\' rispondere ' \
               'a questo messaggio e riapriremo la pratica. Grazie.' }
  ].freeze

  def initialize(account)
    @account = account
  end

  def perform!
    ActiveRecord::Base.transaction do
      seed_attributes(CONTACT_ATTRIBUTES, :contact_attribute)
      seed_attributes(CONVERSATION_ATTRIBUTES, :conversation_attribute)
      seed_labels
      seed_canned_responses
    end
  end

  private

  def seed_attributes(definitions, model)
    definitions.each do |attr|
      record = @account.custom_attribute_definitions.find_or_initialize_by(attribute_key: attr[:key], attribute_model: model)
      next if record.persisted?

      record.update!(attribute_display_name: attr[:name], attribute_display_type: attr[:type], attribute_values: attr[:values] || [])
    end
  end

  def seed_labels
    LABELS.each do |label|
      @account.labels.find_or_create_by!(title: label[:title]) do |record|
        record.description = label[:description]
        record.color = label[:color]
        record.show_on_sidebar = true
      end
    end
  end

  def seed_canned_responses
    CANNED_RESPONSES.each do |response|
      @account.canned_responses.find_or_create_by!(short_code: response[:short_code]) do |record|
        record.content = response[:content]
      end
    end
  end
end
