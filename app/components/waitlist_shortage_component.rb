# frozen_string_literal: true

# La liste d'attente n'inscrit que les joueurs qui peuvent payer (cf.
# Sessions::WaitlistPromotionService) : quand le solde est trop court, on dit
# combien il manque et où recharger, avant comme après l'inscription.
class WaitlistShortageComponent < ApplicationComponent
  def initialize(missing:, path:)
    @missing = missing
    @path = path
  end

  def render? = @missing.positive?

  private

  attr_reader :missing, :path
end
