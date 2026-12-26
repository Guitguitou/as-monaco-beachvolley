# frozen_string_literal: true

# Type de session : une icône et son libellé, à l'encre douce. Il situe la
# session sans concurrencer l'heure ni le statut du joueur.
#
#   render SessionTypeComponent.new(type: session.session_type)
class SessionTypeComponent < ApplicationComponent
  def initialize(type:)
    @type = Sessions::SessionType.for(type)
  end

  def call
    tag.span(class: "inline-flex items-center gap-1.5 whitespace-nowrap") do
      safe_join([ lucide_icon(@type.icon, class: "h-4 w-4 shrink-0", aria: { hidden: true }), @type.label ])
    end
  end
end
