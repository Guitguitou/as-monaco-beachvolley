# frozen_string_literal: true

module Sessions
  # Le prochain jour de jeu, montré aux visiteurs de la page d'accueil. Type,
  # niveau, heure et places seulement : ni nom de joueur, ni titre libre, ni
  # coaching privé.
  class PublicDay
    LIMIT = 4
    Slot = Data.define(:label, :levels, :time, :terrain, :spots)

    def any? = sessions.any?

    def title
      return "Ce soir à La Turbie" if today? && sessions.first.start_at.hour >= 17
      return "Aujourd'hui à La Turbie" if today?

      "#{I18n.l(date, format: "%A %-d %B")} à La Turbie".upcase_first
    end

    def slots
      sessions.first(LIMIT).map do |session|
        Slot.new(SessionType.for(session.session_type).label, levels(session),
                 session.start_at, session.terrain, spots(session))
      end
    end

    private

    def sessions
      @sessions ||= date ? scope.where(start_at: date.in_time_zone.all_day).includes(:levels, :terrain).to_a : []
    end

    def date
      return @date if defined?(@date)

      @date = scope.first&.start_at&.to_date
    end

    def scope = Session.held.upcoming.where.not(session_type: "coaching_prive").ordered_by_start

    def today? = date == Date.current

    def levels(session)
      names = session.levels.map(&:display_name)
      return "Tous niveaux" if names.empty?

      names.size > 3 ? "#{names.size} niveaux" : names.join(", ")
    end

    def spots(session)
      return if session.max_players.blank?

      [ session.max_players - confirmed_counts[session.id].to_i, 0 ].max
    end

    def confirmed_counts
      @confirmed_counts ||= Registration.confirmed.where(session_id: sessions.map(&:id)).group(:session_id).count
    end
  end
end
