// ---- Slider ----
const slider = document.getElementById('limitSlider');
const sliderVal = document.getElementById('sliderVal');
const btnLabel = document.getElementById('btnLimitLabel');
const downloadBtn = document.getElementById('downloadBtn');

function updateSlider() {
  const val = parseFloat(slider.value);
  const min = parseFloat(slider.min);
  const max = parseFloat(slider.max);
  const pct = ((val - min) / (max - min)) * 100;

  // Update text
  sliderVal.textContent = val.toFixed(1) + ' GB';
  btnLabel.textContent  = val.toFixed(1) + ' GB';

  // Update download link
  downloadBtn.href = `/download?limit=${val.toFixed(1)}`;

  // Update track fill color
  slider.style.setProperty('--pct', pct + '%');
}

slider.addEventListener('input', updateSlider);
updateSlider(); // init

// ---- Copy-to-clipboard für Code-Blöcke ----
function copyCode(btn) {
  const code = btn.getAttribute('data-code');
  navigator.clipboard.writeText(code).then(() => {
    btn.textContent = 'Kopiert ✓';
    btn.classList.add('copied');
    setTimeout(() => {
      btn.textContent = 'Kopieren';
      btn.classList.remove('copied');
    }, 2000);
  });
}

// ---- Scroll-Animation ----
const observer = new IntersectionObserver((entries) => {
  entries.forEach((entry, i) => {
    if (entry.isIntersecting) {
      entry.target.style.animationDelay = `${i * 0.08}s`;
      entry.target.classList.add('visible');
      observer.unobserve(entry.target);
    }
  });
}, { threshold: 0.1 });

document.querySelectorAll('.card, .step, .tip').forEach(el => {
  el.style.opacity = '0';
  el.style.transform = 'translateY(20px)';
  el.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
  observer.observe(el);
});

document.addEventListener('DOMContentLoaded', () => {
  const style = document.createElement('style');
  style.textContent = '.visible { opacity: 1 !important; transform: none !important; }';
  document.head.appendChild(style);
});
