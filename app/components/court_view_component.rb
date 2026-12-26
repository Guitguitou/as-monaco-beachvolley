# frozen_string_literal: true

# Le terrain en légère plongée, vu de derrière une ligne de fond : les inscrits
# posés sur le sable de part et d'autre du filet, les places libres creusées
# dans le sable. Illustration seulement (masquée aux lecteurs d'écran) : la liste
# des participants juste en dessous porte la même information, et la position sur
# le terrain ne dit rien des équipes ni des postes.
#
# Tout est placé en pourcentage de la scène (cf. Perspective) : les avatars
# restent droits et nets, seul le décor suit la perspective.
class CourtViewComponent < ApplicationComponent
  MAX_SPOTS = 16
  # Au-delà de deux joueurs par camp, la scène gagne en hauteur.
  SPARSE_SIDE = 2

  # Placement d'un camp selon son nombre de places : [travers, profondeur].
  # Travers de -1 à 1 (d'une ligne de côté à l'autre), profondeur de 0 (près du
  # filet) à 1 (au fond). Avant et arrière alternent, pour qu'un camp à moitié
  # rempli occupe déjà tout le terrain.
  FORMATIONS = {
    1 => [ [ 0, 0.5 ] ],
    2 => [ [ -0.4, 0.12 ], [ 0.36, 0.88 ] ],
    3 => [ [ 0.1, 0.05 ], [ -0.5, 0.78 ], [ 0.5, 0.96 ] ],
    4 => [ [ -0.28, 0.04 ], [ 0.24, 0.86 ], [ 0.68, 0.12 ], [ -0.7, 0.98 ] ],
    5 => [ [ -0.45, 0 ], [ 0.64, 0.86 ], [ 0.42, 0.06 ], [ -0.64, 0.84 ], [ 0, 1 ] ],
    6 => [ [ -0.64, 0.12 ], [ 0.66, 0.97 ], [ 0, 0 ], [ -0.62, 1 ], [ 0.64, 0.08 ], [ 0.03, 0.88 ] ],
    7 => [ [ -0.64, 0.1 ], [ 0.25, 0.9 ], [ 0.64, 0.06 ], [ -0.75, 0.91 ], [ 0, 0 ], [ 0.75, 1 ], [ -0.25, 1 ] ],
    8 => [ [ -0.75, 0.1 ], [ 0.25, 0.9 ], [ 0.75, 0.03 ], [ -0.75, 0.92 ],
           [ -0.25, 0 ], [ 0.75, 0.98 ], [ 0.25, 0.1 ], [ -0.25, 1 ] ]
  }.freeze

  Spot = Data.define(:player, :left, :top, :width, :order) do
    def style = "left:#{left}%;top:#{top}%;width:#{width}%;--order:#{order}"
  end

  # Du sol vers l'écran. Le terrain fait 8 m de large et 16 m de long ;
  # `across` va de -1 à 1, `depth` compte les mètres depuis la ligne de fond la
  # plus proche. Plus on s'éloigne, plus tout se resserre.
  module Perspective
    WIDTH = 43.0
    SHRINK = 1 / 64.0
    HEIGHT = 390.0
    HORIZON = -297.0

    module_function

    def scale(depth) = 1 / (1 + (SHRINK * depth))
    def left(across, depth) = (50 + (WIDTH * across * scale(depth))).round(2)
    def top(depth) = (HORIZON + (HEIGHT * scale(depth))).round(2)
    def point(across, depth) = "#{left(across, depth)},#{top(depth)}"
  end

  LENGTH = 16.0
  NET = LENGTH / 2
  POST = 1.12
  # Le camp du fond commence plus loin du filet, qui sinon cacherait les prénoms.
  SIDES = { near: { from: NET - 1.7, reach: -5.3 }, far: { from: NET + 3.7, reach: 3.5 } }.freeze
  # Soleil bas, au fond à gauche : une ombre s'étire de 0,9 m vers nous et de
  # 0,1 (en travers) par mètre de hauteur.
  SUN = { across: 0.1, depth: -0.9 }.freeze

  def initialize(session:, players:, current_user: nil)
    @session = session
    @players = players
    @current_user = current_user
  end

  def render? = players.any? || session.max_players.to_i.positive?

  private

  attr_reader :session, :players, :current_user

  # Un joueur sur deux de chaque côté du filet : les deux camps se remplissent
  # ensemble. Le camp le plus proche passe devant le filet, l'autre derrière.
  def sides
    near, far = spots.each_with_index.partition { |_, index| index.even? }
    { far: place(far, :far), near: place(near, :near) }
  end

  def place(seats, side)
    formation = FORMATIONS.fetch(seats.size, [])
    seats.zip(formation).map do |(player, order), (across, back)|
      depth = SIDES.dig(side, :from) + (SIDES.dig(side, :reach) * back)
      across = -across if side == :far
      row = formation.count { |_, other| (other < 0.5) == (back < 0.5) }
      Spot.new(player: player, order: order, left: Perspective.left(across, depth), top: Perspective.top(depth),
               width: (2 * Perspective::WIDTH * Perspective.scale(depth) / row).round(2))
    end
  end

  def spots
    @spots ||= Array.new([ total, MAX_SPOTS ].min) { |index| players[index] }
  end

  def total = [ session.max_players.to_i, players.size ].max

  def overflow = [ total - MAX_SPOTS, 0 ].max

  def sparse? = spots.size <= SPARSE_SIDE * 2

  def me?(player) = current_user.present? && player == current_user

  def short_name(player) = me?(player) ? "Toi" : player.first_name.presence || player.full_name

  # Les quatre sangles, à peine ondulées : tendues à la main dans le sable.
  def straps
    [ [ [ -1, 0 ], [ 1, 0 ] ], [ [ 1, 0 ], [ 1, LENGTH ] ], [ [ 1, LENGTH ], [ -1, LENGTH ] ], [ [ -1, LENGTH ], [ -1, 0 ] ] ]
      .map { |from, to| strap(from, to) }
  end

  def strap(from, to)
    (0..8).map do |step|
      across, depth = from.zip(to).map { |start, finish| start + ((finish - start) * step / 8.0) }
      slack = (step % 8).zero? ? 0 : Math.sin((step * 2.3) + from.sum)
      Perspective.point(across + (slack * 0.003), depth + (slack * 0.03))
    end.join(" ")
  end

  # Coins tenus par une corde et un piquet, comme sur la plage.
  def anchors
    [ -1, 1 ].product([ 0, LENGTH ]).map do |across, depth|
      [ Perspective.point(across, depth), Perspective.point(across * 1.09, depth.zero? ? -0.5 : depth + 0.7) ].join(" ")
    end
  end

  def shadow_point(across, height)
    Perspective.point(across + (SUN[:across] * height), NET + (SUN[:depth] * height))
  end

  def net_shadow
    [ [ -1, 1.4 ], [ 1, 1.4 ], [ 1, 2.4 ], [ -1, 2.4 ] ].map { |across, height| shadow_point(across, height) }.join(" ")
  end

  def post_shadows
    [ -POST, POST ].map { |across| [ shadow_point(across, 0), shadow_point(across, 2.5) ].join(" ") }
  end

  def net_style
    left = Perspective.left(-POST, NET)
    "left:#{left}%;width:#{(100 - (2 * left)).round(2)}%;bottom:#{(100 - Perspective.top(NET)).round(2)}%"
  end

  # Le ballon finit toujours hors des lignes, là où aucun joueur n'est posé.
  def ball_style = "left:#{Perspective.left(1.1, 3.4)}%;top:#{Perspective.top(3.4)}%"
end
