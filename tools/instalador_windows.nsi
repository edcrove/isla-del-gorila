; Instalador de La Isla del Gorila para Windows (64 bits).
; Lo arma tools/instaladores.sh: makensis -DVERSION=... -DORIGEN=<carpeta exportada> -DSALIDA=<instalador.exe>
; Instala para el usuario (sin permisos de administrador) en
; %LOCALAPPDATA%\Programs\La Isla del Gorila, con accesos en el menú Inicio y
; el escritorio, y desinstalador en "Agregar o quitar programas".

Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"

!define NOMBRE "La Isla del Gorila"
!define CLAVE "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaIslaDelGorila"

Name "${NOMBRE} ${VERSION}"
OutFile "${SALIDA}"
InstallDir "$LOCALAPPDATA\Programs\${NOMBRE}"
InstallDirRegKey HKCU "Software\LaIslaDelGorila" "Carpeta"
RequestExecutionLevel user
ManifestDPIAware true
VIProductVersion "${VERSION}.0.0"
VIAddVersionKey "ProductName" "${NOMBRE}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "Instalador de ${NOMBRE}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Ver CREDITOS.txt"

!define MUI_ICON "${ORIGEN}/icono.ico"
!define MUI_UNICON "${ORIGEN}/icono.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${NOMBRE}.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Jugar ahora"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Spanish"

Section "Juego"
	SetOutPath "$INSTDIR"
	File /r "${ORIGEN}/*.*"
	WriteUninstaller "$INSTDIR\Desinstalar.exe"
	CreateDirectory "$SMPROGRAMS\${NOMBRE}"
	CreateShortcut "$SMPROGRAMS\${NOMBRE}\${NOMBRE}.lnk" "$INSTDIR\${NOMBRE}.exe" "" "$INSTDIR\icono.ico"
	CreateShortcut "$SMPROGRAMS\${NOMBRE}\Desinstalar.lnk" "$INSTDIR\Desinstalar.exe"
	CreateShortcut "$DESKTOP\${NOMBRE}.lnk" "$INSTDIR\${NOMBRE}.exe" "" "$INSTDIR\icono.ico"
	WriteRegStr HKCU "Software\LaIslaDelGorila" "Carpeta" "$INSTDIR"
	WriteRegStr HKCU "${CLAVE}" "DisplayName" "${NOMBRE}"
	WriteRegStr HKCU "${CLAVE}" "DisplayVersion" "${VERSION}"
	WriteRegStr HKCU "${CLAVE}" "DisplayIcon" "$INSTDIR\icono.ico"
	WriteRegStr HKCU "${CLAVE}" "InstallLocation" "$INSTDIR"
	WriteRegStr HKCU "${CLAVE}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
	WriteRegDWORD HKCU "${CLAVE}" "NoModify" 1
	WriteRegDWORD HKCU "${CLAVE}" "NoRepair" 1
SectionEnd

Section "Uninstall"
	Delete "$DESKTOP\${NOMBRE}.lnk"
	RMDir /r "$SMPROGRAMS\${NOMBRE}"
	RMDir /r "$INSTDIR"
	DeleteRegKey HKCU "${CLAVE}"
	DeleteRegKey HKCU "Software\LaIslaDelGorila"
SectionEnd
