(function () {
  try {
    var el = document.getElementById('ver');
    if (el) {
      el.textContent = '1.0';
    }
  } catch (e) {
    // ignore
  }
})();
