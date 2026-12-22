# The account's AI integration (Claude or OpenAI) seen as one credential, so the
# features that call an LLM do not care which of the two is connected.
module LlmHook
  extend ActiveSupport::Concern

  included do
    validate :validate_claude_api_key, if: :validate_claude_api_key?
  end

  class_methods do
    # The account-level LLM hook used by the AI features (summary, reply suggestions,
    # article tags). Claude takes precedence when both integrations are connected.
    def preferred_llm_hook(account)
      hooks = account.hooks.enabled
      hooks.find_by(app_id: 'claude') || hooks.find_by(app_id: 'openai')
    end
  end

  # The credential the Captain editor tasks run with when this hook is the
  # account's LLM hook: its key, which provider it belongs to and, for Claude,
  # the model chosen in the integration settings.
  def llm_credential
    key = settings&.dig('api_key').presence
    return unless key

    credential = { api_key: key, source: :hook, provider: claude? ? 'anthropic' : 'openai' }
    credential[:model] = Integrations::Claude::ChatService.selected_model(settings) if claude?
    credential
  end

  def claude?
    app_id == 'claude'
  end

  private

  def validate_claude_api_key?
    claude? && enabled? && (new_record? || api_key_changed? || will_save_change_to_status?)
  end

  def validate_claude_api_key
    return if Integrations::Claude::KeyValidator.valid?(settings_api_key(settings))

    errors.add(:base, I18n.t('errors.claude.invalid_api_key'))
  end
end
