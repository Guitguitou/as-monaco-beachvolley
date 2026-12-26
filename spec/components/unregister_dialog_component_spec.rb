# frozen_string_literal: true

require "rails_helper"

RSpec.describe UnregisterDialogComponent, type: :component do
  let(:session) { create(:session, start_at: 3.days.from_now, end_at: 3.days.from_now + 1.hour, cancellation_deadline_at: 2.days.from_now) }

  def dialog(waitlisted: false, **options)
    render_inline(described_class.new(session: session, waitlisted: waitlisted, path: "/desinscription",
                                      trigger_label: "Je me désinscris", **options)).css("dialog").text.squish
  end

  it "announces the refund while the deadline is not passed" do
    expect(dialog).to include("Ton crédit te sera rendu", "Me désinscrire")
  end

  it "warns that the credit is lost once the deadline is passed" do
    session.cancellation_deadline_at = 1.hour.ago

    expect(dialog).to include("Ton crédit ne sera pas rendu", "Me désinscrire sans remboursement")
  end

  it "names the position lost when leaving the waitlist" do
    expect(dialog(waitlisted: true, position: 2)).to include("Tu perds ta place #2", "Aucun crédit n'a été débité")
  end
end
