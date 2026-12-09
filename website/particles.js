(() => {
  "use strict";

  const canvases = [...document.querySelectorAll("[data-particles]")];
  if (!canvases.length) return;

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const dpr = Math.min(2, window.devicePixelRatio || 1);

  for (const canvas of canvases) {
    const host = canvas.parentElement;
    const context = canvas.getContext("2d");
    if (!host || !context) continue;

    let width = 0;
    let height = 0;
    let particles = [];
    let frame = 0;
    let running = false;
    let lastDraw = 0;
    let pointer = null;

    const tones = [
      { dot: "rgba(23, 23, 19, 0.72)", line: "23, 23, 19" },
      { dot: "rgba(255, 80, 50, 0.92)", line: "255, 80, 50" },
      { dot: "rgba(13, 102, 75, 0.82)", line: "13, 102, 75" },
    ];

    function createParticle(index) {
      const tone = index % 17 === 0 ? 1 : index % 11 === 0 ? 2 : 0;
      return {
        x: Math.random() * width,
        y: Math.random() * height,
        vx: (Math.random() - 0.5) * 0.18,
        vy: (Math.random() - 0.5) * 0.18,
        radius: tone === 0 ? 1.2 + Math.random() * 0.8 : 1.8 + Math.random() * 1.1,
        tone,
        cross: index % 9 === 0,
      };
    }

    function resize() {
      const rect = host.getBoundingClientRect();
      width = Math.max(1, Math.round(rect.width));
      height = Math.max(1, Math.round(rect.height));
      canvas.width = Math.round(width * dpr);
      canvas.height = Math.round(height * dpr);
      canvas.style.width = `${width}px`;
      canvas.style.height = `${height}px`;
      context.setTransform(dpr, 0, 0, dpr, 0, 0);

      const target = Math.round(Math.min(64, Math.max(22, (width * height) / 19000)));
      particles = Array.from({ length: target }, (_, index) => createParticle(index));
      render(performance.now(), false);
    }

    function render(now, animate) {
      context.clearRect(0, 0, width, height);
      const linkDistance = width < 640 ? 76 : 96;

      for (let i = 0; i < particles.length; i += 1) {
        const particle = particles[i];

        if (animate) {
          particle.x += particle.vx;
          particle.y += particle.vy;

          if (pointer) {
            const dx = pointer.x - particle.x;
            const dy = pointer.y - particle.y;
            const distance = Math.hypot(dx, dy);
            if (distance > 1 && distance < 150) {
              const force = (150 - distance) / 150 * 0.018;
              particle.x -= dx * force;
              particle.y -= dy * force;
            }
          }

          if (particle.x < -8) particle.x = width + 8;
          if (particle.x > width + 8) particle.x = -8;
          if (particle.y < -8) particle.y = height + 8;
          if (particle.y > height + 8) particle.y = -8;
        }

        for (let j = i + 1; j < particles.length; j += 1) {
          const other = particles[j];
          const distance = Math.hypot(particle.x - other.x, particle.y - other.y);
          if (distance > linkDistance) continue;

          const alpha = (1 - distance / linkDistance) * 0.17;
          context.beginPath();
          context.moveTo(particle.x, particle.y);
          context.lineTo(other.x, other.y);
          context.strokeStyle = `rgba(${particle.tone === 1 || other.tone === 1 ? tones[1].line : tones[0].line}, ${alpha})`;
          context.lineWidth = 0.7;
          context.stroke();
        }

        const tone = tones[particle.tone];
        context.fillStyle = tone.dot;
        if (particle.cross) {
          const size = particle.radius + 3;
          context.strokeStyle = tone.dot;
          context.lineWidth = 0.8;
          context.beginPath();
          context.moveTo(particle.x - size, particle.y);
          context.lineTo(particle.x + size, particle.y);
          context.moveTo(particle.x, particle.y - size);
          context.lineTo(particle.x, particle.y + size);
          context.stroke();
        } else {
          context.beginPath();
          context.arc(particle.x, particle.y, particle.radius, 0, Math.PI * 2);
          context.fill();
        }
      }
    }

    function tick(now) {
      if (!running) return;
      frame = requestAnimationFrame(tick);
      if (now - lastDraw < 33) return;
      lastDraw = now;
      render(now, true);
    }

    function start() {
      if (reducedMotion || running) return;
      running = true;
      frame = requestAnimationFrame(tick);
    }

    function stop() {
      running = false;
      cancelAnimationFrame(frame);
      frame = 0;
    }

    host.addEventListener("pointermove", (event) => {
      const rect = host.getBoundingClientRect();
      pointer = { x: event.clientX - rect.left, y: event.clientY - rect.top };
    });
    host.addEventListener("pointerleave", () => {
      pointer = null;
    });

    if ("IntersectionObserver" in window) {
      const observer = new IntersectionObserver(([entry]) => {
        entry.isIntersecting ? start() : stop();
      }, { rootMargin: "120px" });
      observer.observe(host);
    } else {
      start();
    }

    if ("ResizeObserver" in window) {
      const resizeObserver = new ResizeObserver(resize);
      resizeObserver.observe(host);
    } else {
      window.addEventListener("resize", resize);
    }
    resize();
  }
})();
