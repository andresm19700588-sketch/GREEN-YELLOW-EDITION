[Setup]
AppName=ANDRES evolutionz DJ PRO
AppVersion=0.1.0
AppPublisher=ANDRES evolutionz
CreateAppDir=no
UninstallFilesDir={localappdata}\ANDRESevolutionz
PrivilegesRequired=lowest
DisableWelcomePage=no
DisableReadyPage=yes
DisableProgramGroupPage=yes
DisableFinishedPage=yes
OutputDir=salida
OutputBaseFilename=ANDRES-evolutionz-DJ-PRO-Setup

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Files]
Source: "fondo.bmp"; Flags: dontcopy
Source: "skin.zip"; DestDir: "{code:Carpeta}\Skins"; DestName: "ANDRES-evolutionz-GREEN-YELLOW-skin.zip"; Flags: ignoreversion

[Code]
const WM_SYSCOMMAND = $0112; SC_MINIMIZE = $F020;
function GetSystemMetrics(n: Integer): Integer; external 'GetSystemMetrics@user32.dll stdcall';

var
  Ruta: TNewEdit;
  W: Integer;

function P(v: Integer): Integer;
begin
  Result := v * W div 1672;
end;

function Carpeta(Param: String): String;
begin
  Result := Ruta.Text;
end;

procedure Siguiente(Sender: TObject);
begin
  if Trim(Ruta.Text) = '' then
    MsgBox('Elige una carpeta de instalación.', mbError, MB_OK)
  else
    WizardForm.NextButton.OnClick(WizardForm.NextButton);
end;

procedure Cerrar(Sender: TObject);
begin
  WizardForm.Close;
end;

procedure Minimizar(Sender: TObject);
begin
  PostMessage(WizardForm.Handle, WM_SYSCOMMAND, SC_MINIMIZE, 0);
end;

procedure Examinar(Sender: TObject);
var D: String;
begin
  D := Ruta.Text;
  if BrowseForFolder('Carpeta de datos de VirtualDJ', D, True) then Ruta.Text := D;
end;

procedure Zona(X, Y, An, Al: Integer; Accion: TNotifyEvent);
var L: TLabel;
begin
  L := TLabel.Create(WizardForm);
  L.Parent := WizardForm;
  L.AutoSize := False;
  L.Transparent := True;
  L.Cursor := crHand;
  L.SetBounds(P(X), P(Y), P(An), P(Al));
  L.OnClick := Accion;
end;

procedure Ocultar;
begin
  WizardForm.OuterNotebook.Visible := False;
  WizardForm.Bevel.Visible := False;
  WizardForm.NextButton.Visible := False;
  WizardForm.BackButton.Visible := False;
  WizardForm.CancelButton.Visible := False;
end;

procedure InitializeWizard;
var Fondo: TBitmapImage; D: String;
begin
  W := GetSystemMetrics(0) * 85 div 100;
  if W > GetSystemMetrics(1) * 150 div 100 then W := GetSystemMetrics(1) * 150 div 100;
  if W > 1672 then W := 1672;

  WizardForm.BorderStyle := bsNone;
  WizardForm.ClientWidth := W;
  WizardForm.ClientHeight := P(941);
  WizardForm.Position := poScreenCenter;
  WizardForm.Left := (GetSystemMetrics(0) - W) div 2;
  WizardForm.Top := (GetSystemMetrics(1) - P(941)) div 2;

  ExtractTemporaryFile('fondo.bmp');
  Fondo := TBitmapImage.Create(WizardForm);
  Fondo.Parent := WizardForm;
  Fondo.SetBounds(0, 0, W, P(941));
  Fondo.Stretch := True;
  Fondo.Bitmap.LoadFromFile(ExpandConstant('{tmp}\fondo.bmp'));

  D := ExpandConstant('{localappdata}\VirtualDJ');
  if not DirExists(D) then D := ExpandConstant('{userdocs}\VirtualDJ');

  Ruta := TNewEdit.Create(WizardForm);
  Ruta.Parent := WizardForm;
  Ruta.BorderStyle := bsNone;
  Ruta.Color := $050505;
  Ruta.Font.Color := clWhite;
  Ruta.SetBounds(P(488), P(893), P(636), P(24));
  Ruta.Text := D;

  Zona(1352, 754, 280, 66, @Siguiente);
  Zona(1352, 838, 280, 64, @Cerrar);
  Zona(1146, 884, 50, 36, @Examinar);
  Zona(1472, 20, 44, 40, @Minimizar);
  Zona(1598, 20, 44, 40, @Cerrar);
  Ocultar;
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  Ocultar;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    MsgBox('Skin instalada en ' + Ruta.Text + '\Skins.' + #13#10 +
      'Ábrela desde VirtualDJ > Settings > Interface.' + #13#10 +
      'El plugin inteligente todavía no está incluido.', mbInformation, MB_OK);
end;
