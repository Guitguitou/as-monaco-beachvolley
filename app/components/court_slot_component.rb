# frozen_string_literal: true

# Créneau d'un planning : l'heure en grand à gauche, écrite une seule fois, et à
# droite une CourtLineComponent par session qui la partage.
#
#   render CourtSlotComponent.new(starts_at: s.start_at, ends_at: s.end_at, day: s.start_at) do
#     render CourtLineComponent.new(...)
#   end
#
# `day` ajoute le jour au-dessus de l'heure, pour les listes à cheval sur
# plusieurs jours.
class CourtSlotComponent < ApplicationComponent
  def initialize(starts_at:, ends_at:, day: nil)
    @starts_at = starts_at
    @ends_at = ends_at
    @day = day
  end

  def call
    tag.section(class: "court-slot") do
      safe_join([
        tag.h3 do
          safe_join([ (tag.b(l(@day.to_date, format: "%a %-d %b")) if @day),
                      tag.time(l(@starts_at, format: :time), datetime: @starts_at.iso8601), " – #{l(@ends_at, format: :time)}" ].compact)
        end,
        tag.div(content)
      ])
    end
  end
end
