# frozen_string_literal: true

# « Il manque 2 joueurs » : le nombre exact et un message WhatsApp déjà rédigé,
# pour ceux qui ont intérêt à remplir la session.
class MissingPlayersComponent < ApplicationComponent
  def initialize(session:, confirmed_count:, url:)
    @session = session
    @confirmed_count = confirmed_count
    @url = url
  end

  def render?
    missing.positive? && session.start_at.future? && !session.cancelled? && !session.coaching_prive?
  end

  # Au-delà de quatre, la session n'est pas en manque : elle est encore ouverte.
  def headline
    return "Encore #{missing} places" if missing > 4

    missing == 1 ? "Il manque 1 joueur" : "Il manque #{missing} joueurs"
  end

  def text
    <<~MSG.strip
      🏐 #{headline} !
      #{session.title} · #{l(session.start_at, format: :long)}
      📍 #{session.terrain&.name} · #{helpers.credits_label(session.price)}

      Ta place : #{url}
    MSG
  end

  private

  attr_reader :session, :confirmed_count, :url

  def missing = session.max_players.to_i - confirmed_count
end
