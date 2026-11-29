"""Decisiones registradas en la bitácora de IA, por tipo (conteo manual de datos/bitacora-ia.md)."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.rcParams["font.family"] = "DejaVu Sans"
tipos = ["Rechazadas", "Corregidas o\nmodificadas", "Aceptadas", "Errores de la IA\ndetectados"]
valores = [12, 6, 30, 17]
colores = ["#DE350B", "#FF991F", "#00875A", "#6554C0"]
fig, ax = plt.subplots(figsize=(8, 3), dpi=150)
b = ax.barh(tipos[::-1], valores[::-1], color=colores[::-1], height=.55)
ax.bar_label(b, padding=4, fontsize=10)
ax.set_xlim(0, max(valores) + 1.5); ax.set_xticks([])
for s in ("top", "right", "bottom"): ax.spines[s].set_visible(False)
ax.set_title("Sugerencias de la IA y qué hice con ellas (entradas #1–#27)", fontsize=11, loc="left")
fig.tight_layout(); fig.savefig("bitacora.png")
