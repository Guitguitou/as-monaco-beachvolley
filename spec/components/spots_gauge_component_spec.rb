# frozen_string_literal: true

require "rails_helper"

RSpec.describe SpotsGaugeComponent, type: :component do
  def taken = page.all(".spots-cells .is-taken").size

  it "écrit les places restantes et remplit une case par inscrit" do
    render_inline(described_class.new(confirmed: 5, max: 8))

    expect(page).to have_text("3 places")
    expect(page).to have_text("5/8")
    expect(page).to have_css(".spots-cells i", count: 8)
    expect(taken).to eq(5)
  end

  it "annonce une session complète" do
    render_inline(described_class.new(confirmed: 8, max: 8))

    expect(page).to have_text("Complet")
    expect(taken).to eq(8)
  end

  it "ne paraît ni vide ni pleine à tort au-delà de seize places" do
    { 0 => 0, 1 => 1, 39 => 15, 40 => 16 }.each do |confirmed, cells|
      render_inline(described_class.new(confirmed: confirmed, max: 40))

      expect(page).to have_css(".spots-cells i", count: 16)
      expect(taken).to eq(cells)
    end
  end

  it "se contente du nombre d'inscrits sans limite de joueurs" do
    render_inline(described_class.new(confirmed: 9, max: nil))

    expect(page).to have_text("9 inscrits")
    expect(page).to have_no_css(".spots-cells")
  end
end
