# frozen_string_literal: true

module Sessions
  # Jusqu'à quand une désinscription rend les crédits : avant le début de la
  # session et, pour un entraînement, avant son délai d'annulation.
  class RefundWindow
    def initialize(session)
      @session = session
    end

    def open?
      !started? && !past_deadline?
    end

    def deadline
      @session.cancellation_deadline_at if @session.entrainement?
    end

    # Une session déjà commencée n'est jamais remboursée, quel que soit son type.
    def started?
      Time.current > @session.start_at
    end

    def past_deadline?
      deadline.present? && Time.current > deadline
    end
  end
end
