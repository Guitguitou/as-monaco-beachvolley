# frozen_string_literal: true

require "rails_helper"

RSpec.describe EventStatusComponent, type: :component do
  let(:event) do
    { status: "open", end: 1.day.from_now.iso8601, forMe: true, confirmedCount: 5, maxPlayers: 8, statusText: "Complet" }
  end

  {
    "le statut du joueur" => [ { status: "registered" }, "Inscrit" ],
    "les places restantes" => [ {}, "3 places" ],
    "une session terminée" => [ { status: "unavailable", end: 1.day.ago.iso8601 }, "Terminée" ],
    "une session hors niveau" => [ { status: "unavailable", forMe: false }, "Hors niveau" ],
    "ce qui empêche de s'inscrire" => [ { status: "unavailable" }, "Complet" ]
  }.each do |description, (attributes, label)|
    it "affiche #{description}" do
      render_inline(described_class.new(event: event.merge(attributes)))

      expect(page).to have_text(label)
    end
  end
end
