import consumer from "channels/consumer"

// The server broadcasts rendered shared/_flashes HTML for this user.
consumer.subscriptions.create("FlashesChannel", {
  received(html) {
    document.getElementById("flashes-container")?.insertAdjacentHTML("beforeend", html)
  },
})
