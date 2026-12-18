// Entry point, loaded on every page by javascript_importmap_tags in the layout.
// Turbo: turns link clicks and form submits into fetch requests, and applies
//        <turbo-stream> responses (replacing rails-ujs, Turbolinks and .js.erb).
import "@hotwired/turbo-rails"
// Stimulus: connects app/javascript/controllers/*_controller.js to
//           elements with data-controller="..." (replacing the jQuery packs).
import "controllers"
// Action Cable subscriptions for live notifications and flash messages.
import "channels"
// Charts on the Reports page.
import "chartkick"
import "Chart.bundle"
