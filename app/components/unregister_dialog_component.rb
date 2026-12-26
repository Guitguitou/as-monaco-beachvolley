# frozen_string_literal: true

# Se désinscrire ou quitter la liste d'attente : un déclencheur discret, puis
# une confirmation qui annonce ce qu'il advient du crédit plutôt que de demander
# « es-tu sûr ? ». Partagé par la fiche et les cartes de session.
class UnregisterDialogComponent < ApplicationComponent
  def initialize(session:, waitlisted:, path:, trigger_label:, position: nil, trigger_class: nil)
    @session = session
    @waitlisted = waitlisted
    @path = path
    @trigger_label = trigger_label
    @position = position
    @trigger_class = trigger_class
  end

  private

  attr_reader :session, :path, :trigger_label, :position, :trigger_class

  def waitlisted? = @waitlisted

  def paid?
    !session.coaching_prive? && session.price.to_i.positive?
  end

  def refund
    @refund ||= Sessions::RefundWindow.new(session)
  end

  def title
    waitlisted? ? "Quitter la liste d'attente ?" : "Te désinscrire ?"
  end

  def confirm_label
    return "Quitter la liste d'attente" if waitlisted?

    paid? && !refund.open? ? "Me désinscrire sans remboursement" : "Me désinscrire"
  end
end
