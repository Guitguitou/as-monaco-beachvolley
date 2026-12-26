import { Controller } from "@hotwired/stimulus"

// Dessine l'affiche du joueur (1080 x 1350, format portrait des réseaux) et la
// partage en image ; sans partage de fichiers, elle est téléchargée.
export default class extends Controller {
  static targets = ["canvas", "label"]
  static values = { photo: String, name: String, count: Number, unit: String, lines: Array }

  async connect() {
    const photo = new Image()
    photo.src = this.photoValue
    // Sans la photo, l'affiche reste valable sur fond noir.
    await photo.decode().catch(() => {})
    this.draw(photo)
  }

  draw(photo) {
    const { width, height } = this.canvasTarget
    const context = this.canvasTarget.getContext("2d")
    const display = 'Impact, Anton, "Arial Narrow", sans-serif'

    context.fillStyle = "#121216"
    context.fillRect(0, 0, width, height)
    if (photo.naturalWidth) {
      // Le quart droit du visuel du club est un panneau imprimé : on cadre juste à côté, sur le terrain.
      const cropWidth = photo.naturalHeight * width / height
      context.drawImage(photo, photo.naturalWidth * 0.75 - cropWidth, 0, cropWidth, photo.naturalHeight, 0, 0, width, height)
    }
    const shade = context.createLinearGradient(0, 0, 0, height)
    shade.addColorStop(0, "rgba(18,18,22,.8)")
    shade.addColorStop(0.6, "rgba(18,18,22,.45)")
    shade.addColorStop(1, "rgba(18,18,22,.75)")
    context.fillStyle = shade
    context.fillRect(0, 0, width, height)
    context.fillStyle = "#d50f22"
    context.fillRect(0, 0, width, 24)

    context.fillStyle = "#fff"
    this.text(context, this.nameValue.toUpperCase(), 80, 200, 130, display)
    this.text(context, String(this.countValue), 70, 680, 480, display)
    this.text(context, this.unitValue.toUpperCase(), 80, 800, 92, display)
    this.linesValue.forEach((line, index) => this.text(context, line, 80, 920 + index * 66, 46, "Arial, sans-serif"))
    this.text(context, "AS MONACO BEACH VOLLEY", 80, height - 80, 52, display)
  }

  // Réduit le corps du texte jusqu'à ce qu'il tienne dans la largeur.
  text(context, content, x, y, size, family) {
    do {
      context.font = `${size}px ${family}`
      size -= 4
    } while (context.measureText(content).width > this.canvasTarget.width - 2 * x && size > 24)
    context.fillText(content, x, y)
  }

  async share() {
    const blob = await new Promise((resolve) => this.canvasTarget.toBlob(resolve, "image/png"))
    const file = new File([blob], "mon-affiche-beach-volley.png", { type: "image/png" })
    if (navigator.canShare?.({ files: [file] })) {
      // Partage annulé par le joueur : rien à faire.
      await navigator.share({ files: [file] }).catch(() => {})
      return
    }

    const link = document.createElement("a")
    link.href = URL.createObjectURL(blob)
    link.download = file.name
    link.click()
    setTimeout(() => URL.revokeObjectURL(link.href), 1000)
    this.labelTarget.textContent = "Affiche téléchargée"
  }
}
