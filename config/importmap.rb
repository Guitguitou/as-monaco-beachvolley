# Pin npm packages by running ./bin/importmap

pin "application"
pin "focus_keeper"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"

# Animations de la page d'accueil : téléchargées seulement par les contrôleurs qui s'en servent.
pin "motion/gsap", preload: false
pin "gsap", to: "https://cdn.jsdelivr.net/npm/gsap@3.13.0/index.js", preload: false
pin "gsap/ScrollTrigger", to: "https://cdn.jsdelivr.net/npm/gsap@3.13.0/ScrollTrigger.js", preload: false
pin "gsap/SplitText", to: "https://cdn.jsdelivr.net/npm/gsap@3.13.0/SplitText.js", preload: false

# FullCalendar imports
# pin "@fullcalendar/core", to: "https://cdn.jsdelivr.net/npm/@fullcalendar/core@6.1.18/index.global.min.js"
# pin "@fullcalendar/daygrid", to: "https://cdn.jsdelivr.net/npm/@fullcalendar/daygrid@6.1.18/index.global.min.js"
# pin "@fullcalendar/timegrid", to: "https://cdn.jsdelivr.net/npm/@fullcalendar/timegrid@6.1.18/index.global.min.js"
# pin "@fullcalendar/resource-timegrid", to: "https://cdn.jsdelivr.net/npm/@fullcalendar/resource-timegrid@6.1.18/index.global.min.js"
# pin "@fullcalendar/interaction", to: "https://cdn.jsdelivr.net/npm/@fullcalendar/interaction@6.1.18/index.global.min.js"

# Graphiques des dashboards admin (Chartkick + Chart.js, fournis par la gem chartkick)
pin "chartkick", to: "chartkick.js"
pin "Chart.bundle", to: "Chart.bundle.js"
pin "admin_charts"
