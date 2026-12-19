// Cropwell website: reveal sections as they scroll into view. Without this script everything is simply visible.
document.documentElement.classList.add("js")
document.addEventListener("DOMContentLoaded", () => {
  const els = document.querySelectorAll(".reveal")
  if (!("IntersectionObserver" in window)) return els.forEach((e) => e.classList.add("in"))
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target) }
  }, { rootMargin: "0px 0px -8% 0px", threshold: 0.08 })
  els.forEach((e, i) => { e.style.transitionDelay = `${Math.min(i % 6, 5) * 60}ms`; io.observe(e) })
})
