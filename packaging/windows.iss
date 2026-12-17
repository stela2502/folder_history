[Setup]
AppId=FolderHistory
AppName=FolderHistory
AppVersion={#Version}
DefaultDirName={localappdata}\Programs\FolderHistory
DefaultGroupName=FolderHistory
PrivilegesRequired=lowest
OutputDir=..\packages
OutputBaseFilename=folder-history-{#Version}-windows-x86_64-setup
UninstallDisplayIcon={app}\folder-history.exe
ChangesEnvironment=yes
[Files]
Source: "..\dist\folder-history.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\folder-history-cli.exe"; DestDir: "{app}"; Flags: ignoreversion
[Icons]
Name: "{group}\FolderHistory"; Filename: "{app}\folder-history.exe"
[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var P, D: string;
begin
  if CurStep = ssPostInstall then begin
    D := ExpandConstant('{app}');
    if not RegQueryStringValue(HKCU, 'Environment', 'Path', P) then P := '';
    if Pos(';' + Lowercase(D) + ';', ';' + Lowercase(P) + ';') = 0 then begin
      if P <> '' then P := P + ';';
      RegWriteExpandStringValue(HKCU, 'Environment', 'Path', P + D);
    end;
  end;
end;
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var P, D: string; I: Integer;
begin
  if CurUninstallStep = usPostUninstall then begin
    D := ExpandConstant('{app}');
    if RegQueryStringValue(HKCU, 'Environment', 'Path', P) then begin
      P := ';' + P + ';';
      I := Pos(';' + Lowercase(D) + ';', Lowercase(P));
      if I > 0 then begin
        Delete(P, I, Length(D) + 1);
        Delete(P, 1, 1);
        Delete(P, Length(P), 1);
        RegWriteExpandStringValue(HKCU, 'Environment', 'Path', P);
      end;
    end;
  end;
end;
