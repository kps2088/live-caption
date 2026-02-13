# ===== main.py =====

import os
import sys
import asyncio
import json
import threading
from PySide6.QtWidgets import QApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QObject, Signal, Slot, Property, Qt

class AppState(QObject):
    subtitleChanged = Signal(str)
    selectedLanguageChanged = Signal(str)
    languagesChanged = Signal()
    fontSizeChanged = Signal(float)
    backgroundOpacityChanged = Signal(float)
    themeChanged = Signal(str)
    portChanged = Signal(int)

    def __init__(self):
        super().__init__()
        self._subtitle_map = {}
        self._selected_language = ""
        self._languages = []
        self._font_size = 18.0
        self._background_opacity = 0.92
        self._theme = "dark"
        self._port = 0

    # ===== Selected Language =====
    @Property(str, notify=selectedLanguageChanged)
    def selectedLanguage(self):
        return self._selected_language

    @Slot(str)
    def setSelectedLanguage(self, value):
        if self._selected_language != value:
            self._selected_language = value
            self.selectedLanguageChanged.emit(value)

        # 🔥 선택 언어 바뀌면 자막 다시 계산
        self._emitSubtitle()

    # ===== Languages =====
    @Property(list, notify=languagesChanged)
    def languages(self):
        return self._languages
    
    @Slot(list)
    def setLanguages(self, langs):
        self._languages = list(langs)
        self.languagesChanged.emit()

        # 🔥 언어 리스트 갱신 시 기본 선택 보정
        if self._languages and self._selected_language == "":
            self.setSelectedLanguage(self._languages[0]["value"])

    # ===== Font Size =====
    @Property(float, notify=fontSizeChanged)
    def fontSize(self):
        return self._font_size

    @Slot(float)
    def setFontSize(self, size):
        self._font_size = size
        self.fontSizeChanged.emit(size)

    # ===== Background Opacity =====
    @Property(float, notify=backgroundOpacityChanged)
    def backgroundOpacity(self):
        return self._background_opacity

    @Slot(float)
    def setOpacity(self, value):
        self._background_opacity = value
        self.backgroundOpacityChanged.emit(value)

    # ===== Theme =====
    @Property(str, notify=themeChanged)
    def theme(self):
        return self._theme

    @Slot()
    def toggleTheme(self):
        self._theme = "light" if self._theme == "dark" else "dark"
        self.themeChanged.emit(self._theme)

    # ===== Port =====
    @Property(int, notify=portChanged)
    def port(self):
        return self._port

    # ===== Subtitle =====
    @Slot(dict)
    def setSubtitle(self, data):
        """
        data 예:
        { "en": "Ah ah", "ko": "아 아" }
        """
        self._subtitle_map = dict(data)
        self._emitSubtitle()

    def _emitSubtitle(self):
        if not self._selected_language:
            return

        text = self._subtitle_map.get(self._selected_language, "")
        self.subtitleChanged.emit(text)


state = AppState()

def resource_path(relative_path):
    if hasattr(sys, "_MEIPASS"):
        return os.path.join(sys._MEIPASS, relative_path)
    return os.path.join(os.path.abspath("."), relative_path)


async def handler(ws):
    """WebSocket 핸들러: 클라이언트로부터 메시지 수신"""
    try:
        async for msg in ws:
            data = json.loads(msg)

            if data.get("type") == "languages":
                state.setLanguages(data.get("languages", []))

            elif data.get("type") == "subtitle":
                state.setSubtitle(data.get("script", {}))

    except Exception as e:
        print(f"WebSocket 오류: {e}")
    finally:
        print("클라이언트 연결 종료")


async def websocket_server(port):
    """WebSocket 서버 시작"""
    try:
        import websockets
        async with websockets.serve(handler, "localhost", port):
            print(f"✅ WebSocket 서버 실행 중: ws://localhost:{port}")
            state._port = port
            state.portChanged.emit(port)
            await asyncio.Future()  # 무한 대기
    except OSError as e:
        print(f"❌ 포트 {port}는 이미 사용 중입니다. 다음 포트로 재시도...")
        await websocket_server(port + 1)


def start_ws():
    """WebSocket 서버 스레드에서 실행"""
    try:
        asyncio.run(websocket_server(5000))
    except KeyboardInterrupt:
        print("WebSocket 서버 종료")


def main():
    """메인 함수"""
    # WebSocket 서버를 백그라운드 스레드에서 시작
    ws_thread = threading.Thread(target=start_ws, daemon=True)
    ws_thread.start()

    # PySide6 GUI 애플리케이션 실행
    app = QApplication(sys.argv)
    
    # 작업 표시줄에 표시되도록 설정
    app.setApplicationName("Subtitle Display")
    app.setApplicationVersion("1.0")
    
    engine = QQmlApplicationEngine()
    engine.rootContext().setContextProperty("AppState", state)
    engine.load(resource_path("ui.qml"))

    if not engine.rootObjects():
        sys.exit(-1)

    sys.exit(app.exec())


if __name__ == "__main__":
    main()