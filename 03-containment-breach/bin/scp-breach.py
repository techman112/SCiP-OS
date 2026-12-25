#!/usr/bin/env python3
"""
SCiP OS — Site-02 Containment Breach Emergency Overlay
Trigger: Ctrl+Alt+Shift+B | Override Passcode: O5-OVERRIDE
"""
import os
import subprocess
import sys
from PyQt6.QtCore import Qt, QTimer, QPropertyAnimation, QEasingCurve # type: ignore
from PyQt6.QtGui import QColor, QFont, QPainter, QPolygonF # type: ignore
from PyQt6.QtCore import QPointF # type: ignore
from PyQt6.QtWidgets import ( # type: ignore
    QApplication,
    QLabel,
    QLineEdit,
    QVBoxLayout,
    QWidget,
)

ALARM_PATH = "/usr/share/scp-breach/breach-alarm.mp3"
OVERRIDE_CODE = "O5-OVERRIDE"


class HazardBar(QWidget):
    def __init__(self, height=40, parent=None):
        super().__init__(parent)
        self.setFixedHeight(height)
        self.offset = 0.0
        self.stripe_w = 48.0

    def advance(self, px=2.0):
        self.offset = (self.offset + px) % (self.stripe_w * 2)
        self.update()

    def paintEvent(self, _event):
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing, False)
        w, h = self.width(), self.height()
        p.fillRect(0, 0, w, h, QColor("#0b0c0e"))

        red = QColor("#d61a2a")
        p.setBrush(red)
        p.setPen(Qt.PenStyle.NoPen)

        step = self.stripe_w * 2
        x = -step - h + self.offset
        while x < w + step:
            poly = QPolygonF([
                QPointF(x, h),
                QPointF(x + self.stripe_w, h),
                QPointF(x + self.stripe_w + h, 0),
                QPointF(x + h, 0),
            ])
            p.drawPolygon(poly)
            x += step


class BreachOverlay(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("SITE-02 CONTAINMENT BREACH")
        self.setWindowFlags(
            Qt.WindowType.FramelessWindowHint
            | Qt.WindowType.WindowStaysOnTopHint
            | Qt.WindowType.BypassWindowManagerHint
        )
        self.setStyleSheet("background-color: #0b0c0e;")
        self.setWindowOpacity(0.0)

        self.audio_proc = None
        self.closing = False

        layout = QVBoxLayout(self)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.setSpacing(0)

        self.top_bar = HazardBar(44)
        self.bot_bar = HazardBar(44)

        center = QWidget()
        center_layout = QVBoxLayout(center)
        center_layout.setAlignment(Qt.AlignmentFlag.AlignCenter)
        center_layout.setSpacing(14)

        title = QLabel("CONTAINMENT BREACH DETECTED")
        title.setAlignment(Qt.AlignmentFlag.AlignCenter)
        title.setFont(QFont("DejaVu Sans Mono", 36, QFont.Weight.Bold))
        title.setStyleSheet("color: #d61a2a; letter-spacing: 3px;")

        sub = QLabel(
            "SITE-02 EMERGENCY LOCKDOWN ACTIVE\n"
            "PROCEED IMMEDIATELY TO DESIGNATED BREACH SHELTER\n"
            "WORKSTATION INPUT SUSPENDED PENDING O5 OVERRIDE"
        )
        sub.setAlignment(Qt.AlignmentFlag.AlignCenter)
        sub.setFont(QFont("DejaVu Sans Mono", 13))
        sub.setStyleSheet("color: #c9d1d9; line-height: 1.6;")

        self.input = QLineEdit()
        self.input.setFixedWidth(320)
        self.input.setEchoMode(QLineEdit.EchoMode.Password)
        self.input.setPlaceholderText("ENTER OVERRIDE PASSCODE")
        self.input.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.input.setFont(QFont("DejaVu Sans Mono", 13))
        self.input.setStyleSheet(
            "QLineEdit {"
            "  background: #14171c;"
            "  color: #f0f3f6;"
            "  border: 1px solid #d61a2a;"
            "  padding: 9px 12px;"
            "}"
        )
        self.input.returnPressed.connect(self.check_override)

        self.status = QLabel("")
        self.status.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.status.setFont(QFont("DejaVu Sans Mono", 11))
        self.status.setStyleSheet("color: #e3717d;")

        center_layout.addWidget(title)
        center_layout.addWidget(sub)
        center_layout.addSpacing(12)
        center_layout.addWidget(self.input, alignment=Qt.AlignmentFlag.AlignCenter)
        center_layout.addWidget(self.status)

        layout.addWidget(self.top_bar)
        layout.addWidget(center, stretch=1)
        layout.addWidget(self.bot_bar)

        # 60 FPS ani
        self.anim_timer = QTimer(self)
        self.anim_timer.timeout.connect(self.tick_bars)
        self.anim_timer.start(16)

        self.start_audio()
        self.showFullScreen()
        self.input.setFocus()
        self.fade_in()

    def tick_bars(self):
        self.top_bar.advance(1.6)
        self.bot_bar.advance(1.6)

    def start_audio(self):
        if os.path.exists(ALARM_PATH):
            try:
                self.audio_proc = subprocess.Popen(
                    ["mpv", "--no-video", "--loop=inf", "--really-quiet", ALARM_PATH],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
            except FileNotFoundError:
                pass

    def stop_audio(self):
        if self.audio_proc and self.audio_proc.poll() is None:
            self.audio_proc.terminate()
            try:
                self.audio_proc.wait(timeout=1.5)
            except subprocess.TimeoutExpired:
                self.audio_proc.kill()

    def fade_in(self):
        self.fade_anim = QPropertyAnimation(self, b"windowOpacity")
        self.fade_anim.setDuration(350)
        self.fade_anim.setStartValue(0.0)
        self.fade_anim.setEndValue(1.0)
        self.fade_anim.setEasingCurve(QEasingCurve.Type.OutCubic)
        self.fade_anim.start()

    def fade_out_and_quit(self):
        if self.closing:
            return
        self.closing = True
        self.stop_audio()
        self.fade_anim = QPropertyAnimation(self, b"windowOpacity")
        self.fade_anim.setDuration(350)
        self.fade_anim.setStartValue(self.windowOpacity())
        self.fade_anim.setEndValue(0.0)
        self.fade_anim.setEasingCurve(QEasingCurve.Type.InCubic)
        self.fade_anim.finished.connect(QApplication.quit)
        self.fade_anim.start()

    def check_override(self):
        if self.input.text().strip() == OVERRIDE_CODE:
            self.status.setStyleSheet("color: #3ea36e;")
            self.status.setText("OVERRIDE ACCEPTED — STANDING DOWN")
            self.fade_out_and_quit()
        else:
            self.input.clear()
            self.status.setStyleSheet("color: #e3717d;")
            self.status.setText("INVALID OVERRIDE CREDENTIAL")

    def keyPressEvent(self, event):
        # Block Alt+F4 while active
        if event.key() == Qt.Key.Key_F4 and event.modifiers() == Qt.Key.AltModifier:
            event.ignore()
            return
        if event.key() == Qt.Key.Key_Escape:
            event.ignore()
            return
        super().keyPressEvent(event)

    def closeEvent(self, event):
        if not self.closing:
            event.ignore()
        else:
            self.stop_audio()
            event.accept()


if __name__ == "__main__":
    app = QApplication(sys.argv)
    win = BreachOverlay()
    sys.exit(app.exec())