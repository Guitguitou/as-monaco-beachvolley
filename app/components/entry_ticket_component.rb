# frozen_string_literal: true

# « Ton ticket d'entrée » : le chemin d'un compte en attente jusqu'au sable, en
# trois étapes. Il voit ce qui est fait, ce qu'il doit faire maintenant et ce que
# le club fera ensuite, au lieu de deux messages séparés.
class EntryTicketComponent < ApplicationComponent
  Step = Data.define(:title, :detail, :state)

  def initialize(user:, licence_available: true)
    @user = user
    @licence_available = licence_available
  end

  def render? = user.present? && !user.compte_actif?

  private

  attr_reader :user

  def licence_available? = @licence_available

  def steps
    [
      Step.new("Compte créé", "Bienvenue au club, #{user.first_name.presence || user.full_name}.", :done),
      Step.new("Licence", licence_detail, user.licence_payee? ? :done : :current),
      Step.new("Dossier", dossier_detail, user.licence_payee? ? :current : :next)
    ]
  end

  def licence_detail
    return "Licence payée." if user.licence_payee?
    return "Prends ta licence ci-dessous." if licence_available?

    "Les licences ne sont pas en vente actuellement."
  end

  def dossier_detail
    return "Le club validera ensuite ton dossier d'adhésion." unless user.licence_payee?

    "En attente de ton dossier d'adhésion : tu réserves dès que le Staff l'a validé."
  end

  def form_url = ClubSetting.current.membership_form_url.presence

  def marker(step, index) = step.state == :done ? lucide_icon("check", size: 18, aria: { hidden: true }) : index + 1

  def marker_classes(step)
    case step.state
    when :done then "bg-green-700 text-white"
    when :current then "bg-brand text-white"
    else "border border-gray-400 text-gray-600"
    end
  end

  def state_label(step) = { done: "Fait", current: "À faire maintenant", next: "Ensuite" }.fetch(step.state)
end
