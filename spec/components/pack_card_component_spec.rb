# frozen_string_literal: true

require "rails_helper"

RSpec.describe PackCardComponent, type: :component do
  it "affiche l'offre, son prix, ses détails et l'achat" do
    render_inline(described_class.new(title: "Pack 1000", description: "Pour le mois", amount: 10)) do |card|
      card.with_actions { "Acheter" }
      "1 000 crédits"
    end

    [ "Pack 1000", "Pour le mois", "1 000 crédits", "Acheter" ].each { |text| expect(page).to have_text(text) }
    expect(page).to have_text(/10\s€/)
  end

  it "garde les centimes quand il y en a" do
    render_inline(described_class.new(title: "Pack", amount: BigDecimal("12.5")))

    expect(page).to have_text(/12,50\s€/)
  end

  it "coiffe l'offre conseillée d'un bandeau" do
    render_inline(described_class.new(title: "Pack", amount: 10, notice: "Plus petit pack suffisant"))

    expect(page).to have_css("p", text: "Plus petit pack suffisant")
  end
end
