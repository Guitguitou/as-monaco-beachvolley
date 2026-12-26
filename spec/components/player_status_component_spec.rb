# frozen_string_literal: true

require "rails_helper"

RSpec.describe PlayerStatusComponent, type: :component do
  it "dit « Inscrit » pour un événement du planning comme pour une inscription" do
    %w[registered confirmed].each do |status|
      render_inline(described_class.new(status: status))

      expect(page).to have_css(".bg-brand", text: "Inscrit")
    end
  end

  it "distingue la liste d'attente et accepte un libellé précis" do
    render_inline(described_class.new(status: :waitlisted, label: "En liste d'attente · #2"))

    expect(page).to have_text("En liste d'attente · #2")
    expect(page).to have_no_css(".bg-brand")
  end

  it "ne rend rien pour un joueur qui n'est pas sur la session" do
    [ nil, "open" ].each do |status|
      expect(render_inline(described_class.new(status: status)).to_html).to be_blank
    end
  end
end
