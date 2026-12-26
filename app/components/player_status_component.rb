# frozen_string_literal: true

# Ce que le joueur est sur une session : « Inscrit » au rouge du club, ou en
# liste d'attente. L'icône et le mot portent le statut autant que la couleur.
#
#   render PlayerStatusComponent.new(status: :registered)
#   render PlayerStatusComponent.new(status: :waitlisted, label: "En liste d'attente · #2")
class PlayerStatusComponent < ApplicationComponent
  Status = Data.define(:label, :variant, :icon)
  REGISTERED = Status.new("Inscrit", :playing, "check")
  # Un événement du planning dit `registered`, une inscription `confirmed`.
  STATUSES = {
    registered: REGISTERED,
    confirmed: REGISTERED,
    waitlisted: Status.new("Liste d'attente", :warning, "clock")
  }.freeze

  def initialize(status:, label: nil, size: :sm)
    @status = STATUSES[status&.to_sym]
    @label = label
    @size = size
  end

  def render? = @status.present?

  def call
    render BadgeComponent.new(label: @label || @status.label, variant: @status.variant, icon: @status.icon, size: @size)
  end
end
