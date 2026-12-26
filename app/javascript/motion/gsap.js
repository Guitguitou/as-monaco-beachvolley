// Point d'entrée unique de GSAP : enregistre les plugins une fois et expose
// les préférences d'animation de l'utilisateur.
import { gsap } from "gsap"
import { ScrollTrigger } from "gsap/ScrollTrigger"
import { SplitText } from "gsap/SplitText"

gsap.registerPlugin(ScrollTrigger, SplitText)
gsap.defaults({ ease: "expo.out", duration: 1 })

export const reducedMotion = () => window.matchMedia("(prefers-reduced-motion: reduce)").matches
export const finePointer = () => window.matchMedia("(hover: hover) and (pointer: fine)").matches

export { gsap, ScrollTrigger, SplitText }
