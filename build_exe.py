import PyInstaller.__main__
import os
import shutil

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

main_py = os.path.join(BASE_DIR, "main.py")
qml_file = os.path.join(BASE_DIR, "ui.qml")

# 빌드 시작 전 이전 빌드 폴더 정리
for folder in ["build", "dist"]:
    if os.path.exists(folder):
        shutil.rmtree(folder)

PyInstaller.__main__.run([
    main_py,

    # exe 옵션
    "--name=LiveCaption",
    "--onefile",
    "--windowed",
    "--noconfirm",

    # QML 포함
    f"--add-data={qml_file};.",

    # ✅ PySide6 최소화 (중요한 모듈만)
    "--collect-submodules=PySide6.QtCore",
    "--collect-submodules=PySide6.QtGui",
    "--collect-submodules=PySide6.QtQml",

    # ✅ 불필요한 모듈 제외
    "--exclude-module=numpy",
    "--exclude-module=pandas",
    "--exclude-module=scipy",
    "--exclude-module=PIL",
    "--exclude-module=matplotlib",
    "--exclude-module=sklearn",
    "--exclude-module=pytest",
    "--exclude-module=setuptools",
    "--exclude-module=wheel",
    "--exclude-module=pip",
    "--exclude-module=tcl",
    "--exclude-module=tk",
    "--exclude-module=tkinter",

    # ✅ UPX 압축 (설치 필요: https://upx.github.io/)
    "--upx-dir=.",  # upx.exe가 현재 폴더에 있을 때

    # ✅ 최적화 플래그
    "--optimize=2",  # Python 바이트코드 최적화

    # ✅ 빌드 폴더 정리
    "--clean",
])

print("\n✅ 빌드 완료!")
print("   exe 파일: dist/LiveCaption.exe")