# frozen_string_literal: true

# Fin de ligne d'un événement du planning (Sessions::CalendarEvents) : le statut
# du joueur, les places restantes, ou ce qui empêche de s'inscrire.
class EventStatusComponent < ApplicationComponent
  def initialize(event:)
    @event = event
  end

  def call
    return render(PlayerStatusComponent.new(status: event[:status])) if event[:status].in?(%w[registered waitlisted])
    return render(SpotsGaugeComponent.new(confirmed: event[:confirmedCount], max: event[:maxPlayers], compact: true)) if event[:status] == "open"

    tag.span(unavailable_label, class: "text-sm font-medium text-gray-600")
  end

  private

  attr_reader :event

  def unavailable_label
    return "Terminée" if Time.zone.parse(event[:end]).past?
    return "Hors niveau" unless event[:forMe]

    event[:statusText]
  end
end
