import consumer from "channels/consumer"

// The server broadcasts { partial: "<rendered notification>" } to this user.
consumer.subscriptions.create("NotificationChannel", {
  received(data) {
    const count = document.getElementById("notification-count")
    if (count) {
      count.textContent = (parseInt(count.textContent, 10) || 0) + 1
      count.style.display = ""
      count.classList.add("flex")
    }
    document.getElementById("notifications-container")?.insertAdjacentHTML("afterbegin", data.partial)
  },
})
