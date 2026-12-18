# Genera la presentación .pptx de la Actividad Formativa #1.
# Uso: python generar_presentacion.py
from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Inches, Pt

PRIMARY = RGBColor(0x1F, 0x3A, 0x7A)
SECONDARY = RGBColor(0x37, 0x58, 0xC4)
ACCENT = RGBColor(0xF0, 0xA2, 0x02)
LIGHT = RGBColor(0xF4, 0xF6, 0xFC)
GRAY = RGBColor(0x5F, 0x6B, 0x7A)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
BORDER = RGBColor(0xD8, 0xDE, 0xEC)
FONT = "Aptos"
MONO = "Consolas"

REPO = "https://github.com/Bernar-bod/agenda-academica-nube"

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
BLANK = prs.slide_layouts[6]


def new_slide(title=None, subtitle=None):
    slide = prs.slides.add_slide(BLANK)
    bg = slide.background.fill
    bg.solid()
    bg.fore_color.rgb = WHITE
    if title:
        bar = slide.shapes.add_shape(
            MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, Inches(0.12)
        )
        bar.fill.solid()
        bar.fill.fore_color.rgb = ACCENT
        bar.line.fill.background()
        add_text(slide, 0.65, 0.38, 12.0, 0.7, title, 30, True, PRIMARY)
        if subtitle:
            add_text(slide, 0.67, 1.02, 12.0, 0.4, subtitle, 14, False, GRAY)
    footer = add_text(
        slide,
        0.65,
        7.08,
        11.0,
        0.3,
        "Actividad Formativa #1 · Agenda académica en la nube",
        9,
        False,
        GRAY,
    )
    add_text(
        slide, 12.2, 7.08, 0.5, 0.3, str(len(prs.slides)), 9, False, GRAY, PP_ALIGN.RIGHT
    )
    return slide


def add_text(slide, left, top, width, height, text, size=18, bold=False,
             color=PRIMARY, align=PP_ALIGN.LEFT, font=FONT, italic=False):
    box = slide.shapes.add_textbox(
        Inches(left), Inches(top), Inches(width), Inches(height)
    )
    tf = box.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    p = tf.paragraphs[0]
    p.text = text
    p.alignment = align
    p.font.size = Pt(size)
    p.font.bold = bold
    p.font.italic = italic
    p.font.name = font
    p.font.color.rgb = color
    return box


def add_bullets(slide, items, left, top, width, height, size=18, color=PRIMARY,
                gap=10):
    box = slide.shapes.add_textbox(
        Inches(left), Inches(top), Inches(width), Inches(height)
    )
    tf = box.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = 0
    for i, item in enumerate(items):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = f"•  {item}"
        p.font.size = Pt(size)
        p.font.name = FONT
        p.font.color.rgb = color
        p.space_after = Pt(gap)
    return box


def add_card(slide, left, top, width, height, title, body, fill=LIGHT,
             title_color=PRIMARY, body_size=15):
    shape = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE,
        Inches(left), Inches(top), Inches(width), Inches(height),
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = fill
    shape.line.color.rgb = BORDER
    shape.text_frame.clear()
    add_text(slide, left + 0.22, top + 0.16, width - 0.44, 0.4, title, 17, True,
             title_color)
    add_text(slide, left + 0.22, top + 0.66, width - 0.44, height - 0.8, body,
             body_size, False, GRAY)
    return shape


def add_table(slide, data, left, top, widths, row_height=0.55, font_size=12,
              first_col_bold=False):
    rows, cols = len(data), len(data[0])
    total_width = sum(widths)
    shape = slide.shapes.add_table(
        rows, cols, Inches(left), Inches(top), Inches(total_width),
        Inches(row_height * rows),
    )
    table = shape.table
    for i, w in enumerate(widths):
        table.columns[i].width = Inches(w)
    for r in range(rows):
        table.rows[r].height = Inches(row_height)
        for c in range(cols):
            cell = table.cell(r, c)
            cell.text = str(data[r][c])
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            cell.margin_left = Inches(0.08)
            cell.margin_right = Inches(0.05)
            cell.margin_top = cell.margin_bottom = Inches(0.02)
            cell.fill.solid()
            cell.fill.fore_color.rgb = PRIMARY if r == 0 else (
                WHITE if r % 2 else LIGHT
            )
            for p in cell.text_frame.paragraphs:
                p.font.size = Pt(font_size)
                p.font.name = FONT
                p.font.bold = r == 0 or (first_col_bold and c == 0)
                p.font.color.rgb = WHITE if r == 0 else PRIMARY
    return table


def phone_wireframe(slide, left, top, title, lines, button):
    frame = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE,
        Inches(left), Inches(top), Inches(2.7), Inches(4.5),
    )
    frame.fill.solid()
    frame.fill.fore_color.rgb = WHITE
    frame.line.color.rgb = PRIMARY
    frame.line.width = Pt(2)
    header = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE,
        Inches(left + 0.09), Inches(top + 0.09), Inches(2.52), Inches(0.55),
    )
    header.fill.solid()
    header.fill.fore_color.rgb = PRIMARY
    header.line.fill.background()
    add_text(slide, left + 0.2, top + 0.2, 2.3, 0.3, title, 12, True, WHITE)
    y = top + 0.9
    for label in lines:
        field = slide.shapes.add_shape(
            MSO_SHAPE.ROUNDED_RECTANGLE,
            Inches(left + 0.2), Inches(y), Inches(2.3), Inches(0.5),
        )
        field.fill.solid()
        field.fill.fore_color.rgb = LIGHT
        field.line.color.rgb = BORDER
        add_text(slide, left + 0.3, y + 0.12, 2.1, 0.3, label, 10, False, GRAY)
        y += 0.68
    btn = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE,
        Inches(left + 0.2), Inches(top + 3.45), Inches(2.3), Inches(0.55),
    )
    btn.fill.solid()
    btn.fill.fore_color.rgb = SECONDARY
    btn.line.fill.background()
    add_text(slide, left + 0.28, top + 3.57, 2.15, 0.3, button, 11, True, WHITE,
             PP_ALIGN.CENTER)


# 1 — Portada
s = new_slide()
band = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, Inches(4.6))
band.fill.solid()
band.fill.fore_color.rgb = PRIMARY
band.line.fill.background()
add_text(s, 0.9, 1.15, 11.5, 1.0, "Agenda académica en la nube", 42, True, WHITE)
add_text(s, 0.9, 2.25, 11.5, 0.6,
         "Actividad Formativa #1 · Servicios en la nube y bases de datos para apps móviles",
         19, False, WHITE)
add_text(s, 0.9, 3.35, 11.5, 0.5, "Flutter · Firebase Auth · Cloud Firestore",
         16, False, ACCENT)
add_card(s, 0.9, 5.05, 11.5, 1.35, "Entregables",
         f"Repositorio: {REPO}     |     Presentación: Agenda_Academica_Nube.pptx"
         "\nFecha de entrega: 21 de diciembre de 2026", WHITE, PRIMARY, 14)

# 2 — Agenda
s = new_slide("Agenda de la exposición", "Estructura alineada con la rúbrica de evaluación")
agenda = [
    ("1", "Comprensión del problema y elección del servicio", "20 %"),
    ("2", "Diseño del modelo de datos y la interfaz", "20 %"),
    ("3", "Funcionamiento de las operaciones CRUD", "30 %"),
    ("4", "Seguridad y pruebas de conectividad", "20 %"),
    ("5", "Evidencias y reflexión técnica", "10 %"),
]
add_table(s, [["#", "Tema", "Peso"]] + agenda, 1.2, 1.8, [1.0, 8.7, 1.8], 0.75, 17)

# 3 — Problema y objetivo
s = new_slide("Situación problemática y objetivo",
              "Los estudiantes cambian de dispositivo y necesitan sus tareas intactas")
add_card(s, 0.7, 1.65, 5.8, 2.0, "Problema",
         "• El almacenamiento local se pierde al cambiar de teléfono.\n"
         "• Cada estudiante debe ver solo sus tareas.\n"
         "• Hay que saber qué pasa sin conexión.", LIGHT)
add_card(s, 6.8, 1.65, 5.8, 2.0, "Objetivo",
         "Implementar una agenda académica con CRUD, autenticación, permisos y "
         "funcionamiento offline, evaluable mediante pruebas.", LIGHT)
add_card(s, 0.7, 4.0, 11.9, 2.1, "Reto",
         "Diseñar una solución que sincronice entre dispositivos, proteja los datos "
         "con reglas en el servidor y permita seguir trabajando en modo avión.",
         RGBColor(0xFF, 0xF6, 0xE2), PRIMARY, 17)

# 4 — Nube vs local y servicios
s = new_slide("¿Por qué la nube?", "Ventajas frente al almacenamiento exclusivamente local")
add_table(s, [
    ["Nube (Firestore)", "Solo local"],
    ["Disponible desde distintos dispositivos", "Queda atado a un teléfono"],
    ["No se pierde al cambiar de equipo", "Se pierde si el equipo falla"],
    ["Permisos centralizados y auditables", "Difícil de proteger"],
    ["Copias, escalabilidad y sincronización", "Sin respaldo automático"],
], 0.7, 1.7, [6.2, 5.8], 0.62, 15)
add_card(s, 0.7, 5.0, 11.9, 1.5, "Servicios necesarios",
         "Firebase Authentication (correo/contraseña) · Cloud Firestore (datos) · "
         "Security Rules (autorización) · connectivity_plus (aviso de red) · "
         "Emulador y pruebas (calidad). Proyecto: agenda-academica-yaguard "
         "(europe-west1).", LIGHT, PRIMARY, 14)

# 5 — SQL vs NoSQL
s = new_slide("SQL o NoSQL: decisión justificada",
              "Elegimos NoSQL (Cloud Firestore)")
add_card(s, 0.7, 1.7, 3.8, 4.6, "Modelo de datos",
         "Cada tarea es un documento con dueño, título, estado y fecha. "
         "Esquema flexible, sin uniones.", LIGHT)
add_card(s, 4.75, 1.7, 3.8, 4.6, "Seguridad",
         "Reglas por documento con ownerId == uid del usuario autenticado. "
         "Validación de campos en el servidor.", LIGHT)
add_card(s, 8.8, 1.7, 3.8, 4.6, "Conectividad",
         "Caché offline y cola de escrituras del SDK: funciona en modo avión y "
         "sincroniza después.", LIGHT)
add_text(s, 0.75, 6.5, 12.0, 0.4,
         "SQL (Supabase/PostgreSQL + RLS) es válido, pero exigiría implementar a mano "
         "el borrador y la sincronización offline.", 13, False, GRAY)

# 6 — Arquitectura
s = new_slide("Arquitectura de la solución", "Responsabilidades repartidas entre cliente y servicio")
add_card(s, 0.8, 2.6, 3.4, 2.2, "App Flutter",
         "Riverpod (estado) + go_router (navegación) + connectivity_plus", LIGHT)
for y in (1.75, 3.15, 4.55):
    arrow = s.shapes.add_shape(
        MSO_SHAPE.RIGHT_ARROW,
        Inches(4.45), Inches(y), Inches(0.9), Inches(0.5),
    )
    arrow.fill.solid()
    arrow.fill.fore_color.rgb = ACCENT
    arrow.line.fill.background()
add_card(s, 5.6, 1.45, 3.4, 1.15, "Firebase Auth", "Sesión persistente de A y B", LIGHT,
         PRIMARY, 13)
add_card(s, 5.6, 2.85, 3.4, 1.15, "Cloud Firestore", "Caché local + cola offline", LIGHT,
         PRIMARY, 13)
add_card(s, 5.6, 4.25, 3.4, 1.15, "Security Rules", "Autorización y validación", LIGHT,
         PRIMARY, 13)
add_card(s, 9.4, 2.6, 3.1, 2.2, "Nosotros conservamos",
         "Reglas, secretos fuera del repo, costos, privacidad, pruebas y mantenimiento.",
         RGBColor(0xFF, 0xF6, 0xE2), PRIMARY, 14)

# 7 — Modelo de datos
s = new_slide("Modelo de datos", "Colección tasks/{taskId} · una tarea por documento")
add_table(s, [
    ["Campo", "Tipo", "Propósito"],
    ["id", "string", "Distinguir cada tarea"],
    ["ownerId", "string", "Vincular la tarea con su usuario (UID)"],
    ["title", "string", "Describir la actividad pendiente (1–120)"],
    ["status", "string", "pending / complete"],
    ["dueDate", "timestamp", "Fecha límite de entrega"],
    ["createdAt / updatedAt", "timestamp", "Trazabilidad y control de cambios"],
], 0.8, 1.7, [3.3, 2.3, 6.7], 0.62, 14, True)
add_text(s, 0.85, 6.35, 12.0, 0.5,
         "Consulta del cliente: where(ownerId == uid) · Ordenación por fecha en el cliente "
         "(evita índices compuestos).", 13, False, GRAY)

# 8 — Reglas de seguridad
s = new_slide("Autorización en el servidor",
              "Ocultar botones en la interfaz NO protege los datos")
code = (
    "match /tasks/{taskId} {\n"
    "  allow read:   if request.auth != null\n"
    "                && resource.data.ownerId == request.auth.uid;\n"
    "  allow create: if validTask(request.resource.data,\n"
    "                             request.resource.data.ownerId);\n"
    "  allow update: if resource.data.ownerId == request.auth.uid\n"
    "                && request.resource.data.ownerId == resource.data.ownerId\n"
    "                && validTask(request.resource.data, request.resource.data.ownerId);\n"
    "  allow delete: if resource.data.ownerId == request.auth.uid;\n"
    "}"
)
box = s.shapes.add_shape(
    MSO_SHAPE.ROUNDED_RECTANGLE, 0.7, 1.65, 8.1, 4.7
)
box.fill.solid()
box.fill.fore_color.rgb = RGBColor(0x1B, 0x25, 0x42)
box.line.fill.background()
add_text(s, 0.95, 1.95, 7.7, 4.2, code, 14, False, WHITE, font=MONO)
add_card(s, 9.05, 1.65, 3.6, 2.2, "Validación",
         "Título no vacío (≤120), estados permitidos y fechas tipo timestamp.",
         LIGHT, PRIMARY, 14)
add_card(s, 9.05, 4.1, 3.6, 2.25, "Principio",
         "OwnerId e id son inmutables. Colecciones no declaradas quedan cerradas.",
         RGBColor(0xFF, 0xF6, 0xE2), PRIMARY, 14)

# 9 — Bocetos
s = new_slide("Boceto de las tres pantallas", "Inicio de sesión · Listado · Formulario")
phone_wireframe(s, 0.8, 1.7, "Iniciar sesión",
                ["Correo electrónico", "Contraseña", "Cuentas A y B"],
                "Ingresar / Crear cuenta")
phone_wireframe(s, 5.3, 1.7, "Mis tareas",
                ["Banner de conexión", "Tarea · pendiente", "Tarea · completa"],
                "+ Nueva tarea")
phone_wireframe(s, 9.8, 1.7, "Nueva tarea",
                ["Título de la tarea", "Fecha límite", "Aviso offline"],
                "Guardar tarea")
add_text(s, 0.85, 6.5, 12.0, 0.4,
         "Listado incluye: cargando, error con reintento, vacío, checkbox de estado y "
         "borrado con confirmación.", 13, False, GRAY)

# 10 — CRUD y offline
s = new_slide("Funcionalidades y flujo offline", "CRUD completo + manejo de desconexión")
add_table(s, [
    ["Funcionalidad", "Cómo se implementa"],
    ["Iniciar sesión (A y B)", "Firebase Auth, sesión persistente"],
    ["Crear tarea", "doc().set() con ownerId del usuario"],
    ["Consultar tareas", "Stream filtrado por ownerId"],
    ["Marcar como completa", "update() de status + updatedAt"],
    ["Eliminar", "AlertDialog de confirmación + delete()"],
    ["Cargar / error / vacío", "AsyncValue.when + vistas explícitas"],
    ["Sin conexión", "Caché Firestore + banner + waitForPendingWrites()"],
], 0.7, 1.65, [4.5, 7.9], 0.57, 14, True)

# 11 — Pruebas
s = new_slide("Pruebas y evidencias", "Resultado real registrado en EVIDENCIAS.md")
add_table(s, [
    ["Prueba", "Esperado", "Resultado real"],
    ["Crear tarea con cuenta A", "Se guarda y aparece", "Pendiente de ejecutar"],
    ["Consultar desde cuenta B", "No ve las de A", "Pendiente de ejecutar"],
    ["Enviar título vacío", "Rechazo con mensaje", "Pendiente de ejecutar"],
    ["Activar modo avión", "Avisa y sigue guardando", "Pendiente de ejecutar"],
    ["Recuperar conexión", "Sincroniza cambios", "Pendiente de ejecutar"],
    ["Cerrar y abrir la app", "Recupera tareas", "Pendiente de ejecutar"],
], 0.7, 1.65, [4.4, 4.1, 3.0], 0.58, 13, True)
add_card(s, 0.7, 6.05, 11.9, 0.85, "Verificación automatizada",
         "flutter analyze: sin errores · flutter test: 17/17 · reglas con emulador: "
         "10/10 · en proyecto real: A escribe/lee, B recibe 403", LIGHT, PRIMARY, 12)

# 12 — Reflexión
s = new_slide("Reflexión técnica", "Preguntas del enunciado")
add_card(s, 0.7, 1.6, 5.8, 2.25, "Autenticación vs. autorización",
         "Autenticación responde «quién eres» (credenciales y token). Autorización "
         "responde «qué puedes hacer» (reglas de Firestore).", LIGHT, PRIMARY, 14)
add_card(s, 6.8, 1.6, 5.8, 2.25, "Dos dispositivos editan la misma tarea",
         "Gana la última escritura. Mitigación: updatedAt/versión, transacciones y "
         "detección de conflictos antes de publicar.", LIGHT, PRIMARY, 14)
add_card(s, 0.7, 4.1, 5.8, 2.25, "Lecturas o escrituras innecesarias",
         "Reconstruir streams en cada rebuild, traer toda la colección, sondear en vez "
         "de usar streams, escribir en cada pulsación de tecla.", LIGHT, PRIMARY, 14)
add_card(s, 6.8, 4.1, 5.8, 2.25, "Antes de publicar",
         "Recuperación de contraseña, límite de peticiones, Crashlytics, accesibilidad, "
         "firma y publicación, privacidad, costos y plan de monetización.",
         RGBColor(0xFF, 0xF6, 0xE2), PRIMARY, 14)

# 13 — Cierre
s = new_slide()
band = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, Inches(2.2))
band.fill.solid()
band.fill.fore_color.rgb = PRIMARY
band.line.fill.background()
add_text(s, 0.9, 0.75, 11.5, 0.8, "Entregables y exposición", 38, True, WHITE)
add_card(s, 0.9, 2.7, 11.5, 1.5, "Repositorio GitHub (sin secretos)",
         REPO, LIGHT, PRIMARY, 17)
add_card(s, 0.9, 4.45, 11.5, 1.5, "Presentación y demo",
         "Justificación · modelo de datos · reglas · CRUD · pruebas reales · reflexión. "
         "Demo con el proyecto real agenda-academica-yaguard.", LIGHT, PRIMARY, 15)
add_text(s, 0.95, 6.3, 11.5, 0.5, "¿Preguntas?", 22, True, SECONDARY)

output = Path(__file__).resolve().parent / "Agenda_Academica_Nube.pptx"
prs.save(output)
print(f"Presentación generada: {output} ({len(prs.slides)} diapositivas)")
