// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import "./controllers"

// Charts (seller analytics dashboard)
import Chartkick from "chartkick"
import "chartkick/chart.js"
window.Chartkick = Chartkick
