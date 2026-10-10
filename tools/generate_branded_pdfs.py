#!/usr/bin/env python3
"""Genera PDFs de viaje con membrete Book N Go (logo + watermark)."""

from __future__ import annotations

import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools/py_deps'))

from PIL import Image  # noqa: E402
from reportlab.lib.colors import HexColor  # noqa: E402
from reportlab.lib.pagesizes import letter  # noqa: E402
from reportlab.lib.utils import ImageReader  # noqa: E402
from reportlab.pdfgen import canvas  # noqa: E402

PRIMARY = HexColor('#5102C6')
SECONDARY = HexColor('#771CFF')
TEXT = HexColor('#231640')
MUTED = HexColor('#5E5578')
LIGHT_BG = HexColor('#F8F6FE')
LINE = HexColor('#E0D7FF')

LOGO = os.path.join(ROOT, 'assets/images/brand_logo.png')
PIN = os.path.join(ROOT, 'assets/images/Map_icon.png')
OUT_DIR = os.path.join(ROOT, 'assets/documents')


def _prepare_watermark() -> str:
    pin_img = Image.open(PIN).convert('RGBA')
    px = pin_img.load()
    w, h = pin_img.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a > 10:
                px[x, y] = (224, 215, 255, int(a * 0.12))
    path = os.path.join(OUT_DIR, '_watermark_pin.png')
    pin_img.resize((180, 240), Image.Resampling.LANCZOS).save(path)
    return path


def draw_letterhead(c, width, height, doc_title, logo_reader, wm_reader):
    c.setFillColor(PRIMARY)
    c.rect(0, height - 10, width, 10, fill=1, stroke=0)

    for row in range(4):
        for col in range(4):
            c.drawImage(
                wm_reader,
                40 + col * 150,
                120 + row * 160,
                width=70,
                height=92,
                mask='auto',
                preserveAspectRatio=True,
            )

    logo_w = 96
    logo_h = logo_w * (1423 / 2518)
    logo_x = 48
    logo_y = height - 72
    c.drawImage(
        logo_reader,
        logo_x,
        logo_y,
        width=logo_w,
        height=logo_h,
        mask='auto',
        preserveAspectRatio=True,
    )

    c.setFillColor(MUTED)
    c.setFont('Helvetica', 8)
    c.drawString(48, height - 84, 'YOU DREAM, WE PLAN.')

    c.setStrokeColor(LINE)
    c.setLineWidth(1)
    c.line(48, height - 98, width - 48, height - 98)

    c.setFillColor(PRIMARY)
    c.setFont('Helvetica-Bold', 16)
    c.drawString(48, height - 126, doc_title)


def draw_footer(c, width):
    c.setStrokeColor(LINE)
    c.line(48, 72, width - 48, 72)
    c.setFillColor(PRIMARY)
    c.setFont('Helvetica-Bold', 9)
    c.drawString(48, 52, 'Book N Go')
    c.setFillColor(MUTED)
    c.setFont('Helvetica', 8)
    c.drawString(48, 40, 'Documentos de viaje  ·  www.bookngo.app')


def draw_kv(c, x, y, label, value, label_w=110):
    c.setFillColor(MUTED)
    c.setFont('Helvetica', 10)
    c.drawString(x, y, label)
    c.setFillColor(TEXT)
    c.setFont('Helvetica-Bold', 10)
    c.drawString(x + label_w, y, value)
    return y - 20


def make_pdf(filename, title, rows, note, logo_reader, wm_reader):
    path = os.path.join(OUT_DIR, filename)
    c = canvas.Canvas(path, pagesize=letter)
    width, height = letter
    draw_letterhead(c, width, height, title, logo_reader, wm_reader)

    y = height - 170
    c.setFillColor(LIGHT_BG)
    c.roundRect(40, 100, width - 80, y - 100 + 20, 12, fill=1, stroke=0)
    c.setStrokeColor(LINE)
    c.roundRect(40, 100, width - 80, y - 100 + 20, 12, fill=0, stroke=1)

    y -= 10
    for label, value in rows:
        y = draw_kv(c, 60, y, label, value)

    y -= 12
    c.setFillColor(MUTED)
    c.setFont('Helvetica-Oblique', 10)
    for line in note:
        c.drawString(60, y, line)
        y -= 14

    draw_footer(c, width)
    c.save()
    print(f'Wrote {path} ({os.path.getsize(path)} bytes)')


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    wm_path = _prepare_watermark()
    logo_reader = ImageReader(LOGO)
    wm_reader = ImageReader(wm_path)

    docs = [
        (
            'billete_ib6251.pdf',
            'Billete electronico - IB 6251',
            [
                ('Pasajero', 'Maria Garcia'),
                ('Vuelo', 'IB 6251  Madrid (MAD) -> Barcelona (BCN)'),
                ('Fecha', '18 jul 2026'),
                ('Salida / Llegada', '08:30  /  09:45'),
                ('Asiento / Clase', '12A  /  Economy'),
                ('Localizador', 'X7K2MP'),
            ],
            ['Presenta este billete en el embarque.', 'Documento generado por Book N Go.'],
        ),
        (
            'hotel_arts.pdf',
            'Confirmacion Hotel Arts',
            [
                ('Huesped', 'Maria Garcia'),
                ('Hotel', 'Hotel Arts Barcelona'),
                ('Check-in', '18 jul 2026'),
                ('Check-out', '21 jul 2026'),
                ('Habitacion', 'Deluxe Sea View'),
                ('Confirmacion', 'HA-938201'),
                ('Direccion', 'Marina 19-21, 08005 Barcelona'),
            ],
            ['Muestra esta confirmacion en la recepcion.', 'Documento generado por Book N Go.'],
        ),
        (
            'entrada_vip.pdf',
            'Entrada Concierto VIP',
            [
                ('Evento', 'Coldplay - Music of the Spheres'),
                ('Fecha', '19 jul 2026  |  21:00'),
                ('Venue', 'Estadi Olimpic Lluis Companys'),
                ('Zona', 'VIP Gold'),
                ('Asiento', 'Seccion A - Fila 3 - 15'),
                ('Titular', 'Maria Garcia'),
                ('Codigo', 'CP-VIP-48291'),
            ],
            ['Acceso por puerta VIP a partir de las 19:00.', 'Documento generado por Book N Go.'],
        ),
    ]

    for args in docs:
        make_pdf(*args, logo_reader=logo_reader, wm_reader=wm_reader)

    os.remove(wm_path)


if __name__ == '__main__':
    main()
