Attribute VB_Name = "BuildControlBox"
' Build Control Box Assembly - SOLIDWORKS VBA macro
'
' What it does:
'   1. Imports each component .STEP file in this folder and saves it as a native .SLDPRT (IPS units).
'   2. Creates a new assembly, inserts KOAH_base.SLDPRT (opened only, never saved or changed)
'      fixed at the origin, then inserts and fixes every component in the layout below.
'   3. Saves "Control Box Assembly.SLDASM" in this folder.
'
' How to run:
'   Put this file, the .STEP files and a copy of KOAH_base.SLDPRT in one folder.
'   SOLIDWORKS > Tools > Macro > New, save the new macro in that same folder,
'   then in the VBA editor: File > Import File > choose this .bas > run "main".
'
' Layout positions are in inches, in KOAH_base coordinates (floor top is Z = 0.45 in).

Option Explicit

Const IN2M As Double = 0.0254
Const FLOOR_Z As Double = 0.45

Dim swApp As SldWorks.SldWorks
Dim folder As String
Dim asmTitle As String

Sub main()
    Set swApp = Application.SldWorks
    folder = swApp.GetCurrentMacroPathFolder
    If Right(folder, 1) <> "\" Then folder = folder & "\"

    Dim koahPath As String
    koahPath = folder & "KOAH_base.SLDPRT"
    If Dir(koahPath) = "" Then
        koahPath = InputBox("KOAH_base.SLDPRT was not found next to this macro." & vbCrLf & _
                            "Enter its full path:", "Control box", koahPath)
        If koahPath = "" Or Dir(koahPath) = "" Then
            MsgBox "KOAH_base.SLDPRT not found. Stopping.", vbExclamation
            Exit Sub
        End If
    End If

    ' ---- 1. STEP -> SLDPRT
    Dim names As Variant, i As Integer
    names = Array("Power Supply", "Ethernet Switch", "Camera Port Hub", "Display Port Hub", _
                  "Voltage Converter", "Mini Computer", "Special Mini Computer")
    For i = 0 To UBound(names)
        If Not ConvertStep(CStr(names(i))) Then Exit Sub
    Next i

    ' ---- 2. New assembly
    Dim tmpl As String
    tmpl = swApp.GetUserPreferenceStringValue(swUserPreferenceStringValue_e.swDefaultTemplateAssembly)
    Dim asmDoc As SldWorks.ModelDoc2
    Set asmDoc = swApp.NewDocument(tmpl, 0, 0, 0)
    If asmDoc Is Nothing Then
        MsgBox "Could not create an assembly. Set a default assembly template in " & _
               "Tools > Options > Default Templates, then run again.", vbExclamation
        Exit Sub
    End If
    asmDoc.Extension.SetUserPreferenceInteger swUserPreferenceIntegerValue_e.swUnitSystem, 0, swUnitSystem_e.swUnitSystem_IPS
    asmTitle = asmDoc.GetTitle

    ' open KOAH_base (read only use: it is never saved by this macro)
    Dim e As Long, w As Long, koah As SldWorks.ModelDoc2
    Set koah = swApp.OpenDoc6(koahPath, swDocumentTypes_e.swDocPART, swOpenDocOptions_e.swOpenDocOptions_Silent, "", e, w)
    If koah Is Nothing Then
        MsgBox "Could not open " & koahPath, vbExclamation
        Exit Sub
    End If
    swApp.ActivateDoc3 asmTitle, False, swRebuildOnActivation_e.swDontRebuildActiveDoc, e

    Dim swAssy As SldWorks.AssemblyDoc
    Set swAssy = asmDoc

    Place swAssy, koahPath, "KOAH_base", 0, 0, 0, 0
    '   arguments: part file, instance name, X, Y, Z (inches, KOAH_base coordinates), rotation about Z (degrees)
    ' back row: power + network
    Place swAssy, PartPath("Ethernet Switch"), "Ethernet Switch", -5.95, 2.825, FLOOR_Z, 0
    Place swAssy, PartPath("Voltage Converter"), "Voltage Converter", -2.375, 2.7, FLOOR_Z, -90
    ' power supply upside down: fan faces the case floor (vent hole below it at X 6.6, Y 3.0)
    PlaceFlipped swAssy, PartPath("Power Supply"), "Power Supply", 3.575, 3#, FLOOR_Z + 1.2
    ' left wall = I/O side
    Place swAssy, PartPath("Camera Port Hub"), "Camera Port Hub", -5.675, -1.2, FLOOR_Z, 180
    Place swAssy, PartPath("Display Port Hub"), "Display Port Hub", -4.375, -4.25, FLOOR_Z, 180
    ' boards
    Place swAssy, PartPath("Mini Computer"), "MC 4 (Display)", -2.125, -0.925, FLOOR_Z, 0
    Place swAssy, PartPath("Mini Computer"), "MC 1", 1.9, -0.9, FLOOR_Z, 0
    Place swAssy, PartPath("Mini Computer"), "MC 2", 5.9, -0.9, FLOOR_Z, 0
    Place swAssy, PartPath("Mini Computer"), "MC 3", 1.9, -3.9, FLOOR_Z, 0
    Place swAssy, PartPath("Special Mini Computer"), "Special MC", 5.9, -3.9, FLOOR_Z, 0

    asmDoc.ClearSelection2 True
    asmDoc.ForceRebuild3 False
    asmDoc.ShowNamedView2 "*Isometric", 7
    asmDoc.ViewZoomtofit2

    ' ---- 3. Save the assembly
    Dim ok As Boolean
    ok = asmDoc.Extension.SaveAs(folder & "Control Box Assembly.SLDASM", swSaveAsVersion_e.swSaveAsCurrentVersion, _
                                 swSaveAsOptions_e.swSaveAsOptions_Silent, Nothing, e, w)
    If ok Then
        MsgBox "Saved " & folder & "Control Box Assembly.SLDASM", vbInformation
    Else
        MsgBox "The assembly was built but could not be saved (error " & e & "). Use File > Save As.", vbExclamation
    End If
End Sub

Function PartPath(name As String) As String
    PartPath = folder & name & ".SLDPRT"
End Function

Function ConvertStep(name As String) As Boolean
    Dim stepPath As String, partFile As String
    stepPath = folder & name & ".STEP"
    partFile = folder & name & ".SLDPRT"
    ConvertStep = False
    If Dir(stepPath) = "" Then
        MsgBox "Missing " & stepPath, vbExclamation
        Exit Function
    End If

    Dim importData As Object, errs As Long, w As Long
    Set importData = swApp.GetImportFileData(stepPath)
    Dim doc As SldWorks.ModelDoc2
    Set doc = swApp.LoadFile4(stepPath, "r", importData, errs)
    If doc Is Nothing Then
        MsgBox "Could not import " & stepPath & " (error " & errs & ")", vbExclamation
        Exit Function
    End If
    If doc.GetType <> swDocumentTypes_e.swDocPART Then
        MsgBox name & ".STEP imported as an assembly, not a part. In Tools > Options > Import, " & _
               "turn off 'Map configuration data' / import multiple bodies as parts, then run again.", vbExclamation
        Exit Function
    End If
    doc.Extension.SetUserPreferenceInteger swUserPreferenceIntegerValue_e.swUnitSystem, 0, swUnitSystem_e.swUnitSystem_IPS
    Dim e As Long
    If Not doc.Extension.SaveAs(partFile, swSaveAsVersion_e.swSaveAsCurrentVersion, _
                                swSaveAsOptions_e.swSaveAsOptions_Silent, Nothing, e, w) Then
        MsgBox "Could not save " & partFile & " (error " & e & ")", vbExclamation
        Exit Function
    End If
    ' leave the part open: AddComponent needs it in memory
    ConvertStep = True
End Function

Sub PlaceFlipped(swAssy As SldWorks.AssemblyDoc, path As String, instName As String, x As Double, y As Double, z As Double)
    ' place, then turn 180 degrees about X (upside down); z is where the part's original bottom ends up
    Place swAssy, path, instName, x, y, z, 0, True
End Sub

Sub Place(swAssy As SldWorks.AssemblyDoc, path As String, instName As String, _
          x As Double, y As Double, z As Double, rotDeg As Double, Optional flipX As Boolean = False)
    Dim e As Long, w As Long
    If swApp.GetOpenDocumentByName(path) Is Nothing Then
        swApp.OpenDoc6 path, swDocumentTypes_e.swDocPART, swOpenDocOptions_e.swOpenDocOptions_Silent, "", e, w
        swApp.ActivateDoc3 asmTitle, False, swRebuildOnActivation_e.swDontRebuildActiveDoc, e
    End If

    Dim comp As SldWorks.Component2
    Set comp = swAssy.AddComponent5(path, swAddComponentConfigOptions_e.swAddComponentConfigOptions_CurrentSelectedConfig, _
                                    "", False, "", x * IN2M, y * IN2M, z * IN2M)
    If comp Is Nothing Then
        MsgBox "Could not insert " & path, vbExclamation
        Exit Sub
    End If

    ' exact placement: component origin at (x, y, z), rotated about Z
    Dim a As Double, d(15) As Double
    a = rotDeg * 3.14159265358979 / 180#
    d(0) = Cos(a): d(1) = Sin(a): d(2) = 0
    d(3) = -Sin(a): d(4) = Cos(a): d(5) = 0
    d(6) = 0: d(7) = 0: d(8) = 1
    If flipX Then
        d(3) = -d(3): d(4) = -d(4): d(5) = 0
        d(8) = -1
    End If
    d(9) = x * IN2M: d(10) = y * IN2M: d(11) = z * IN2M
    d(12) = 1
    Dim mu As SldWorks.MathUtility
    Set mu = swApp.GetMathUtility
    comp.Transform2 = mu.CreateTransform(d)

    On Error Resume Next
    comp.Name2 = instName
    On Error GoTo 0

    Dim m As SldWorks.ModelDoc2
    Set m = swAssy
    m.ClearSelection2 True
    comp.Select4 False, Nothing, False
    swAssy.FixComponent
    m.ClearSelection2 True
End Sub
