# frozen_string_literal: true

require "rails_helper"

RSpec.describe Sessions::PublicDay do
  include ActiveSupport::Testing::TimeHelpers

  let(:noon) { Time.zone.local(2027, 1, 20, 12) }

  before { travel_to(noon) }
  after { travel_back }

  def session_at(time, *traits, **attributes)
    create(:session, *traits, start_at: time, end_at: time + 90.minutes, **attributes)
  end

  it "montre la soirée du jour sans titre ni nom" do
    match = session_at(noon + 7.hours, :jeu_libre, title: "Anniversaire de Zoé", max_players: 4)
    create(:registration, session: match, status: :confirmed)
    session_at(noon + 2.days, :jeu_libre)

    day = described_class.new
    expect(day.title).to eq("Ce soir à La Turbie")
    expect(day.slots.map(&:spots)).to eq([ 3 ])
    expect(day.slots.first.to_h.values.grep(String).join).not_to include("Zoé")
  end

  it "annonce le prochain jour joué quand rien n'a lieu aujourd'hui" do
    session_at(noon + 1.day, :jeu_libre)

    expect(described_class.new.title).to eq("Jeudi 21 janvier à La Turbie")
  end

  it "ignore les séances annulées" do
    session_at(noon + 7.hours, :jeu_libre).update_column(:cancelled_at, Time.current)

    expect(described_class.new).not_to be_any
  end
end
