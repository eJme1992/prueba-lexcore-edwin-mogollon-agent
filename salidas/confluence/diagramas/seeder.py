"""Línea de tiempo de las coberturas del seeder (día 0 = hoy). Genera seeder.png."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.rcParams["font.family"] = "DejaVu Sans"
# (usuario, plan, vence en días desde hoy, pagado, nota)
planes = [("Ana", "m6", 91, True, "vence en ~3 meses"), ("Luis", "m3", 0, True, "vence HOY"),
          ("Carla", "m3", -1, True, "venció ayer"), ("Pedro", "m1 nuevo", 5, False, "IMPAGO · más reciente"),
          ("Pedro", "m1 viejo", -40, True, "pagado, venció hace 40 d")]
fig, ax = plt.subplots(figsize=(10, 3.6), dpi=150)
y = {"Ana": 3, "Luis": 2, "Carla": 1, "Pedro": 0}
ax.axvspan(0, 7, color="#FFF0B3", alpha=.6, label="ventana expiring_soon (7 días)")
ax.axvline(0, color="#0052CC", lw=1.5); ax.text(0, 3.65, "hoy", color="#0052CC", ha="center", fontsize=9)
for u, plan, d, pagado, nota in planes:
    color = "#00875A" if pagado else "#DE350B"
    marca = "o" if pagado else "X"
    off = 0.18 if plan == "m1 viejo" else (-0.18 if plan == "m1 nuevo" else 0)
    xv = min(d, 60)
    ax.scatter(xv, y[u] + off, s=90, color=color, marker=marca, zorder=3)
    ax.annotate(f"{plan}: {nota}" + (" (fuera de escala)" if d > 60 else ""), (xv, y[u] + off),
                xytext=(8, -3) if d > -10 else (-6, 9), textcoords="offset points", fontsize=8.5, ha="left")
ax.set_yticks(list(y.values()), list(y.keys())); ax.set_ylim(-0.6, 3.9); ax.set_xlim(-48, 100)
ax.set_xlabel("días respecto de hoy (punto = fecha de vencimiento)")
ax.scatter([], [], color="#00875A", marker="o", label="plan pagado"); ax.scatter([], [], color="#DE350B", marker="X", label="plan impago")
ax.legend(loc="lower right", fontsize=8, frameon=False)
for s in ("top", "right"): ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig("seeder.png")
