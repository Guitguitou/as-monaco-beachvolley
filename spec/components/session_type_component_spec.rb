# frozen_string_literal: true

require "rails_helper"

RSpec.describe SessionTypeComponent, type: :component do
  it "affiche le libellé du type et une icône décorative" do
    render_inline(described_class.new(type: "jeu_libre"))

    expect(page).to have_text("Jeu libre")
    expect(page).to have_css("svg[aria-hidden='true']")
  end
end
