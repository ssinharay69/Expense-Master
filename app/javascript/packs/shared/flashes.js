$(document).ready(function () {
  function hideFlashMessage(ele) {
    $(ele).fadeOut("slow", function () {
      $(this).parent().remove();
    });
  }
  $("#flash-message .delete").click(function () {
    hideFlashMessage("#flash-message");
  });

  // setTimeout schedules the function and returns a timer id (a number),
  // so there is nothing to call or clear here: the flash hides itself after 8s.
  setTimeout(function () {
    hideFlashMessage("#flash-message");
  }, 8000);
});
