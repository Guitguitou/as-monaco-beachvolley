# frozen_string_literal: true

# Retrait d'un joueur par le Staff ou le responsable : une croix discrète, avec
# une cible de 44 px et un nom complet pour les lecteurs d'écran.
#
#   render RemovePlayerButtonComponent.new(player: user, url: path, confirm: "Retirer Léa ?")  # retire
#   render RemovePlayerButtonComponent.new(player: user, data: { action: "dialog#open" })      # ouvre un choix
class RemovePlayerButtonComponent < ApplicationComponent
  CLASSES = "inline-flex h-11 w-11 shrink-0 items-center justify-center text-gray-500 transition-colors " \
            "hover:bg-red-50 hover:text-red-700 focus-visible:outline-2 focus-visible:outline-gray-900"

  def initialize(player:, url: nil, confirm: nil, data: {})
    @label = "Retirer #{player.full_name}"
    @url = url
    @confirm = confirm
    @data = data
  end

  def call
    options = { class: CLASSES, title: @label, aria: { label: @label }, data: @data }
    return tag.button(icon, type: "button", **options) unless @url

    button_to(@url, method: :delete, form: { data: { turbo_confirm: @confirm }, class: "shrink-0" }, **options) { icon }
  end

  private

  def icon = lucide_icon("x", class: "h-4 w-4", aria: { hidden: true })
end
