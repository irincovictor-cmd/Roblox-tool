@echo off
setlocal
set "RCP=%~f0"
set "ROBLOX_MULTI_BAT=%~f0"
set "ROBLOX_LAUNCHER_MODE="
if /i "%~1"=="/launcher" goto launcher
if /i "%~1"=="/timer" (set "ROBLOX_LAUNCHER_MODE=timer"& goto launcher)
if /i "%~1"=="/afk" (set "ROBLOX_LAUNCHER_MODE=afk"& goto launcher)
if /i "%~1"=="/play" (set "ROBLOX_LAUNCHER_MODE=play"& goto launcher)
start "" powershell.exe -NoProfile -STA -WindowStyle Hidden -Command "$l=Get-Content -LiteralPath $env:RCP -Encoding UTF8; $i=[Array]::IndexOf($l,':PS'); $j=[Array]::IndexOf($l,':POWERSHELL'); if($i -lt 0 -or $j -le $i){exit 1}; & ([scriptblock]::Create(($l[($i+1)..($j-1)] -join [Environment]::NewLine)))"
exit /b
:launcher
powershell.exe -NoLogo -NoProfile -Command "$lines=Get-Content -LiteralPath $env:ROBLOX_MULTI_BAT -Encoding UTF8; $i=[Array]::IndexOf($lines, ':POWERSHELL'); if($i -lt 0){exit 1}; & ([scriptblock]::Create(($lines[($i+1)..($lines.Length-1)] -join [Environment]::NewLine)))"
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" pause
exit /b %RESULT%
:PS
try {
Add-Type -AssemblyName System.Windows.Forms,System.Drawing,Microsoft.VisualBasic
Add-Type -ReferencedAssemblies System.Drawing,System.Windows.Forms -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Text;
public static class W {
 [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Rt,B; }
 delegate bool EP(IntPtr h,IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(EP f,IntPtr l);
 [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
 [DllImport("user32.dll")] static extern int GetClassName(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h,uint cmd);
 [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int c);
 [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
 [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h,int x,int y,int w,int t,bool r);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h,out R r);
 [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h,int a,out R r,int s);
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
 [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int k);
 [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint c,uint t);
 [DllImport("user32.dll")] public static extern void keybd_event(byte v,byte s,uint f,UIntPtr e);
 [DllImport("user32.dll")] public static extern void mouse_event(uint f,int x,int y,uint d,UIntPtr e);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [StructLayout(LayoutKind.Sequential)] public struct P { public int X,Y; }
 [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h,out R r);
 [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h,ref P p);
 [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(P p);
 [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr h,uint flags);
 public static IntPtr RootAt(int x,int y){ var p=new P{X=x,Y=y}; var h=WindowFromPoint(p); return h==IntPtr.Zero?h:GetAncestor(h,2); }
 // Only consider visible, unowned top-level windows with a usable client area.
 public static bool Candidate(IntPtr h,uint expectedPid){
  if(h==IntPtr.Zero || !IsWindow(h) || !IsWindowVisible(h) || GetAncestor(h,2)!=h || GetWindow(h,4)!=IntPtr.Zero) return false;
  uint p; GetWindowThreadProcessId(h,out p); if(p!=expectedPid) return false;
  R r; return IsIconic(h) || (GetClientRect(h,out r) && r.Rt-r.L>=160 && r.B-r.T>=100);
 }
 public static int GameWindowScore(IntPtr h){
  var c=new StringBuilder(256); GetClassName(h,c,c.Capacity);
  if(String.Equals(c.ToString(),"WINDOWSCLIENT",StringComparison.OrdinalIgnoreCase)) return 3;
  var t=new StringBuilder(256); GetWindowText(h,t,t.Capacity);
  if(String.Equals(t.ToString().Trim(),"Roblox",StringComparison.OrdinalIgnoreCase)) return 2;
  return 0;
 }
 public static List<long[]> Wins(){ var l=new List<long[]>();
  EnumWindows((h,x)=>{ uint p; GetWindowThreadProcessId(h,out p);
   if(Candidate(h,p)){int score=GameWindowScore(h); if(score>0) l.Add(new long[]{h.ToInt64(),p,score});} return true; },IntPtr.Zero); return l; }
}
public static class Img {
 static Bitmap Grab(int x,int y,int w,int h){ var b=new Bitmap(w,h,PixelFormat.Format24bppRgb); using(var g=Graphics.FromImage(b)) g.CopyFromScreen(x,y,0,0,new Size(w,h)); return b; }
 public static void Save(string p,int x,int y,int w,int h){ using(var b=Grab(x,y,w,h)) b.Save(p,ImageFormat.Png); }
 public static double Diff(string p,int x,int y,int w,int h){
  using(var a=new Bitmap(p)) using(var b=Grab(x,y,w,h)){
   if(a.Width!=w||a.Height!=h) return 255;
   var r=new Rectangle(0,0,w,h);
   var da=a.LockBits(r,ImageLockMode.ReadOnly,PixelFormat.Format24bppRgb); var db=b.LockBits(r,ImageLockMode.ReadOnly,PixelFormat.Format24bppRgb);
   long sum=0,n=0;
   for(int j=0;j<h;j+=2){ long pa=da.Scan0.ToInt64()+(long)j*da.Stride, pb=db.Scan0.ToInt64()+(long)j*db.Stride;
    for(int i=0;i<w*3-2;i+=6){ for(int c=0;c<3;c++){ sum+=Math.Abs(Marshal.ReadByte(new IntPtr(pa+i+c))-Marshal.ReadByte(new IntPtr(pb+i+c))); n++; } } }
   a.UnlockBits(da); b.UnlockBits(db); return n==0?255:(double)sum/n; } }
}
'@
[void][W]::SetProcessDPIAware()
[Windows.Forms.Application]::EnableVisualStyles()
$created=$false;$panelMutex=New-Object Threading.Mutex($true,'Local\RobloxControlPanelV22',[ref]$created)
if(!$created){$panelMutex.Dispose();[void][Windows.Forms.MessageBox]::Show('Control Panel is already open.','Roblox Control Panel');return}
$sid=(Get-Process -Id $PID).SessionId
$data=Join-Path $env:LOCALAPPDATA 'RobloxDualLauncher'; [void][IO.Directory]::CreateDirectory("$data\snips")
$bat=$env:RCP
$cfg="$data\panel.json"; $srvf="$data\panel-servers.json"; $sdf="$data\panel-shutdown.txt"
$script:on=$false; $script:mode=0; $script:next=Get-Date; $script:down=@{}; $script:cap=$false; $script:rgn=$null
$script:seen=''; $script:armed=''; $script:seenAt=Get-Date; $script:slow=Get-Date

$script:detectedProcessCount=0
$script:detectedWindowCount=0
function Players {
  $ids=@{}; $best=@{}
  foreach($p in @(Get-Process -Name RobloxPlayerBeta -ErrorAction SilentlyContinue)){
    try { if($p.SessionId -eq $sid -and !$p.HasExited){ $p.Refresh(); $ids[[int]$p.Id]=$p } } catch { continue }
  }
  $script:detectedProcessCount=$ids.Count; $script:detectedWindowCount=0
  if(!$ids.Count){ return }
  foreach($e in [W]::Wins()){
    $id=[int]$e[1]; if($ids.ContainsKey($id) -and (!$best.ContainsKey($id) -or $e[2] -gt $best[$id][2])){ $best[$id]=$e }
  }
  foreach($id in @($ids.Keys | Sort-Object)){
    $p=$ids[$id]
    try {
      $p.Refresh(); if($p.HasExited){continue}
      $h=[IntPtr]::Zero
      if($best.ContainsKey($id)){ $h=[IntPtr]$best[$id][0] }
      # Fallback is the actual main window for this exact Roblox PID, not a title search.
      if(![W]::Candidate($h,[uint32]$id)){
        $h=$p.MainWindowHandle
        if(![W]::Candidate($h,[uint32]$id)){continue}
      }
      $mb=0; try{$mb=$p.WorkingSet64/1MB}catch{}
      $script:detectedWindowCount++
      [pscustomobject]@{Id=[int]$id; H=$h; MB=$mb}
    }catch{continue}
  }
}
function Focus($h) { if([W]::IsIconic($h)){[void][W]::ShowWindow($h,9)}
  [void][W]::SetForegroundWindow($h); Start-Sleep -Milliseconds 250; [W]::GetForegroundWindow() -eq $h }
function Frame($h) { $e=New-Object W+R; if([W]::DwmGetWindowAttribute($h,9,[ref]$e,16) -ne 0){ [void][W]::GetWindowRect($h,[ref]$e) }; $e }
function UnitBox($p,$x,$y,$items) { $c=Add ComboBox $p '' $x $y 120 28; $c.DropDownStyle='DropDownList'; [void]$c.Items.AddRange([object[]]$items); $c.SelectedIndex=0; $c }
function KeyOf([string]$k) { $u=$k.ToUpper()
  switch -Regex ($u) { '^(ESC|ESCAPE)$' {return 27} '^(ENTER|RETURN)$' {return 13} '^SPACE$' {return 32} '^TAB$' {return 9} '^(CTRL|CONTROL)$' {return 17} '^SHIFT$' {return 16} '^ALT$' {return 18}
    '^UP$' {return 38} '^DOWN$' {return 40} '^LEFT$' {return 37} '^RIGHT$' {return 39} '^[A-Z]$' {return [int][char]$u} '^[0-9]$' {return 48+[int]$u} '^F([1-9]|1[0-2])$' {return 111+[int]$u.Substring(1)} }
  try { return [int][Enum]::Parse([Windows.Forms.Keys],$k,$true) } catch { throw "Unknown key '$k'" } }
function Arrange { $a=@(Players); $n=$a.Count; if(!$n){ return }
  $s=[Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $X=$s.X; $Y=$s.Y; $Wd=$s.Width; $Ht=$s.Height; $q=@()
  if($n -eq 1){ $q+=,@($X,$Y,$Wd,$Ht) }
  elseif($n -eq 2){ $h2=[int]($Wd/2); $q+=,@($X,$Y,$h2,$Ht); $q+=,@(($X+$h2),$Y,($Wd-$h2),$Ht) }
  elseif($n -eq 3){ $h2=[int]($Wd/2); $v=[int]($Ht/2); $q+=,@($X,$Y,$h2,$Ht); $q+=,@(($X+$h2),$Y,($Wd-$h2),$v); $q+=,@(($X+$h2),($Y+$v),($Wd-$h2),($Ht-$v)) }
  else { $c=[int][Math]::Ceiling([Math]::Sqrt($n)); $rw=[int][Math]::Ceiling($n/$c)
    for($i=0;$i -lt $n;$i++){ $row=[int][Math]::Floor($i/$c); $cc=if($row -eq $rw-1){$n-($rw-1)*$c}else{$c}; $col=$i-$row*$c
      $x0=$X+[int]($Wd*$col/$cc); $x1=$X+[int]($Wd*($col+1)/$cc); $y0=$Y+[int]($Ht*$row/$rw); $y1=$Y+[int]($Ht*($row+1)/$rw); $q+=,@($x0,$y0,($x1-$x0),($y1-$y0)) } }
  for($i=0;$i -lt $n;$i++){ $h=$a[$i].H; $z=$q[$i]; [void][W]::ShowWindow($h,9); [void][W]::MoveWindow($h,$z[0],$z[1],$z[2],$z[3],$true)
    $w1=New-Object W+R; $e=New-Object W+R; [void][W]::GetWindowRect($h,[ref]$w1); [void][W]::DwmGetWindowAttribute($h,9,[ref]$e,16)
    $l=$e.L-$w1.L; $t=$e.T-$w1.T; $rr=$w1.Rt-$e.Rt; $b=$w1.B-$e.B
    [void][W]::MoveWindow($h,($z[0]-$l),($z[1]-$t),($z[2]+$l+$rr),($z[3]+$t+$b),$true) } }

$f=New-Object Windows.Forms.Form
$f.Text='Roblox Control Panel | V27 Preview'; $f.ClientSize='560,635'; $f.BackColor='#1e1f26'; $f.ForeColor='White'
$f.Font=New-Object Drawing.Font('Segoe UI',10); $f.FormBorderStyle='FixedSingle'; $f.MaximizeBox=$false; $f.TopMost=$true
function Add($type,$parent,$text,$x,$y,$w,$h) { $c=New-Object "Windows.Forms.$type"; $c.Text=$text; $c.SetBounds($x,$y,$w,$h); $parent.Controls.Add($c); $c }
function Btn($p,$t,$x,$y,$w,$act) { $b=Add Button $p $t $x $y $w 34; $b.FlatStyle='Flat'; $b.BackColor='#3a3d4d'; $b.Add_Click($act); $b }
function Num($p,$x,$y,$min,$max,$val,$dec=0) { $n=Add NumericUpDown $p '' $x $y 90 28; $n.DecimalPlaces=$dec; $n.Minimum=$min; $n.Maximum=$max; $n.Value=$val; $n }
$tabs=Add TabControl $f '' 8 8 544 574; $tabs.Font=New-Object Drawing.Font('Segoe UI',9)
function Page($t) { $p=New-Object Windows.Forms.TabPage $t; $p.BackColor='#1e1f26'; $tabs.TabPages.Add($p); $p }
$p0=Page 'Play'; $p1=Page 'Windows'; $pc=Page 'Auto Clicker'; $p2=Page 'Macros'; $p5=Page 'Shutdown'; $p6=Page 'Help'; $pu=Page 'Updates'
$pin=Add CheckBox $f 'Always on top' 397 590 155 22;$pin.Checked=$true;$pin.Add_CheckedChanged({$f.TopMost=$pin.Checked})
$status=Add Label $f 'Ready. Open Macros to create or run a saved action list.' 10 590 380 42

# ---- Windows tab
$list=Add ListBox $p1 '' 10 10 520 170
function Refresh1 {
  $a=@(Players); $items=@(); $i=0; $selectedId=-1
  if($list.SelectedIndex -ge 0 -and [string]$list.SelectedItem -match 'PID (\d+)'){ $selectedId=[int]$Matches[1] }
  foreach($p in $a){ $i++; $items+=('Window {0}   |   PID {1}   |   {2:N0} MB' -f $i,$p.Id,$p.MB) }
  if(($items -join '|') -ne (@($list.Items) -join '|')){
    $list.BeginUpdate(); try{$list.Items.Clear(); foreach($x in $items){[void]$list.Items.Add($x)}
      for($j=0;$j -lt $a.Count;$j++){if($a[$j].Id -eq $selectedId){$list.SelectedIndex=$j;break}}
    }finally{$list.EndUpdate()}
  }
  if($windowStatus){
    $windowStatus.Text=('Roblox processes: {0}   |   Game windows: {1}' -f $script:detectedProcessCount,$a.Count)
    $windowStatus.ForeColor=if($a.Count){[Drawing.Color]::LightGreen}else{[Drawing.Color]::Gold}
    $windowHint.Text=if($a.Count){'Games opened manually or by the launcher are listed here.'}elseif($script:detectedProcessCount){'Roblox is running, but its game window is not available yet. Open the game, then refresh.'}else{'No desktop Roblox Player detected in this Windows session.'}
  }
}
Btn $p1 'Focus selected' 10 190 125 { $p=GetSelectedPlayer; if($p){[void](Focus $p.H)} } | Out-Null
Btn $p1 'Arrange now' 140 190 125 { Arrange } | Out-Null
Btn $p1 'Minimize all' 270 190 125 { foreach($p in Players){ [void][W]::ShowWindow($p.H,6) } } | Out-Null
Btn $p1 'Close selected' 400 190 130 { $p=GetSelectedPlayer
  if($p -and [Windows.Forms.MessageBox]::Show("Close selected Roblox game (PID $($p.Id))?",'Confirm','YesNo') -eq 'Yes'){
    if([W]::Candidate($p.H,[uint32]$p.Id)){Stop-Process -Id $p.Id -ErrorAction SilentlyContinue};Refresh1
  } } | Out-Null
$auto=Add CheckBox $p1 'Arrange newly launched games (optional)' 10 236 520 28; $auto.Checked=$false
Add Label $p1 "Layouts: 1 = full screen, 2 = side by side, 3 = one big + two stacked, 4 or more = even grid.`nTurn off in-game fullscreen (F11) or windows can't be moved." 10 270 520 50 | Out-Null
$windowStatus=Add Label $p1 'Scanning for Roblox...' 10 330 520 25
$windowHint=Add Label $p1 '' 10 359 520 50
Btn $p1 'Refresh games' 10 414 160 {Refresh1} | Out-Null

# ---- Unified macro workspace (one editor for clicks, keys and image conditions)
$macroPath=Join-Path $data 'macros-v25.json'
$oldMacroPath=Join-Path $data 'macros-v22.json'
if(!(Test-Path $macroPath) -and (Test-Path $oldMacroPath)){Copy-Item -LiteralPath $oldMacroPath -Destination $macroPath}
$script:macros=New-Object Collections.ArrayList
$script:editing=$false; $script:editorOpen=$false; $script:macroWritable=$true; $script:conditionBranch=0
$script:on=$false; $script:run=$null; $script:held=$null; $script:due=[datetime]::MinValue
$script:phase='Idle'; $script:next=[datetime]::MinValue
$script:targets=@(); $script:targetIndex=0; $script:steps=@(); $script:stepIndex=0
$script:successful=0; $script:skipped=0; $script:target=$null; $script:matchedPoint=$null
$script:fixedTarget=$null; $script:once=$false; $script:clickAgain=$null
function MacroRecord($name,$repeat=15,$unit=1,$targetAll=$true,$steps=@(),$condition=$null,$otherwise=@()) {
    [pscustomobject]@{Name=[string]$name; Repeat=[double]$repeat; Unit=[int]$unit; All=[bool]$targetAll; Steps=@($steps); Condition=$condition; Otherwise=@($otherwise)}
}
function SetMacroStatus([string]$message) { $status.Text=$message; if($macroStatus){$macroStatus.Text=$message} }
function SaveMacros {
    if(!$script:macroWritable){ SetMacroStatus 'Macro file could not be read. Original kept; changes are not saved.'; return }
    try {
        $tmp=$macroPath+'.tmp'
        $obj=[pscustomobject]@{Version=1; Selected=$macroPick.SelectedIndex; Macros=@($script:macros.ToArray())}
        [IO.File]::WriteAllText($tmp,($obj|ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($false)))
        if([IO.File]::Exists($macroPath)){ [IO.File]::Replace($tmp,$macroPath,($macroPath+'.bak')) } else { [IO.File]::Move($tmp,$macroPath) }
    } catch { SetMacroStatus ('Could not save macros: '+$_.Exception.Message) }
}
function CurrentMacro { $i=$macroPick.SelectedIndex; if($i -ge 0 -and $i -lt $script:macros.Count){return $script:macros[$i]} }
function CurrentSteps { $m=CurrentMacro; if($m){ if($m.Condition -and $branch.SelectedIndex -eq 1){@($m.Otherwise)}else{@($m.Steps)} } }
function WriteSteps($steps) { $m=CurrentMacro; if(!$m){return}; if($m.Condition -and $branch.SelectedIndex -eq 1){$m.Otherwise=@($steps)}else{$m.Steps=@($steps)}; SaveMacros }
function DurationText([double]$ms) { if($ms -lt 1000){'{0:0} ms' -f $ms}elseif($ms -lt 60000){'{0:0.##} s' -f ($ms/1000)}elseif($ms -lt 3600000){'{0:0.##} min' -f ($ms/60000)}else{'{0:0.##} h' -f ($ms/3600000)} }
function ParseStep([string]$line) {
    if($line.StartsWith('Guard ')){
        $parts=$line -split ' ',3
        $guard=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($parts[1]))|ConvertFrom-Json
        $parsed=ParseStep $parts[2];$parsed|Add-Member NoteProperty Guard $guard;return $parsed
    }
    $v=$line.Trim() -split '\s+'; if(!$v[0]){throw 'Empty step.'}
    $ci=[Globalization.CultureInfo]::InvariantCulture; $word=$v[0].ToLowerInvariant(); $ms=100; $loc='center'; $x=0.5; $y=0.5
    if($word -eq 'wait'){ if($v.Count -ne 2){throw 'Invalid wait.'}; $ms=[double]::Parse($v[1],$ci); $kind='wait' }
    elseif($word -match '^(click|doubleclick|rightclick|holdclick)(point|frame|match)?$'){
        $kind=$Matches[1]; $suffix=$Matches[2]; $index=1
        if($suffix -eq 'point' -or $suffix -eq 'frame'){
            if($v.Count -lt 3){throw 'Missing click point.'}; $loc=$suffix; $x=[double]::Parse($v[1],$ci); $y=[double]::Parse($v[2],$ci); $index=3
            if($x -lt 0 -or $x -gt 1 -or $y -lt 0 -or $y -gt 1){throw 'Click point is outside the window.'}
        } elseif($suffix -eq 'match'){$loc='match'}
        if($kind -eq 'holdclick'){if($v.Count -ne ($index+1)){throw 'Invalid mouse hold.'}; $ms=[double]::Parse($v[$index],$ci)}elseif($v.Count -eq ($index+1)){$ms=[double]::Parse($v[$index],$ci)}elseif($v.Count -eq $index){$ms=50}else{throw 'Invalid click step.'}
    } else {
        $kind='key'; $key=$v[0]; [void](KeyOf $key)
        if($v.Count -gt 2){throw 'Invalid key step.'}; if($v.Count -eq 2){$ms=[double]::Parse($v[1],$ci)}
    }
    if([double]::IsNaN($ms) -or [double]::IsInfinity($ms) -or $ms -lt 1 -or $ms -gt 86400000){throw 'Duration must be between 1 ms and 24 hours.'}
    if($kind -ne 'wait' -and $ms -gt 60000){throw 'A key or mouse hold cannot exceed 60 seconds.'}
    [pscustomobject]@{Kind=$kind; Key=$key; Ms=[int]$ms; Location=$loc; X=$x; Y=$y}
}
function DescribeStep([string]$line){
    try { $s=ParseStep $line; if($s.Guard){$plain=($line -split ' ',3)[2];return ('[Image '+$s.Guard.Threshold+'%] '+(DescribeStep $plain))}; $where=switch($s.Location){'point'{'saved point'} 'frame'{'legacy point'} 'match'{'image center'} default{'window center'}}
        switch($s.Kind){'wait'{"Wait $(DurationText $s.Ms)"} 'key'{if($s.Ms -le 150){"Tap $($s.Key)"}else{"Hold $($s.Key) for $(DurationText $s.Ms)"}} 'holdclick'{"Hold mouse for $(DurationText $s.Ms) at $where"} 'doubleclick'{"Double-click $where"} 'rightclick'{"Right-click $where"} default{"Click $where ($(DurationText $s.Ms))"}}
    }catch{"Invalid step: $line"}
}
function RefreshSteps { $stepList.Items.Clear(); $i=0; foreach($line in @(CurrentSteps)){ $i++; [void]$stepList.Items.Add(('{0:00}   {1}' -f $i,(DescribeStep $line))) } }
function UpdateMacroEditor {
    $script:editing=$true
    try {
        $m=CurrentMacro; $has=$null -ne $m
        foreach($c in @($renameMacro,$copyMacro,$deleteMacro,$targetBox,$repeatNum,$repeatUnit,$captureImage,$removeImage,$testImage,$branch,$stepList,$addStep,$editStep,$copyStep,$removeStep,$upStep,$downStep,$runOnce,$runMacro)){ $c.Enabled=$has -and !$script:on }
        if(!$has){ $conditionText.Text='No macro selected.'; $stepList.Items.Clear(); return }
        $targetBox.SelectedIndex=if($m.All){0}else{1}; $repeatNum.Value=[decimal][Math]::Max(0.1,[Math]::Min(86400000,[double]$m.Repeat)); $repeatUnit.SelectedIndex=[Math]::Max(0,[Math]::Min(3,[int]$m.Unit))
        foreach($c in @($captureImage,$removeImage,$testImage,$branch,$thresholdBtn,$conditionText)){$c.Visible=($null -ne $m.Condition)}
        if($m.Condition){$stepList.SetBounds(10,248,520,142)}else{$stepList.SetBounds(10,180,520,210)}
        $branch.Enabled=(!$script:on -and $null -ne $m.Condition); if(!$m.Condition){$branch.SelectedIndex=0}
        $thresholdBtn.Enabled=(!$script:on -and $null -ne $m.Condition);$removeImage.Enabled=(!$script:on -and $null -ne $m.Condition); $testImage.Enabled=(!$script:on -and $null -ne $m.Condition -and !$m.Condition.NeedsCapture)
        $conditionText.Text=if(!$m.Condition){'No condition - always run the actions below.'}elseif($m.Condition.NeedsCapture){'Imported image rule: capture the image again before running.'}else{"Image condition: $($m.Condition.W)x$($m.Condition.H) px | $($m.Condition.Threshold)% similarity required"}
        RefreshSteps
    } finally {$script:editing=$false}
}
function ReloadMacroList([int]$selection){ $script:editing=$true; try{$macroPick.Items.Clear(); foreach($m in $script:macros){[void]$macroPick.Items.Add($m.Name)}; if($script:macros.Count){$macroPick.SelectedIndex=[Math]::Max(0,[Math]::Min($selection,$script:macros.Count-1))}}finally{$script:editing=$false}; UpdateMacroEditor }
function EditSetting { if($script:editing -or $script:on){return}; $m=CurrentMacro; if($m){$m.All=($targetBox.SelectedIndex -eq 0); $m.Repeat=[double]$repeatNum.Value; $m.Unit=$repeatUnit.SelectedIndex; SaveMacros} }
function GetClientFrame([IntPtr]$h) { $r=New-Object W+R; $p=New-Object W+P; if(![W]::GetClientRect($h,[ref]$r) -or ![W]::ClientToScreen($h,[ref]$p)){return $null}; if($r.Rt -le 0 -or $r.B -le 0){return $null}; [pscustomobject]@{X=$p.X;Y=$p.Y;W=$r.Rt;H=$r.B} }
function OwnPoint([IntPtr]$h,[int]$x,[int]$y) { $fr=GetClientFrame $h; if(!$fr -or $x -lt $fr.X -or $x -ge ($fr.X+$fr.W) -or $y -lt $fr.Y -or $y -ge ($fr.Y+$fr.H)){return $false}; [W]::RootAt($x,$y) -eq $h }
function PlayerAt([int]$x,[int]$y) { foreach($p in @(Players)){if(OwnPoint $p.H $x $y){return $p}} }
function CaptureRegion([bool]$pointOnly) {
    $v=[Windows.Forms.SystemInformation]::VirtualScreen; $st=@{a=$null;b=$null}; $o=New-Object Windows.Forms.Form
    $o.FormBorderStyle='None';$o.StartPosition='Manual';$o.Bounds=$v;$o.TopMost=$true;$o.Opacity=0.28;$o.BackColor='Black';$o.Cursor='Cross';$o.ShowInTaskbar=$false;$o.KeyPreview=$true
    $o.Add_MouseDown({$st.a=[Windows.Forms.Cursor]::Position;$st.b=$st.a;if($pointOnly){$o.Close()}})
    $o.Add_MouseMove({if($st.a -and !$pointOnly){$st.b=[Windows.Forms.Cursor]::Position;$o.Invalidate()}})
    $o.Add_Paint({param($sender,$e) if($st.a -and $st.b -and !$pointOnly){$e.Graphics.FillRectangle([Drawing.Brushes]::White,[Math]::Min($st.a.X,$st.b.X)-$v.X,[Math]::Min($st.a.Y,$st.b.Y)-$v.Y,[Math]::Abs($st.a.X-$st.b.X),[Math]::Abs($st.a.Y-$st.b.Y))}})
    $o.Add_MouseUp({if(!$pointOnly -and $st.a){$st.b=[Windows.Forms.Cursor]::Position;$o.Close()}})
    $o.Add_KeyDown({if($_.KeyCode -eq 'Escape'){$st.a=$null;$o.Close()}})
    try{[void]$o.ShowDialog()}finally{$o.Dispose()}
    if(!$st.a -or !$st.b){return $null}
    if($pointOnly){return [pscustomobject]@{X=$st.a.X;Y=$st.a.Y;W=1;H=1}}
    $w=[Math]::Abs($st.a.X-$st.b.X);$h=[Math]::Abs($st.a.Y-$st.b.Y)
    if($w -lt 8 -or $h -lt 8){return $null}
    [pscustomobject]@{X=[Math]::Min($st.a.X,$st.b.X);Y=[Math]::Min($st.a.Y,$st.b.Y);W=$w;H=$h}
}
function PickPoint($dialog){
    $dialog.Hide();$f.Hide(); try{Start-Sleep -Milliseconds 180;$z=CaptureRegion $true;Start-Sleep -Milliseconds 120;if(!$z){return $null};$p=PlayerAt $z.X $z.Y;if(!$p){return $null};$r=GetClientFrame $p.H;[pscustomobject]@{X=($z.X-$r.X)/[double]$r.W;Y=($z.Y-$r.Y)/[double]$r.H}}finally{$f.Show();$dialog.Show();$dialog.Activate()}
}
function CaptureActionImage($dialog) {
    if([Windows.Forms.MessageBox]::Show('Drag a small box around a stable picture inside a visible Roblox game. Esc cancels. Use the same game-window size when running the macro.','Capture image condition','OKCancel') -ne 'OK'){return}
    $wasEditor=$script:editorOpen;$script:editorOpen=$true;if($dialog){$dialog.Hide()};$f.Hide();$candidate=$null
    try{Start-Sleep -Milliseconds 180;$z=CaptureRegion $false;Start-Sleep -Milliseconds 180;if(!$z){return};$p=PlayerAt $z.X $z.Y
        if(!$p -or !(OwnPoint $p.H ($z.X+$z.W-1) ($z.Y+$z.H-1)) -or !(OwnPoint $p.H ($z.X+$z.W-1) $z.Y) -or !(OwnPoint $p.H $z.X ($z.Y+$z.H-1))){throw 'Capture must be completely inside one visible Roblox window.'}
        $r=GetClientFrame $p.H; $png=Join-Path "$data\snips" ([guid]::NewGuid().ToString('N')+'.png');[Img]::Save($png,$z.X,$z.Y,$z.W,$z.H);if(!(Test-Path -LiteralPath $png)){throw 'Image file was not saved.'}
        $candidate=[pscustomobject]@{Png=$png;X=($z.X-$r.X)/[double]$r.W;Y=($z.Y-$r.Y)/[double]$r.H;W=$z.W;H=$z.H;ClientW=$r.W;ClientH=$r.H;Threshold=90;NeedsCapture=$false;WindowPid=$p.Id;WindowHandle=$p.H.ToInt64().ToString();WindowStarted=(Get-Process -Id $p.Id -ErrorAction Stop).StartTime.ToUniversalTime().Ticks.ToString();Scope='strict'}
    }catch{[void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Capture failed')}finally{$script:editorOpen=$wasEditor;$f.Show();if($dialog){$dialog.Show();$dialog.Activate()}else{$f.Activate()}}
    return $candidate
}
function NewCondition {
    $m=CurrentMacro;if(!$m -or $script:on){return};$candidate=CaptureActionImage $null
    if($candidate){$m.Condition=$candidate;$branch.SelectedIndex=0;UpdateMacroEditor;SaveMacros;SetMacroStatus 'Legacy macro-wide image captured.'}
}
function GuardWindowMatches($condition,[IntPtr]$h){
    if(!$condition -or $condition.Scope -eq 'across'){return $true}
    if(!$condition.WindowPid -or !$condition.WindowHandle -or !$condition.WindowStarted){return $false}
    try{
        if($h.ToInt64().ToString() -ne [string]$condition.WindowHandle){return $false}
        if(![W]::Candidate($h,[uint32]$condition.WindowPid)){return $false}
        return ((Get-Process -Id ([int]$condition.WindowPid) -ErrorAction Stop).StartTime.ToUniversalTime().Ticks.ToString() -eq [string]$condition.WindowStarted)
    }catch{return $false}
}
function MatchCondition($condition,[IntPtr]$h){
    if(!(GuardWindowMatches $condition $h)){throw 'Wrong window or unbound capture. Recapture for this session.'}
    if(!$condition -or $condition.NeedsCapture){throw 'Capture the image condition first.'};$r=GetClientFrame $h
    if(!$r -or [Math]::Abs($r.W-[int]$condition.ClientW) -gt 2 -or [Math]::Abs($r.H-[int]$condition.ClientH) -gt 2){throw 'Window size changed; arrange or recapture the image.'}
    $x=$r.X+[int]($r.W*[double]$condition.X);$y=$r.Y+[int]($r.H*[double]$condition.Y);$w=[int]$condition.W;$height=[int]$condition.H
    foreach($pt in @(@($x,$y),@(($x+$w-1),$y),@($x,($y+$height-1)),@(($x+$w-1),($y+$height-1)),@(($x+[int]($w/2)),($y+[int]($height/2))))){if(!(OwnPoint $h $pt[0] $pt[1])){throw 'Image region is covered or outside the game.'}}
    $similarity=100-([Img]::Diff([string]$condition.Png,$x,$y,$w,$height)/2.55)
    [pscustomobject]@{Hit=($similarity -ge [double]$condition.Threshold);Similarity=$similarity;X=$x+[int]($w/2);Y=$y+[int]($height/2)}
}
function GetSelectedPlayer { $a=@(Players);$i=$list.SelectedIndex; if($i -ge 0 -and $i -lt $list.Items.Count -and [string]$list.Items[$i] -match 'PID (\d+)'){ $id=[int]$Matches[1];$a|Where-Object {$_.Id -eq $id}|Select-Object -First 1 } }
function TestConditionUi {
    $m=CurrentMacro;if(!$m -or !$m.Condition){return};$p=GetSelectedPlayer;if(!$p){$p=@(Players)|Select-Object -First 1};if(!$p){SetMacroStatus 'Open a Roblox window first.';return}
    try{if(!(Focus $p.H)){throw 'Could not focus the game. Select it in Windows and retry.'};$r=MatchCondition $m.Condition $p.H;SetMacroStatus ('Image score {0:N1}% / required {1}% - {2}' -f $r.Similarity,$m.Condition.Threshold,$(if($r.Hit){'MATCH'}else{'NO MATCH'}));$f.Activate()}catch{SetMacroStatus $_.Exception.Message}
}
function EditStepDialog([string]$existing='') {
    $d=New-Object Windows.Forms.Form;$d.Text='Macro action';$d.ClientSize='420,480';$d.StartPosition='CenterParent';$d.FormBorderStyle='FixedDialog';$d.MaximizeBox=$false;$d.MinimizeBox=$false;$d.BackColor='#22242d';$d.ForeColor='White';$d.Font=$f.Font
    Add Label $d 'Action' 14 16 100 24|Out-Null;$kindBox=Add ComboBox $d '' 126 12 278 28;$kindBox.DropDownStyle='DropDownList';[void]$kindBox.Items.AddRange([object[]]@('Tap key','Hold key','Click','Double-click','Right-click','Hold mouse','Wait'))
    Add Label $d 'Key' 14 54 100 24|Out-Null;$keyBox=Add ComboBox $d '' 126 50 278 28;$keyBox.DropDownStyle='DropDownList';[void]$keyBox.Items.AddRange([object[]](@('Esc','Space','Enter','Tab','Shift','Ctrl','Alt','Up','Down','Left','Right')+(65..90|ForEach-Object{[string][char]$_})+(0..9|ForEach-Object{"$_"})+(1..12|ForEach-Object{"F$_"})));$keyBox.SelectedIndex=0
    Add Label $d 'Duration' 14 92 100 24|Out-Null;$duration=Num $d 126 88 0.001 86400000 120 3;$duration.Width=120; $units=UnitBox $d 252 88 @('milliseconds','seconds','minutes','hours')
    Add Label $d 'Click at' 14 130 100 24|Out-Null;$where=Add ComboBox $d '' 126 126 278 28;$where.DropDownStyle='DropDownList';[void]$where.Items.AddRange([object[]]@('Window center','Captured point','Matched image center'));$where.SelectedIndex=0
    $ctx=@{Point=$null;Frame=$false;Result=$null;Guard=$null};$pointText=Add Label $d 'No point captured' 14 168 245 38
    $pick=Btn $d 'Pick point' 270 164 134 { $q=PickPoint $d;if($q){$ctx.Point=$q;$ctx.Frame=$false;$where.SelectedIndex=1;$pointText.Text=('Point: {0:P0} across, {1:P0} down' -f $q.X,$q.Y)}else{$pointText.Text='No visible Roblox point selected.'} }
    $preview=Add PictureBox $d '' 14 210 115 75;$preview.SizeMode='Zoom'
    $imageLabel=Add Label $d 'Optional image check' 140 210 264 22
    $matchNum=Num $d 314 238 60 100 90;Add Label $d 'Match %' 234 241 80 22|Out-Null
    $showPreview={if($preview.Image){$preview.Image.Dispose();$preview.Image=$null};if($ctx.Guard -and (Test-Path -LiteralPath $ctx.Guard.Png)){ $im=[Drawing.Image]::FromFile($ctx.Guard.Png);try{$preview.Image=New-Object Drawing.Bitmap($im)}finally{$im.Dispose()};$imageLabel.Text=if($ctx.Guard.WindowStarted){'Image saved - verify window and region'}else{'Old capture - recapture for strict mode'}}else{$imageLabel.Text='Optional image check'}}
    $captureStep=Btn $d 'Capture image' 140 270 135 {$q=CaptureActionImage $d;if($q){$ctx.Guard=$q;$scopeBox.SelectedIndex=0;& $showPreview}}
    $clearStep=Btn $d 'Remove image' 279 270 125 {$ctx.Guard=$null;& $showPreview}
    $testStep=Btn $d 'Test captured image' 140 306 264 {
        if(!$ctx.Guard){$err.Text='Capture an image first.';return};$ctx.Guard.Threshold=[int]$matchNum.Value;$ctx.Guard|Add-Member -NotePropertyName Scope -NotePropertyValue $(if($scopeBox.SelectedIndex -eq 1){'across'}else{'strict'}) -Force;$p=GetSelectedPlayer;if($ctx.Guard.Scope -eq 'strict'){$p=@(Players|Where-Object {GuardWindowMatches $ctx.Guard $_.H})|Select-Object -First 1}elseif(!$p){$p=@(Players)|Select-Object -First 1};if(!$p){$err.Text='Original game not found. Recapture image.';return}
        $d.Hide();$f.Hide();try{if(!(Focus $p.H)){throw 'Could not focus game.'};Start-Sleep -Milliseconds 180;$q=MatchCondition $ctx.Guard $p.H;$err.Text=('Score {0:N1}% / {1}% required' -f $q.Similarity,$ctx.Guard.Threshold)}catch{$err.Text=$_.Exception.Message}finally{$f.Show();$d.Show();$d.Activate()}
    }
    $scopeBox=Add ComboBox $d '' 14 344 390 28;$scopeBox.DropDownStyle='DropDownList';[void]$scopeBox.Items.AddRange([object[]]@('Strict: original window and region','Across targets: same relative region'));$scopeBox.SelectedIndex=0
    $err=Add Label $d '' 14 382 390 42;$err.ForeColor='#ffb454'
    $save=Btn $d 'Save action' 14 430 190 {
        try{$ci=[Globalization.CultureInfo]::InvariantCulture;$k=$kindBox.SelectedIndex;$ms=[long]([double]$duration.Value*@(1,1000,60000,3600000)[$units.SelectedIndex]);$suffix='';$pos=''
            if($k -ge 2 -and $k -le 5){if($where.SelectedIndex -eq 1){if(!$ctx.Point){throw 'Pick a point first.'};$suffix=if($ctx.Frame){'Frame'}else{'Point'};$pos=' '+$ctx.Point.X.ToString('R',$ci)+' '+$ctx.Point.Y.ToString('R',$ci)}elseif($where.SelectedIndex -eq 2){$m=CurrentMacro;if(!$ctx.Guard -and (!$m.Condition -or $branch.SelectedIndex -eq 1)){throw 'Capture an action image first, or use a legacy match branch.'};$suffix='Match'}}
            $line=switch($k){0{"$($keyBox.Text) $ms"}1{"$($keyBox.Text) $ms"}2{"Click$suffix$pos $ms"}3{"DoubleClick$suffix$pos $ms"}4{"RightClick$suffix$pos $ms"}5{"HoldClick$suffix$pos $ms"}6{"Wait $ms"}default{throw 'Choose an action.'}}
            if($ctx.Guard){$ctx.Guard.Threshold=[int]$matchNum.Value;$ctx.Guard|Add-Member -NotePropertyName Scope -NotePropertyValue $(if($scopeBox.SelectedIndex -eq 1){'across'}else{'strict'}) -Force;if($ctx.Guard.Scope -eq 'strict' -and !$ctx.Guard.WindowStarted){throw 'Recapture this old image to bind it to its original window.'};$encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($ctx.Guard|ConvertTo-Json -Compress)));$line="Guard $encoded $line"};[void](ParseStep $line);$ctx.Result=$line;$d.DialogResult='OK';$d.Close()
        }catch{$err.Text=$_.Exception.Message}
    };$save.BackColor='#2e8b57';$cancel=Btn $d 'Cancel' 214 430 190 {$d.DialogResult='Cancel';$d.Close()};$d.CancelButton=$cancel
    $update={ $k=$kindBox.SelectedIndex;$keyBox.Enabled=($k -eq 0 -or $k -eq 1);$duration.Enabled=$true;$units.Enabled=$duration.Enabled;$where.Enabled=($k -ge 2 -and $k -le 5);$pick.Enabled=$where.Enabled -and $where.SelectedIndex -eq 1 }
    $kindBox.Add_SelectedIndexChanged($update);$where.Add_SelectedIndexChanged($update);$kindBox.SelectedIndex=0
    if($existing){try{$s=ParseStep $existing;$kindBox.SelectedIndex=switch($s.Kind){'key'{if($s.Ms -le 150){0}else{1}}'click'{2}'doubleclick'{3}'rightclick'{4}'holdclick'{5}'wait'{6}};if($s.Kind -eq 'key'){if(!$keyBox.Items.Contains($s.Key)){[void]$keyBox.Items.Add($s.Key)};$keyBox.SelectedItem=$s.Key};$duration.Value=[decimal]$s.Ms;if($s.Guard){$ctx.Guard=$s.Guard;$matchNum.Value=$s.Guard.Threshold;if($s.Guard.Scope -eq 'across'){$scopeBox.SelectedIndex=1};& $showPreview};if($s.Location -eq 'point' -or $s.Location -eq 'frame'){$ctx.Point=[pscustomobject]@{X=$s.X;Y=$s.Y};$ctx.Frame=($s.Location -eq 'frame');$where.SelectedIndex=1;$pointText.Text=('Point: {0:P0} across, {1:P0} down' -f $s.X,$s.Y)}elseif($s.Location -eq 'match'){$where.SelectedIndex=2}}catch{$err.Text='Old action needs editing.'}}
    & $update;$script:editorOpen=$true;try{[void]$d.ShowDialog($f);return $ctx.Result}finally{$script:editorOpen=$false;if($preview.Image){$preview.Image.Dispose()};$d.Dispose()}
}
# Macro page. One library, one sequence, one set of run controls.
Add Label $p2 'MY MACROS' 10 10 520 23|Out-Null
$macroPick=Add ComboBox $p2 '' 10 36 294 28;$macroPick.DropDownStyle='DropDownList'
$newMacro=Btn $p2 'New' 310 32 70 { $n=[Microsoft.VisualBasic.Interaction]::InputBox('Name for this macro:','New macro','New macro');if(!$n.Trim()){return};[void]$script:macros.Add((MacroRecord $n.Trim()));ReloadMacroList ($script:macros.Count-1);SaveMacros }
$copyMacro=Btn $p2 'Copy' 384 32 70 { $m=CurrentMacro;if(!$m){return};$n=[Microsoft.VisualBasic.Interaction]::InputBox('Name for the copy:','Copy macro',($m.Name+' copy'));if(!$n.Trim()){return};$copy=$m|ConvertTo-Json -Depth 12|ConvertFrom-Json;$copy.Name=$n.Trim();[void]$script:macros.Add($copy);ReloadMacroList ($script:macros.Count-1);SaveMacros }
$renameMacro=Btn $p2 'Rename' 458 32 72 {$m=CurrentMacro;if(!$m){return};$n=[Microsoft.VisualBasic.Interaction]::InputBox('New name:','Rename macro',$m.Name);if($n.Trim()){$i=$macroPick.SelectedIndex;$m.Name=$n.Trim();ReloadMacroList $i;SaveMacros}}
$deleteMacro=Btn $p2 'Delete macro' 10 72 126 {$i=$macroPick.SelectedIndex;if($i -ge 0 -and [Windows.Forms.MessageBox]::Show('Delete this saved macro?','Confirm','YesNo') -eq 'Yes'){$script:macros.RemoveAt($i);ReloadMacroList ($i-1);SaveMacros}}
Add Label $p2 'Target' 147 79 56 24|Out-Null;$targetBox=Add ComboBox $p2 '' 208 75 322 28;$targetBox.DropDownStyle='DropDownList';[void]$targetBox.Items.AddRange([object[]]@('All running Roblox windows','Selected window (Windows tab)'));$targetBox.SelectedIndex=0
Add Label $p2 'Repeat after each pass' 10 118 180 24|Out-Null;$repeatNum=Num $p2 194 114 0.1 86400000 15 1;$repeatUnit=UnitBox $p2 290 114 @('seconds','minutes','hours','milliseconds');$repeatUnit.SelectedIndex=1
$conditionText=Add Label $p2 'No condition - always run actions.' 10 151 520 24;$conditionText.ForeColor='#9ad1ff'
$captureImage=Btn $p2 'Capture / replace image' 10 175 210 {NewCondition}
$testImage=Btn $p2 'Test image' 224 175 100 {TestConditionUi}
$removeImage=Btn $p2 'Remove condition' 328 175 202 {$m=CurrentMacro;if($m -and [Windows.Forms.MessageBox]::Show('Remove this condition and its no-match steps? Match steps will become normal actions. Replace any image-center clicks before running.','Confirm','YesNo') -eq 'Yes'){$m.Condition=$null;$m.Otherwise=@();$branch.SelectedIndex=0;UpdateMacroEditor;SaveMacros}}
Add Label $p2 'Action list' 10 219 130 24|Out-Null;$branch=Add ComboBox $p2 '' 142 215 260 28;$branch.DropDownStyle='DropDownList';[void]$branch.Items.AddRange([object[]]@('Always / if image matches','If image does not match'));$branch.SelectedIndex=0
$thresholdBtn=Btn $p2 'Match %' 410 211 120 {$m=CurrentMacro;if(!$m -or !$m.Condition){SetMacroStatus 'Capture an image first.';return};$v=[Microsoft.VisualBasic.Interaction]::InputBox('Required similarity (60-100 percent):','Image condition',[string]$m.Condition.Threshold);$n=0;if([int]::TryParse($v,[ref]$n) -and $n -ge 60 -and $n -le 100){$m.Condition.Threshold=$n;UpdateMacroEditor;SaveMacros}}
$stepList=Add ListBox $p2 '' 10 248 520 142;$stepList.Font=New-Object Drawing.Font('Segoe UI',10)
$addStep=Btn $p2 '+ Action' 10 398 90 {$line=EditStepDialog;if($line){$l=@(CurrentSteps);$l+=@($line);WriteSteps $l;RefreshSteps;$stepList.SelectedIndex=$l.Count-1}}
$editStep=Btn $p2 'Edit' 104 398 78 {$i=$stepList.SelectedIndex;$l=@(CurrentSteps);if($i -ge 0){$line=EditStepDialog $l[$i];if($line){$l[$i]=$line;WriteSteps $l;RefreshSteps;$stepList.SelectedIndex=$i}}}
$copyStep=Btn $p2 'Copy' 186 398 78 {$i=$stepList.SelectedIndex;$l=New-Object Collections.ArrayList;foreach($s in @(CurrentSteps)){[void]$l.Add($s)};if($i -ge 0){$l.Insert($i+1,$l[$i]);WriteSteps @($l.ToArray());RefreshSteps;$stepList.SelectedIndex=$i+1}}
$removeStep=Btn $p2 'Remove' 268 398 94 {$i=$stepList.SelectedIndex;$l=New-Object Collections.ArrayList;foreach($s in @(CurrentSteps)){[void]$l.Add($s)};if($i -ge 0){$l.RemoveAt($i);WriteSteps @($l.ToArray());RefreshSteps;if($l.Count){$stepList.SelectedIndex=[Math]::Min($i,$l.Count-1)}}}
$upStep=Btn $p2 'Up' 366 398 78 {$i=$stepList.SelectedIndex;$l=@(CurrentSteps);if($i -gt 0){$s=$l[$i-1];$l[$i-1]=$l[$i];$l[$i]=$s;WriteSteps $l;RefreshSteps;$stepList.SelectedIndex=$i-1}}
$downStep=Btn $p2 'Down' 448 398 82 {$i=$stepList.SelectedIndex;$l=@(CurrentSteps);if($i -ge 0 -and $i -lt $l.Count-1){$s=$l[$i+1];$l[$i+1]=$l[$i];$l[$i]=$s;WriteSteps $l;RefreshSteps;$stepList.SelectedIndex=$i+1}}
$runOnce=Btn $p2 'Run once' 10 444 160 {StartMacro $true};$runMacro=Btn $p2 'Start repeating (F6)' 176 444 220 {StartMacro $false};$runMacro.BackColor='#2e8b57';$stopMacro=Btn $p2 'Stop (F8)' 402 444 128 {Stop1};$stopMacro.BackColor='#86434a';$stopMacro.Enabled=$false
$macroStatus=Add Label $p2 'Saved automatically. Use Run once to test.' 10 486 520 48;$macroStatus.ForeColor='#9ad1ff'
$macroPick.Add_SelectedIndexChanged({if(!$script:editing -and !$script:on){$branch.SelectedIndex=0;UpdateMacroEditor;SaveMacros}});$branch.Add_SelectedIndexChanged({if(!$script:editing){RefreshSteps}})
$targetBox.Add_SelectedIndexChanged({EditSetting});$repeatNum.Add_ValueChanged({EditSetting});$repeatUnit.Add_SelectedIndexChanged({EditSetting})
$stepPreview=Add PictureBox $p2 '' 435 484 95 55;$stepPreview.SizeMode='Zoom';$macroStatus.Width=420
$stepList.Add_SelectedIndexChanged({if($stepPreview.Image){$stepPreview.Image.Dispose();$stepPreview.Image=$null};$i=$stepList.SelectedIndex;$lines=@(CurrentSteps);if($i -ge 0 -and $i -lt $lines.Count){try{$q=ParseStep $lines[$i];if($q.Guard -and (Test-Path -LiteralPath $q.Guard.Png)){$im=[Drawing.Image]::FromFile($q.Guard.Png);try{$stepPreview.Image=New-Object Drawing.Bitmap($im)}finally{$im.Dispose()}}}catch{}}})
$stepList.Add_DoubleClick({if($editStep.Enabled){$editStep.PerformClick()}})

# ---- Standalone auto clicker
$script:clickPoints=New-Object Collections.ArrayList
$clickConfig=Join-Path $data 'clicker-v25.json'
Add Label $pc 'AUTO CLICKER - saved points' 10 12 520 26|Out-Null
$clickTarget=Add ComboBox $pc '' 10 48 520 28;$clickTarget.DropDownStyle='DropDownList';[void]$clickTarget.Items.AddRange([object[]]@('All running Roblox windows','Selected window (Windows tab)'));$clickTarget.SelectedIndex=0
Add Label $pc 'Delay after pass (ms)' 10 90 220 24|Out-Null;$clickDelay=Num $pc 240 86 20 86400000 500;$clickDelay.Width=150
$clickList=Add ListBox $pc '' 10 130 520 230
function SaveClicker {try{[IO.File]::WriteAllText($clickConfig,([pscustomobject]@{Points=@($script:clickPoints.ToArray());Delay=[int]$clickDelay.Value;All=($clickTarget.SelectedIndex -eq 0);TopMost=$pin.Checked}|ConvertTo-Json -Depth 5))}catch{SetMacroStatus $_.Exception.Message}}
function RefreshClicker {$clickList.Items.Clear();$i=0;foreach($pt in $script:clickPoints){$i++;[void]$clickList.Items.Add(('{0}. {1:P1} across, {2:P1} down' -f $i,$pt.X,$pt.Y))}}
function DragClickPoint($initial=$null) {
    $p=GetSelectedPlayer;if(!$p){$p=@(Players)|Select-Object -First 1};if(!$p){SetMacroStatus 'Open a visible game first.';return}
    $script:editorOpen=$true;$f.Hide();$o=$null;$confirm=$null;$positionTimer=$null
    try{if(!(Focus $p.H)){throw 'Could not focus game.'};$r=GetClientFrame $p.H;if(!$r){throw 'No client area.'}
        $o=New-Object Windows.Forms.Form;$o.FormBorderStyle='None';$o.StartPosition='Manual';$o.Size='44,44';$o.Location=New-Object Drawing.Point(($r.X+[int]($r.W/2)-22),($r.Y+[int]($r.H/2)-22));if($initial){$o.Location=New-Object Drawing.Point(($r.X+[int](($r.W-1)*$initial.X)-22),($r.Y+[int](($r.H-1)*$initial.Y)-22))};$o.TopMost=$true;$o.ShowInTaskbar=$false;$o.BackColor='Red';$o.Opacity=0.75;$o.KeyPreview=$true
        $path=New-Object Drawing.Drawing2D.GraphicsPath;$path.AddEllipse(0,0,44,44);$o.Region=New-Object Drawing.Region($path);$path.Dispose();$drag=@{Down=$false;X=0;Y=0;Result=$false}
        $o.Add_MouseDown({if($_.Button -eq 'Left'){$drag.Down=$true;$drag.X=$_.X;$drag.Y=$_.Y;$o.Capture=$true}})
        $o.Add_MouseMove({if($drag.Down){$pos=[Windows.Forms.Cursor]::Position;$o.Location=New-Object Drawing.Point(($pos.X-$drag.X),($pos.Y-$drag.Y))}})
        $o.Add_MouseUp({$drag.Down=$false;$o.Capture=$false})
        $o.Add_Paint({param($sender,$e)$e.Graphics.DrawLine([Drawing.Pens]::White,12,22,32,22);$e.Graphics.DrawLine([Drawing.Pens]::White,22,12,22,32)})
        $o.Add_KeyDown({if($_.KeyCode -eq 'Enter'){$drag.Result=$true;$o.Close()}elseif($_.KeyCode -eq 'Escape'){$o.Close()}})
        $confirm=New-Object Windows.Forms.Form
        $confirm.Text='Confirm click position';$confirm.ClientSize='350,100';$confirm.TopMost=$true;$confirm.StartPosition='Manual';$confirm.FormBorderStyle='FixedToolWindow';$confirm.ShowInTaskbar=$true;$confirm.KeyPreview=$true
        $confirm.Location=[Drawing.Point]::new($r.X+10,$r.Y+10)
        $coords=Add Label $confirm 'Drag the circle. Enter saves, Esc cancels.' 8 8 334 30
        $yes=Btn $confirm 'Confirm position' 8 48 165 {$drag.Result=$true;$o.Close()}
        $no=Btn $confirm 'Cancel' 180 48 160 {$o.Close()}
        $confirm.AcceptButton=$yes;$confirm.CancelButton=$no
        $confirm.Add_FormClosing({if($o -and !$o.IsDisposed -and $o.Visible){$o.Close()}})
        $positionTimer=New-Object Windows.Forms.Timer;$positionTimer.Interval=100
        $positionTimer.Add_Tick({$coords.Text=('Drag circle | X: {0}, Y: {1}' -f ($o.Left+22),($o.Top+22))})
        $o.Add_Shown({$confirm.Show($o);$positionTimer.Start();$confirm.Activate()})
        [void]$o.ShowDialog();if($positionTimer){$positionTimer.Stop()};if($confirm){$confirm.Dispose();$confirm=$null};if(!$drag.Result){return};$x=$o.Left+22;$y=$o.Top+22;$o.Dispose();$o=$null;Start-Sleep -Milliseconds 150
        if(!(OwnPoint $p.H $x $y)){throw 'Point is outside or covered by another window.'};$r=GetClientFrame $p.H;[pscustomobject]@{X=($x-$r.X)/[double][Math]::Max(1,$r.W-1);Y=($y-$r.Y)/[double][Math]::Max(1,$r.H-1)}
    }catch{SetMacroStatus $_.Exception.Message}finally{if($positionTimer){$positionTimer.Stop();$positionTimer.Dispose()};if($confirm){$confirm.Dispose()};if($o){$o.Dispose()};$f.Show();$f.TopMost=$pin.Checked;$f.Activate();$script:editorOpen=$false}
}
$addClick=Btn $pc '+ Add point' 10 370 165 {$q=DragClickPoint;if($q){[void]$script:clickPoints.Add($q);RefreshClicker;SaveClicker}}
$moveClick=Btn $pc 'Move point' 180 370 165 {$i=$clickList.SelectedIndex;if($i -ge 0){$q=DragClickPoint $script:clickPoints[$i];if($q){$script:clickPoints[$i]=$q;RefreshClicker;SaveClicker}}}
$deleteClick=Btn $pc 'Remove point' 350 370 180 {$i=$clickList.SelectedIndex;if($i -ge 0){$script:clickPoints.RemoveAt($i);RefreshClicker;SaveClicker}}
$clickOnce=Btn $pc 'Run once' 10 418 150 {StartMacro $true $true}
$clickStart=Btn $pc 'Start (F6)' 166 418 190 {StartMacro $false $true};$clickStart.BackColor='#2e8b57'
$clickStop=Btn $pc 'Stop (F8)' 362 418 168 {Stop1};$clickStop.Enabled=$false
Add Label $pc 'Click points use relative game coordinates. Markers disappear before input. F8 stops.' 10 462 520 55|Out-Null
try{if(Test-Path $clickConfig){$db=Get-Content -LiteralPath $clickConfig -Raw|ConvertFrom-Json;foreach($pt in @($db.Points)){if($pt){[void]$script:clickPoints.Add($pt)}};$clickDelay.Value=$db.Delay;$clickTarget.SelectedIndex=if($db.All){0}else{1};if($db.PSObject.Properties['TopMost']){$pin.Checked=[bool]$db.TopMost}}}catch{SetMacroStatus 'Could not load clicker settings.'}
RefreshClicker;$clickDelay.Add_ValueChanged({SaveClicker});$clickTarget.Add_SelectedIndexChanged({SaveClicker});$pin.Add_CheckedChanged({SaveClicker})
# ---- Shutdown tab (same task name as the console launcher)
Add Label $p5 'Shut the whole PC down at:' 10 20 250 24 | Out-Null
$dt=Add DateTimePicker $p5 '' 270 16 140 28; $dt.Format='Custom'; $dt.CustomFormat='h:mm tt'; $dt.ShowUpDown=$true; $dt.Value=(Get-Date).AddHours(1)
$sd=Add Label $p5 'Checking schedule...' 10 130 520 90; $sd.Font=New-Object Drawing.Font('Segoe UI',11)
$taskName='RobloxLauncherShutdown-'+[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$script:shutdownChecked=[datetime]::MinValue
function RefreshShutdown([bool]$force=$false){
  if(!$force -and ((Get-Date)-$script:shutdownChecked).TotalSeconds -lt 15){return};$script:shutdownChecked=Get-Date
  try{$task=Get-ScheduledTask -TaskName $taskName -TaskPath '\' -ErrorAction SilentlyContinue;$info=if($task){Get-ScheduledTaskInfo -TaskName $taskName -TaskPath '\' -ErrorAction Stop}
    if($info -and $info.NextRunTime -gt (Get-Date)){$e=$info.NextRunTime;$rem=$e-(Get-Date);$sd.Text="Shutdown: $($e.ToString('f'))`nin $([Math]::Floor($rem.TotalHours))h $($rem.Minutes)m"}
    elseif(Test-Path -LiteralPath $sdf){$sd.Text='An older panel recorded a shutdown. Windows countdown status cannot be verified here.'}
    else{$sd.Text='No launcher shutdown scheduled.'}
  }catch{$sd.Text='Could not read Windows shutdown task.'}
}
Btn $p5 'Schedule shutdown' 10 70 255 {
  $when=(Get-Date).Date.Add($dt.Value.TimeOfDay);if($when -le (Get-Date)){$when=$when.AddDays(1)}
  if([Windows.Forms.MessageBox]::Show("Schedule shutdown on $($when.ToString('f'))? Save your work first.",'Confirm','YesNo') -ne 'Yes'){return}
  try{$action=New-ScheduledTaskAction -Execute (Join-Path $env:SystemRoot 'System32\shutdown.exe') -Argument '/s /t 0';$trigger=New-ScheduledTaskTrigger -Once -At $when
    $principal=New-ScheduledTaskPrincipal -UserId $taskName.Substring('RobloxLauncherShutdown-'.Length) -LogonType Interactive -RunLevel Limited
    $settings=New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
    Register-ScheduledTask -TaskName $taskName -TaskPath '\' -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description 'One-time user-confirmed Roblox launcher shutdown' -Force -ErrorAction Stop|Out-Null
    RefreshShutdown $true; $status.Text='Shutdown task saved. Check the displayed schedule.'
  }catch{$status.Text='Shutdown not scheduled: '+$_.Exception.Message}
}|Out-Null
Btn $p5 'Cancel launcher task' 275 70 255 {
  try{if(Get-ScheduledTask -TaskName $taskName -TaskPath '\' -ErrorAction SilentlyContinue){Unregister-ScheduledTask -TaskName $taskName -TaskPath '\' -Confirm:$false -ErrorAction Stop;$status.Text='Launcher shutdown task canceled.'}else{$status.Text='No launcher task to cancel.'};RefreshShutdown $true}catch{$status.Text=$_.Exception.Message}
}|Out-Null
Add Label $p5 "Works when the panel closes. Save your work first. Keep Windows awake and signed in. A previously scheduled Windows countdown may still be active; cancel it separately if needed." 10 235 520 75|Out-Null
# ---- Help tab
$helpSrc=@'
# Roblox Control Panel
Type in the search box above to jump to anything. Highlighted words are things you click or press.

## Quick start
1. **Add accounts (first time only):** open the **Play** tab, click **Manage accounts**, choose **2** in the console window, sign in through Edge and paste a game link. Then click **Reload list**.
2. **Play:** tick the accounts you want and click **PLAY SELECTED**. Confirm in the console window. Your games tile themselves automatically.
3. **Games already running?** Do not start a new batch unless you intend to close the current games. Everything in the panel still works on them.

## Saved games
- Click **Add game**, paste a public game link or Place ID, and name it. Existing account game IDs are imported on first use.
- Choose **All selected accounts play one public game**, pick a favorite, tick accounts and press **PLAY SELECTED**. Their individual defaults are not overwritten. Switching launches a new batch after confirmation.
- Use **Edit / rename** or **Remove game** to manage favorites. To keep different games per account, choose the first play mode.

## Private server
- Click **Add** in the private server library, type a name, then paste the full Roblox private server link.
- Pick it in the box, choose **All selected accounts join one private server**, then **PLAY SELECTED**.
- Every account must be allowed to join (the server owner sets that). Links are stored encrypted for your Windows user.

## Windows tab
- Lists every running game with its memory use. **Focus**, **Minimize all** or **Close** them.
- **Auto-arrange** tiles the windows: 1 = full screen, 2 = side by side, 3 = one big + two stacked, 4 or more = grid.
> Turn off in-game fullscreen (**F11**) or the windows cannot be moved.

## Macros and Auto Clicker
- V25: capture and test an optional image inside each action editor. A non-match skips that action.
- Auto Clicker: drag the red marker and press Enter to save. Esc cancels.
- The Always on top checkbox is suspended while input runs to avoid covering the game.
- Pick a saved macro or click **New**. **Copy** makes a reusable copy; settings save automatically.
- Choose **All running Roblox windows** or **Selected window** (select its PID on the Windows tab).
- Click **+ Action** to add a key, click, mouse hold or wait. Double-click a step to edit it. Use **Copy**, **Remove**, **Up** and **Down** to organize the list.
- For a click, choose **Captured point**, then **Pick point**. Click on a visible game in the capture overlay; this does not send a game click. Coordinates are relative to the game client area. Keep the same in-game layout.
- Optional: **Capture / replace image** selects a fixed image region. Set the match percentage and choose actions for match or no-match. **Test image** checks the selected game or first available game. This compares pixels at the captured region; it does not search the whole screen or recognize text. Recapture if the game size changes.
- **Run once** tests one pass. **Start repeating** runs a complete action list for each target, then waits the configured time. **F8** stops; **F6** starts or stops while the panel is on Macros. Closing the panel stops its macro.
- Keep games visible and the PC unlocked. The panel skips unsafe or unfocused windows. A sent input is not proof Roblox acted on it.
- Old key and click steps are imported; older image rules need recapture. Legacy click targets may need to be selected again.

## Updates
- The Updates tab checks the private GitHub main branch. Stop input and close the launcher console before installing or rolling back. Personal data is stored separately.

## Shutdown
- Pick a time and click **Schedule shutdown**. **Cancel shutdown** undoes it. It still works if you close the panel.

## Hotkeys
- **F6** start / stop the selected macro
- **F8** emergency stop

## Troubleshooting
- **Windows tab is empty:** check the process and game-window counts. Open or restore a desktop Roblox game and click Refresh games. The list also refreshes every 2 seconds when inputs are not held.
- **Clicks or keys do nothing:** Roblox must not run as administrator and its window must be visible.
- **Click misses the spot:** edit the action and pick its point again.
- **Image never matches:** capture a smaller stable area and test the match percentage. Keep the original window size.
! Many games ban auto-clicking and AFK macros. Check the game's rules and use at your own risk.
'@
Add Label $p6 'Search:' 10 14 70 24 | Out-Null; $hs=Add TextBox $p6 '' 80 10 320 28; $hc=Add Label $p6 '' 410 14 120 24
$help=Add RichTextBox $p6 '' 10 46 520 430; $help.ReadOnly=$true; $help.BackColor='#1b1c22'; $help.ForeColor='White'; $help.BorderStyle='None'; $help.DetectUrls=$false
function HA([string]$text,[single]$size,[bool]$bold,$color) { $st=$help.TextLength; $help.Select($st,0)
  $help.SelectionFont=New-Object Drawing.Font('Segoe UI',$size,$(if($bold){[Drawing.FontStyle]::Bold}else{[Drawing.FontStyle]::Regular})); $help.SelectionColor=$color; $help.SelectedText=$text
  $term=$hs.Text.Trim(); if($term){ $i=$text.IndexOf($term,[StringComparison]::OrdinalIgnoreCase)
    while($i -ge 0){ $help.Select($st+$i,$term.Length); $help.SelectionBackColor='Yellow'; $help.SelectionColor='Black'; $script:hCnt++; if($script:hFirst -lt 0){ $script:hFirst=$st+$i }
      $i=$text.IndexOf($term,$i+$term.Length,[StringComparison]::OrdinalIgnoreCase) }
    $help.Select($help.TextLength,0); $help.SelectionBackColor=$help.BackColor } }
function HelpBuild { $script:hCnt=0; $script:hFirst=-1; $help.Clear()
  foreach($line in ($helpSrc -split "`r?`n")){ $sz=10.5; $bd=$false; $col='#e6e6e6'; $t=$line; $pre=''
    if($line.StartsWith('# ')){ $t=$line.Substring(2); $sz=16; $bd=$true; $col='#5ac8fa' }
    elseif($line.StartsWith('## ')){ $t=$line.Substring(3); $sz=12.5; $bd=$true; $col='#ffd866'; HA "`n" 6 $false $col }
    elseif($line.StartsWith('! ')){ $t=$line.Substring(2); $pre='WARNING: '; $col='#ffb454' }
    elseif($line.StartsWith('> ')){ $t=$line.Substring(2); $pre='TIP: '; $col='#7ee787' }
    elseif($line.StartsWith('- ')){ $t=$line.Substring(2); $pre=([string][char]0x2022)+' ' }
    if($pre){ HA $pre $sz $true $col }
    $parts=$t -split '\*\*'; for($i=0;$i -lt $parts.Count;$i++){ if($parts[$i]){ if($i % 2 -eq 1 -and $sz -lt 12){ HA $parts[$i] $sz $true '#9ad1ff' } else { HA $parts[$i] $sz $bd $col } } }
    HA "`n" $sz $false $col }
  $help.Select(0,0); if($script:hFirst -ge 0){ $help.Select($script:hFirst,0) }; $help.ScrollToCaret()
  $hc.Text=if($hs.Text.Trim()){ "$($script:hCnt) found" }else{ '' } }
$hs.Add_TextChanged({ HelpBuild })

# ---- Play tab
Add Label $p0 'Tick the accounts to play' 10 8 520 24 | Out-Null
$acc=Add CheckedListBox $p0 '' 10 34 520 118; $acc.CheckOnClick=$true
$script:accountKeys=@();$script:accountGames=@()
function ExpandPanelAccounts($node){if($node -is [array]){foreach($x in $node){ExpandPanelAccounts $x}}elseif($null -ne $node){$node}}
function LoadAcc {
  $old=@();foreach($i in @($acc.CheckedIndices)){if($i -lt $script:accountKeys.Count){$old+=@($script:accountKeys[$i])}}
  $acc.Items.Clear();$script:accountKeys=@();$script:accountGames=@();$db="$data\accounts-edge-v13.json"
  try{if(Test-Path -LiteralPath $db){$j=ConvertFrom-Json -InputObject (Get-Content -LiteralPath $db -Raw -Encoding UTF8)
    foreach($x in @(ExpandPanelAccounts $j)){if(!$x.Profile -or $x.Profile -notmatch '^(Main|Alternate|Account-[a-f0-9]{32})$'){throw 'Invalid account record.'};$n=if($x.Username){"$($x.Name) (@$($x.Username))"}else{[string]$x.Name};$index=$acc.Items.Add($n);$script:accountKeys+=@([string]$x.Profile);$script:accountGames+=@([string]$x.PlaceId);if($old -contains $x.Profile){$acc.SetItemChecked($index,$true)}}}
    if(!$acc.Items.Count){$status.Text='No accounts yet. Click Manage accounts.'}
  }catch{$acc.Items.Clear();$script:accountKeys=@();$script:accountGames=@();$status.Text='Could not read account list. Open Manage accounts.'}
}
$script:launcherProcess=$null
function Launcher($arg) { if(!(Test-Path -LiteralPath $bat)){ $status.Text='Roblox Tool.bat is missing.'; return $false }
  if($script:launcherProcess -and !$script:launcherProcess.HasExited){$status.Text='Close the open launcher console first.';return $false}
  if(!$arg){$arg='/launcher'}; $script:launcherProcess=Start-Process -FilePath $bat -ArgumentList $arg -PassThru; return $true }
Btn $p0 'Select all' 10 158 170 { for($i=0;$i -lt $acc.Items.Count;$i++){ $acc.SetItemChecked($i,$true) } } | Out-Null
Btn $p0 'Reload list' 186 158 170 { LoadAcc; if($script:gamesWritable -and !(Test-Path -LiteralPath $gamePath)){LoadGames} } | Out-Null
Btn $p0 'Manage accounts' 362 158 168 { [void](Launcher $null) } | Out-Null
# Public game library is separate from account defaults and encrypted private invites.
$gamePath=Join-Path $data 'saved-games-v23.json'
$script:games=@();$script:gamesWritable=$true
Add Label $p0 'Play mode' 10 200 85 24 | Out-Null
$playMode=Add ComboBox $p0 '' 102 198 428 28; $playMode.DropDownStyle='DropDownList'
[void]$playMode.Items.AddRange([object[]]@('Each account uses its own saved game','All selected accounts play one public game','All selected accounts join one private server'));$playMode.SelectedIndex=0
Add Label $p0 'Saved public games' 10 238 520 24 | Out-Null
$gamePick=Add ComboBox $p0 '' 10 262 520 28; $gamePick.DropDownStyle='DropDownList'
function PublicPlaceId([string]$value){
    if(!$value){return};$value=$value.Trim()
    if($value -match '^[1-9][0-9]{0,19}$'){return $value}
    if($value -match '^https://(?:www\.)?roblox\.com/games/([1-9][0-9]{0,19})(?:/[A-Za-z0-9_.%~-]*)?/?$'){return $Matches[1]}
}
function SaveGameLibrary($items){
    if(!$script:gamesWritable){throw 'The saved games file could not be read. It has not been overwritten.'}
    $tmp=$gamePath+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
    try{
        $doc=[ordered]@{Version=1;Games=@($items)}
        [IO.File]::WriteAllText($tmp,(ConvertTo-Json -InputObject $doc -Depth 5),[Text.UTF8Encoding]::new($false))
        if([IO.File]::Exists($gamePath)){[IO.File]::Replace($tmp,$gamePath,($gamePath+'.bak'))}else{[IO.File]::Move($tmp,$gamePath)}
    }finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function ReloadGames([int]$index=0){
    $gamePick.Items.Clear();foreach($g in $script:games){[void]$gamePick.Items.Add(('{0}  |  {1}' -f $g.Name,$g.PlaceId))}
    if($gamePick.Items.Count){$gamePick.SelectedIndex=[Math]::Max(0,[Math]::Min($index,$gamePick.Items.Count-1))}
}
function LoadGames {
    try{
        $items=@()
        if(Test-Path -LiteralPath $gamePath){
            $doc=Get-Content -LiteralPath $gamePath -Raw -Encoding UTF8|ConvertFrom-Json
            if($doc.Version -ne 1 -or !$doc.PSObject.Properties['Games']){throw 'Unsupported saved games file.'}
            foreach($g in @($doc.Games)){if(!$g -or !$g.Name -or ([string]$g.Name).Length -gt 80 -or ([string]$g.PlaceId -notmatch '^[1-9][0-9]{0,19}$') -or $items.PlaceId -contains [string]$g.PlaceId){throw 'Invalid saved game record.'};$items+=@([pscustomobject]@{Name=[string]$g.Name;PlaceId=[string]$g.PlaceId})}
        }else{
            foreach($id in $script:accountGames){if($id -match '^[1-9][0-9]{0,19}$' -and $items.PlaceId -notcontains $id){$items+=@([pscustomobject]@{Name=('Game '+$id);PlaceId=$id})}}
            if($items.Count){SaveGameLibrary $items}
        }
        $script:games=@($items)
    }catch{$script:gamesWritable=$false;$script:games=@();$status.Text=('Saved games unavailable: '+$_.Exception.Message)}
    ReloadGames
}
function EditSavedGame([bool]$edit){
    if(!$script:gamesWritable){$status.Text='Saved games file needs repair; original kept.';return}
    $i=$gamePick.SelectedIndex;if($edit -and $i -lt 0){$status.Text='Choose a game to edit.';return}
    $oldName='';$oldId='';if($edit){$oldName=$script:games[$i].Name;$oldId=$script:games[$i].PlaceId}
    $url=[Microsoft.VisualBasic.Interaction]::InputBox('Paste a public Roblox game URL (without ? parameters) or its numeric Place ID. Private invites belong in the private server library.','Saved public game',$oldId).Trim()
    if(!$url){return};$id=PublicPlaceId $url;if(!$id){$status.Text='Invalid public game link. Use roblox.com/games/123... or a Place ID.';return}
    for($j=0;$j -lt $script:games.Count;$j++){if($script:games[$j].PlaceId -eq $id -and (!$edit -or $i -ne $j)){$gamePick.SelectedIndex=$j;$status.Text='That game is already saved. Selected it for you.';$playMode.SelectedIndex=1;return}}
    if(!$oldName){$oldName='Game '+$id;if($url -match '/games/[0-9]+/([A-Za-z0-9_-]+)'){$oldName=$Matches[1].Replace('-',' ')}}
    if($oldName.Length -gt 80){$oldName=$oldName.Substring(0,80)}
    $name=[Microsoft.VisualBasic.Interaction]::InputBox('Give the game a recognizable name.','Game name',$oldName).Trim()
    if(!$name){return};if($name.Length -gt 80 -or $name -match '[\x00-\x1f]'){$status.Text='Use a name of 1 to 80 characters.';return}
    $next=@($script:games);$record=[pscustomobject]@{Name=$name;PlaceId=$id}
    if($edit){$next[$i]=$record}else{$next+=@($record);$i=$next.Count-1}
    try{SaveGameLibrary $next;$script:games=$next;ReloadGames $i;$playMode.SelectedIndex=1;$status.Text=('Saved: '+$name)}catch{$status.Text=('Could not save game: '+$_.Exception.Message)}
}
$addGame=Btn $p0 'Add game' 10 296 170 {EditSavedGame $false}
$editGame=Btn $p0 'Edit / rename' 186 296 170 {EditSavedGame $true}
$removeGame=Btn $p0 'Remove game' 362 296 168 {
    $i=$gamePick.SelectedIndex;if($i -lt 0){return}
    if([Windows.Forms.MessageBox]::Show(('Remove '+$script:games[$i].Name+' from favorites? Account defaults will stay unchanged.'),'Remove game','YesNo') -ne 'Yes'){return}
    $next=@(for($j=0;$j -lt $script:games.Count;$j++){if($j -ne $i){$script:games[$j]}})
    try{SaveGameLibrary $next;$script:games=$next;ReloadGames $i;$status.Text='Game removed from favorites.'}catch{$status.Text=('Could not remove game: '+$_.Exception.Message)}
}
Add Label $p0 'Private server library' 10 354 520 24 | Out-Null
$srv=Add ComboBox $p0 '' 10 380 330 28; $srv.DropDownStyle='DropDownList'
$servers=New-Object Collections.ArrayList
function ReloadSrv { $srv.Items.Clear(); foreach($s in $servers){ [void]$srv.Items.Add($s.name) }; if($srv.Items.Count){ $srv.SelectedIndex=0 } }
Btn $p0 'Add' 346 376 85 { $n=[Microsoft.VisualBasic.Interaction]::InputBox('Name (e.g. My VIP server):','Add private server',''); if(!$n){ return }
  $l=[Microsoft.VisualBasic.Interaction]::InputBox('Paste the full Roblox private server link:','Add private server',''); if($l -notmatch '^https://(www\.)?roblox\.com/'){ $status.Text='That is not a Roblox link.'; return }
  [void]$servers.Add(@{name=$n; link=(ConvertTo-SecureString $l.Trim() -AsPlainText -Force | ConvertFrom-SecureString)}); ReloadSrv; $srv.SelectedIndex=$srv.Items.Count-1;$playMode.SelectedIndex=2
  ConvertTo-Json @($servers) | Set-Content -LiteralPath $srvf } | Out-Null
Btn $p0 'Remove' 437 376 93 { $i=$srv.SelectedIndex; if($i -ge 0){ $servers.RemoveAt($i); ReloadSrv; ConvertTo-Json @($servers) | Set-Content -LiteralPath $srvf } } | Out-Null
$modeHint=Add Label $p0 'Each checked account uses its own game. Choose another play mode to switch together.' 10 416 520 44
$playMode.Add_SelectedIndexChanged({
    $modeHint.Text=switch($playMode.SelectedIndex){1{'One public game for all checked accounts. This does not change their saved defaults.'} 2{'All checked accounts use the selected invitation. Each account needs permission.'} default{'Each checked account uses its own saved game.'}}
})
$gamePick.Add_SelectionChangeCommitted({$playMode.SelectedIndex=1})
$srv.Add_SelectionChangeCommitted({$playMode.SelectedIndex=2})
$play=Btn $p0 'PLAY SELECTED' 10 468 520 {
    $ids=@($acc.CheckedIndices);if(!$ids.Count){$status.Text='Tick at least one account.';return}
    $privateUrl='';$override='';$isPrivate=$playMode.SelectedIndex -eq 2
    if($playMode.SelectedIndex -eq 1){$i=$gamePick.SelectedIndex;if($i -lt 0){$status.Text='Add and pick a saved public game first.';return};$override=PublicPlaceId $script:games[$i].PlaceId;if(!$override){$status.Text='Invalid saved game. Edit it and retry.';return}}
    if($isPrivate){$i=$srv.SelectedIndex;if($i -lt 0){$status.Text='Add and pick a private server first.';return}
        $ptr=[IntPtr]::Zero;$secret=$null
        try{$secret=ConvertTo-SecureString $servers[$i].link;$ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret);$privateUrl=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)}catch{$status.Text='Cannot open saved invite. Add it again.';return}finally{if($ptr -ne [IntPtr]::Zero){[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)};if($secret){$secret.Dispose()}}
    }
    if($script:on){Stop1}
    try{
        $env:ROBLOX_PLAY_PROFILES=(@($ids|ForEach-Object {$script:accountKeys[[int]$_]}) -join ',');$env:ROBLOX_PLAY=$ids -join ','
        $env:ROBLOX_PLAY_PRIVATE=if($isPrivate){'1'}else{'0'};$env:ROBLOX_PLAY_PRIVATE_URL=$privateUrl;$env:ROBLOX_PLAY_PLACE_ID=$override
        $env:ROBLOX_NO_ARRANGE=if($auto.Checked){'0'}else{'1'};$ok=Launcher '/play'
    }catch{$status.Text=('Could not start launcher: '+$_.Exception.Message);return}finally{
        foreach($var in @('ROBLOX_PLAY_PRIVATE_URL','ROBLOX_PLAY_PRIVATE','ROBLOX_PLAY_PROFILES','ROBLOX_PLAY','ROBLOX_PLAY_PLACE_ID','ROBLOX_NO_ARRANGE')){[Environment]::SetEnvironmentVariable($var,$null,'Process')}
    }
    if($ok){$status.Text='Launching. Follow the console window.';$f.WindowState='Minimized'}
}
$play.BackColor='#2e8b57'

# ---- Cooperative scheduler: no blocking waits for a macro sequence.
function ReleaseHeld {
    $h=$script:held; $script:held=$null
    if(!$h){return}
    if($h.Kind -eq 'key'){[W]::keybd_event([byte]$h.VK,[byte]$h.Scan,[uint32]($h.Flags -bor 2),[UIntPtr]::Zero)}
    else{[W]::mouse_event([uint32]$h.Up,0,0,0,[UIntPtr]::Zero)}
}
function SetRunningUi([bool]$active){
    $f.TopMost=$pin.Checked;foreach($c in @($addClick,$moveClick,$deleteClick,$clickOnce,$clickStart,$clickTarget,$clickDelay)){$c.Enabled=!$active};$clickStop.Enabled=$active;$newMacro.Enabled=!$active;$macroPick.Enabled=!$active;$thresholdBtn.Enabled=!$active -and $null -ne (CurrentMacro).Condition
    $stopMacro.Enabled=$active;$play.Enabled=!$active;UpdateMacroEditor
}
function Stop1([string]$msg='Macro stopped.'){
    try{ReleaseHeld}finally{$script:on=$false;$script:run=$null;$script:phase='Idle';$script:next=[datetime]::MinValue;$script:target=$null;$script:clickAgain=$null;SetRunningUi $false;SetMacroStatus $msg}
}
function ValidateMacro($m){
    if(!$m){throw 'Choose or create a macro first.'};if(!$m.Steps.Count -and !$m.Otherwise.Count){throw 'Add at least one action.'}
    if($m.Condition -and ($m.Condition.NeedsCapture -or !(Test-Path -LiteralPath $m.Condition.Png))){throw 'Capture the image again before running.'}
    foreach($line in @($m.Steps)){ $s=ParseStep $line;if($s.Guard -and !(Test-Path -LiteralPath $s.Guard.Png)){throw 'An action image is missing. Recapture it.'};if($s.Location -eq 'match' -and !$m.Condition -and !$s.Guard){throw 'An image-center action needs an image condition.'} }
    foreach($line in @($m.Otherwise)){ $s=ParseStep $line;if($s.Location -eq 'match' -and !$s.Guard){throw 'The no-match branch cannot click a matched image.'} }
}
function OldTimerRunning {
    $m=$null;$taken=$false
    try{$m=[Threading.Mutex]::OpenExisting('Local\RobloxLauncherMenuToggle-v18');try{$taken=$m.WaitOne(0)}catch [Threading.AbandonedMutexException]{$taken=$true};return !$taken}
    catch [Threading.WaitHandleCannotBeOpenedException]{return $false}
    catch{return $true}
    finally{if($m){if($taken){$m.ReleaseMutex()};$m.Dispose()}}
}
function StartMacro([bool]$once,[bool]$clicker=$false){
    if($script:on){return};try{
        $m=CurrentMacro;if($clicker){$ci=[Globalization.CultureInfo]::InvariantCulture;$lines=@(foreach($pt in $script:clickPoints){'ClickPoint '+$pt.X.ToString('R',$ci)+' '+$pt.Y.ToString('R',$ci)});$m=MacroRecord 'Auto Clicker' ([double]$clickDelay.Value) 3 ($clickTarget.SelectedIndex -eq 0) $lines};ValidateMacro $m;if(OldTimerRunning){throw 'Stop the older Esc timer from the launcher first. Only one input timer should run.'}
        $selected=$null;if(!$m.All){$selected=GetSelectedPlayer;if(!$selected){throw 'Select the target game in the Windows tab first.'}}
        if(!@(Players).Count){throw 'Open a Roblox game first.'}
        $script:run=$m|ConvertTo-Json -Depth 12|ConvertFrom-Json;$script:fixedTarget=$selected;$script:once=$once
        $script:targets=@();$script:target=$null;$script:next=Get-Date;$script:due=$script:next;$script:phase='Cycle';$script:on=$true
        SetRunningUi $true;SetMacroStatus ('Running: '+$m.Name+' | F8 stops')
    }catch{SetMacroStatus $_.Exception.Message}
}
function Toggle {if($script:editorOpen){return};if($script:on){Stop1}else{if($tabs.SelectedTab -eq $pc){StartMacro $false $true;return};if($tabs.SelectedTab -ne $p2){SetMacroStatus 'Open Macros and select the macro first.';return};StartMacro $false}}
function Key($vk){$k=[bool]([W]::GetAsyncKeyState($vk) -band 0x8000);$was=$script:down[$vk];$script:down[$vk]=$k;($k -and !$was)}
function CurrentTargetOk {
    if(!$script:target){return $false};$h=$script:target.H
    if([W]::GetForegroundWindow() -ne $h){return $false}
    if(![W]::IsWindow($h)){return $false};[uint32]$id=0;[void][W]::GetWindowThreadProcessId($h,[ref]$id);$id -eq $script:target.Id
}
function NextWindow([bool]$ok,[string]$why=''){
    ReleaseHeld;if($ok){$script:successful++}else{$script:skipped++;if($why){$script:lastIssue=$why}}
    $script:target=$null;$script:matchedPoint=$null;$script:clickAgain=$null;$script:targetIndex++;$script:phase='Window';$script:due=Get-Date
}
function ActionPoint($s,[IntPtr]$h){
    $r=GetClientFrame $h;if(!$r){throw 'Game window has no visible client area.'}
    if($s.Location -eq 'match'){if(!$script:matchedPoint -or !$script:matchedPoint.Hit){throw 'Image center is not available.'};$x=$script:matchedPoint.X;$y=$script:matchedPoint.Y}
    elseif($s.Location -eq 'frame'){$fr=Frame $h;$x=$fr.L+[int](($fr.Rt-$fr.L)*$s.X);$y=$fr.T+[int](($fr.B-$fr.T)*$s.Y)}
    else{$x=$r.X+[int](($r.W-1)*$s.X);$y=$r.Y+[int](($r.H-1)*$s.Y)}
    if(!(OwnPoint $h $x $y)){throw 'Click point is covered or outside the game.'};[pscustomobject]@{X=$x;Y=$y}
}
function MouseDownAt($pt,[bool]$right,[int]$hold,[string]$after){
    if(!(CurrentTargetOk) -or !(OwnPoint $script:target.H $pt.X $pt.Y)){throw 'Focus changed or click point is covered.'}
    [void][W]::SetCursorPos($pt.X,$pt.Y)
    if(!(CurrentTargetOk) -or !(OwnPoint $script:target.H $pt.X $pt.Y)){throw 'Focus changed before click.'}
    $down=if($right){8}else{2};$up=if($right){16}else{4}
    $script:held=@{Kind='mouse';Up=$up;After=$after};[W]::mouse_event([uint32]$down,0,0,0,[UIntPtr]::Zero);$script:phase='Release';$script:due=(Get-Date).AddMilliseconds($hold)
}
function RunTick {
    if(!$script:on -or (Get-Date) -lt $script:due){return}
    switch($script:phase){
        'Cycle' {
            $a=@(Players);if(!$a.Count){Stop1 'No Roblox windows remain. Macro stopped.';return}
            if(!$script:run.All){$a=@($a|Where-Object {$_.Id -eq $script:fixedTarget.Id -and $_.H -eq $script:fixedTarget.H});if(!$a.Count){Stop1 'Selected Roblox window closed. Macro stopped.';return}}
            $script:targets=$a;$script:targetIndex=0;$script:successful=0;$script:skipped=0;$script:lastIssue='';$script:phase='Window';$script:due=Get-Date;SetMacroStatus ('Running '+$script:run.Name+' on '+$a.Count+' window(s).');return
        }
        'Window' {
            if($script:targetIndex -ge $script:targets.Count){
                $msg="Pass complete: $script:successful/$($script:targets.Count) action lists completed; $script:skipped skipped."
                if($script:lastIssue){$msg+=' '+$script:lastIssue}
                if($script:once){Stop1 $msg;return}
                $ms=[double]$script:run.Repeat*@(1000,60000,3600000,1)[[int]$script:run.Unit]
                $script:next=(Get-Date).AddMilliseconds($ms);$script:due=$script:next;$script:phase='Cycle';SetMacroStatus ($msg+' Next: '+$script:next.ToString('h:mm:ss tt'));return
            }
            $script:target=$script:targets[$script:targetIndex];$h=$script:target.H
            if(![W]::IsWindow($h)){NextWindow $false 'A game window closed.';return}
            if([W]::IsIconic($h)){[void][W]::ShowWindow($h,9)}
            [void][W]::SetForegroundWindow($h);$script:phase='Prepare';$script:due=(Get-Date).AddMilliseconds(400);return
        }
        'Prepare' {
            if(!(CurrentTargetOk)){NextWindow $false 'Could not focus a Roblox window.';return}
            $script:matchedPoint=$null;$script:steps=@($script:run.Steps)
            if($script:run.Condition){
                try{$script:matchedPoint=MatchCondition $script:run.Condition $script:target.H;if(!$script:matchedPoint.Hit){$script:steps=@($script:run.Otherwise)}}catch{NextWindow $false $_.Exception.Message;return}
            }
            $script:stepIndex=0;$script:phase='Step';$script:due=Get-Date;return
        }
        'Step' {
            if($script:stepIndex -ge $script:steps.Count){NextWindow $true;return}
            if(!(CurrentTargetOk)){NextWindow $false 'Focus changed during actions.';return}
            try{
                $s=ParseStep $script:steps[$script:stepIndex];$script:stepIndex++
                SetMacroStatus ('Window {0}/{1} | Step {2}/{3} | {4}' -f ($script:targetIndex+1),$script:targets.Count,$script:stepIndex,$script:steps.Count,(DescribeStep $script:steps[$script:stepIndex-1]))
                if($s.Guard){$script:matchedPoint=$null;if(!(GuardWindowMatches $s.Guard $script:target.H)){$script:due=Get-Date;return};try{$script:matchedPoint=MatchCondition $s.Guard $script:target.H}catch{SetMacroStatus ('Image action skipped: '+$_.Exception.Message);$script:due=Get-Date;return};if(!$script:matchedPoint.Hit){$script:due=Get-Date;return}}elseif($s.Location -eq 'match' -and $script:run.Condition){$script:matchedPoint=MatchCondition $script:run.Condition $script:target.H}
                if($s.Kind -eq 'wait'){$script:due=(Get-Date).AddMilliseconds($s.Ms);return}
                if($s.Kind -eq 'key'){
                    $vk=KeyOf $s.Key;if($vk -lt 1 -or $vk -gt 254){throw 'Unsupported key.'};$scan=[W]::MapVirtualKey([uint32]$vk,0);$flags=if($vk -in @(33,34,35,36,37,38,39,40,45,46)){1}else{0}
                    $script:held=@{Kind='key';VK=$vk;Scan=$scan;Flags=$flags;After='Step'};[W]::keybd_event([byte]$vk,[byte]$scan,[uint32]$flags,[UIntPtr]::Zero);$script:phase='Release';$script:due=(Get-Date).AddMilliseconds($s.Ms);return
                }
                $pt=ActionPoint $s $script:target.H;$after='Step';$hold=$s.Ms
                if($s.Kind -eq 'doubleclick'){$script:clickAgain=$pt;$script:secondHold=$s.Ms;$after='SecondClick'}elseif($s.Kind -eq 'holdclick'){$hold=$s.Ms}
                MouseDownAt $pt ($s.Kind -eq 'rightclick') $hold $after
            }catch{NextWindow $false $_.Exception.Message};return
        }
        'Release' {
            $after=$script:held.After;ReleaseHeld
            if(!(CurrentTargetOk)){NextWindow $false 'Focus changed during key or mouse hold.';return}
            $script:phase=$after;$script:due=(Get-Date).AddMilliseconds(100);return
        }
        'SecondClick' {
            try{MouseDownAt $script:clickAgain $false $script:secondHold 'Step';$script:clickAgain=$null}catch{NextWindow $false $_.Exception.Message};return
        }
    }
}
# ---- Restore macro library or import the previous three tabs without replacing panel.json.
function LoadMacroLibrary {
    $selection=0
    if(Test-Path -LiteralPath $macroPath){
        try{
            $db=Get-Content -LiteralPath $macroPath -Raw -Encoding UTF8|ConvertFrom-Json
            if($db.Version -ne 1 -or !$db.PSObject.Properties['Macros']){throw 'Unsupported macro file.'}
            foreach($m in @($db.Macros)){if(!$m -or !$m.Name){throw 'Invalid macro record.'};[void]$script:macros.Add((MacroRecord $m.Name $m.Repeat $m.Unit $m.All @($m.Steps) $m.Condition @($m.Otherwise)))}
            $selection=[int]$db.Selected
        }catch{$script:macros.Clear();$script:macroWritable=$false;SetMacroStatus 'Could not read macros-v25.json. Original file left unchanged.'}
    }else{
        $legacy=$null;try{if(Test-Path -LiteralPath $cfg){$legacy=Get-Content -LiteralPath $cfg -Raw -Encoding UTF8|ConvertFrom-Json}}catch{SetMacroStatus 'Old panel settings could not be read; original kept.'}
        $keys=@('Esc 120','Wait 1800','Esc 120');$repeat=15;$unit=1;$allTargets=$true
        if($legacy -and $legacy.steps){$keys=@(([string]$legacy.steps -split '\r?\n')|Where-Object {$_.Trim()});$repeat=[Math]::Max(0.1,[double]$legacy.every);$unit=[int]$legacy.everyU;$allTargets=[bool]$legacy.all}
        [void]$script:macros.Add((MacroRecord 'Menu toggle / key sequence' $repeat $unit $allTargets $keys))
        $clicks=@();$ci=[Globalization.CultureInfo]::InvariantCulture
        if($legacy){foreach($s in @($legacy.spots)){if($s -match 'Window (\d+) - ([\d.]+)% across, ([\d.]+)% down'){$x=[double]::Parse($Matches[2],$ci)/100;$y=[double]::Parse($Matches[3],$ci)/100;$clicks+=('ClickFrame '+$x.ToString('R',$ci)+' '+$y.ToString('R',$ci))}}}
        # An empty click sequence must be configured before it can run.
        $clickDelay=1;$clickUnit=0;$clickAll=$false
        if($legacy -and $legacy.click){$clickDelay=[double]$legacy.click;$clickUnit=[int]$legacy.clickU;if($clickUnit -eq 0){$clickDelay=[Math]::Max(0.1,$clickDelay/1000)}else{$clickUnit--};$clickAll=[bool]$legacy.allWin}
        [void]$script:macros.Add((MacroRecord 'Click sequence' $clickDelay $clickUnit $clickAll $clicks))
        if($legacy){foreach($r in @($legacy.rules)){if(!$r -or !$r.name){continue};$condition=[pscustomobject]@{Png=[string]$r.png;X=0;Y=0;W=[int]$r.w;H=[int]$r.h;ClientW=0;ClientH=0;Threshold=[int](100-$legacy.tol);NeedsCapture=$true};$yes=@(([string]$r.then -split '\r?\n')|Where-Object {$_.Trim()});$no=@(([string]$r.else -split '\r?\n')|Where-Object {$_.Trim()});[void]$script:macros.Add((MacroRecord ('Image: '+$r.name) ([Math]::Max(0.1,[double]$legacy.ival)) ([int]$legacy.ivalU) $false $yes $condition $no))}}
        # V27: never import legacy auto-arrange preference.
    }
    ReloadMacroList $selection;if($script:macroWritable -and !(Test-Path -LiteralPath $macroPath)){SaveMacros}
}
$t=New-Object Windows.Forms.Timer;$t.Interval=15
$t.Add_Tick({try{
    if(Key 119){if($script:on){Stop1 'Emergency stop (F8).'};return}
    if($script:on -and $script:held -and !(CurrentTargetOk)){NextWindow $false 'Focus changed during hold.';return}
    if(Key 117){if(!$script:editorOpen){Toggle}}
    if(!$script:editorOpen -and !$script:held -and ((Get-Date)-$script:slow).TotalSeconds -ge 2){
        $script:slow=Get-Date;Refresh1;$k=(@(Players)|ForEach-Object {$_.Id}) -join ','
        $script:seen=$k # Detection only; arrangement requires explicit user action.
        RefreshShutdown
        if($script:on -and $script:phase -eq 'Cycle' -and $script:next -gt (Get-Date)){$macroStatus.Text=('Running: '+$script:run.Name+' | Next pass: '+$script:next.ToString('h:mm:ss tt'));$status.Text=$macroStatus.Text}
    }
    RunTick
}catch{if($script:on){Stop1 ('Macro error: '+$_.Exception.Message)}else{SetMacroStatus ('Panel error: '+$_.Exception.Message)}}})
try{if(Test-Path -LiteralPath $srvf){$serverData=ConvertFrom-Json -InputObject (Get-Content -LiteralPath $srvf -Raw);foreach($s in @($serverData)){if($s){[void]$servers.Add(@{name=$s.name;link=$s.link})}}}}catch{SetMacroStatus 'Could not load saved private servers.'}
$f.Add_Shown({$f.TopMost=$pin.Checked});$f.Add_FormClosing({$t.Stop();try{ReleaseHeld}finally{$script:on=$false};SaveMacros;SaveClicker})
ReloadSrv;LoadAcc;LoadGames;Refresh1;HelpBuild;LoadMacroLibrary;RefreshShutdown;$t.Start()

# ---- V26 Git updater: only the known origin, clean main, fast-forward updates.
$script:repo=Split-Path -Parent $env:RCP
$script:gitPath=$null; $script:updateJob=$null; $script:restartTool=$false
$script:updateStarted=[datetime]::MinValue; $script:remoteCommit=$null
$script:backupRef='refs/roblox-tool/previous'
$script:updateOrigin='https://github.com/irincovictor-cmd/Roblox-tool.git'
$upVersion=Add Label $pu 'Installed version: V27 Preview' 12 15 510 32
$upState=Add Label $pu 'Checking repository configuration...' 12 53 510 100
$upCheck=Btn $pu 'Check for updates' 12 160 245 {CheckToolUpdate}
$upInstall=Btn $pu 'Update and restart' 270 160 245 {ApplyToolUpdate $false}
$upRollback=Btn $pu 'Restore previous version' 12 205 503 {ApplyToolUpdate $true}
$upInstall.Enabled=$false;$upRollback.Enabled=$false
$upInfo=Add Label $pu 'Updates use your existing GitHub sign-in. No tokens are stored by this tool. Only clean, fast-forward updates on main are accepted. Your account and macro data remains in LocalAppData. Close the launcher console and stop all automated input before updating.' 12 260 510 150
function GitTool([string[]]$arguments){
    $result=@(& $script:gitPath -C $script:repo @arguments 2>&1)
    $code=$LASTEXITCODE
    if($code -ne 0){throw ('Git failed ('+$code+'): '+(($result|ForEach-Object {$_.ToString()}) -join ' '))}
    return (($result|ForEach-Object {$_.ToString()}) -join "`n").Trim()
}
function CheckToolRepo {
    $g=Get-Command git.exe -CommandType Application -ErrorAction Stop|Select-Object -First 1
    $script:gitPath=$g.Source
    $root=GitTool @('rev-parse','--show-toplevel')
    if([IO.Path]::GetFullPath($root).TrimEnd('\') -ine [IO.Path]::GetFullPath($script:repo).TrimEnd('\')){throw 'Run the tool from the root of your Git clone.'}
    $origin=GitTool @('remote','get-url','origin')
    if($origin -ine $script:updateOrigin -and $origin -ine $script:updateOrigin.Substring(0,$script:updateOrigin.Length-4)){throw 'Unexpected Git origin. Update refused.'}
    if((GitTool @('branch','--show-current')) -cne 'main'){throw 'Updates require the main branch.'}
    if(GitTool @('status','--porcelain')){throw 'Local changes detected. Commit or move them before updating.'}
    foreach($state in @('MERGE_HEAD','CHERRY_PICK_HEAD','REVERT_HEAD','rebase-merge','rebase-apply')){
        $path=GitTool @('rev-parse','--git-path',$state)
        if(![IO.Path]::IsPathRooted($path)){$path=Join-Path $script:repo $path}
        if(Test-Path -LiteralPath $path){throw 'Finish the current Git operation first.'}
    }
}
function UpdateButtons {
    $upCheck.Enabled=($null -eq $script:updateJob)
    $upInstall.Enabled=($null -eq $script:updateJob -and $null -ne $script:remoteCommit)
    $upRollback.Enabled=$false
    if($script:gitPath -and $null -eq $script:updateJob){try{$b=GitTool @('rev-parse','--verify',$script:backupRef);$upRollback.Enabled=($b -match '^[0-9a-f]{40}$' -and $b -ne (GitTool @('rev-parse','HEAD')))}catch{}}
}
function CheckToolUpdate {
    if($script:updateJob){return}
    $script:remoteCommit=$null
    try{
        CheckToolRepo
        $upState.Text='Checking GitHub for updates...';$script:updateStarted=Get-Date
        $script:updateJob=Start-Job -ArgumentList $script:gitPath,$script:repo -ScriptBlock {
            param($git,$repo)
            $env:GIT_TERMINAL_PROMPT='0';$env:GCM_INTERACTIVE='never'
            $msg=@(& $git -C $repo fetch --quiet origin '+refs/heads/main:refs/remotes/origin/main' 2>&1)
            [pscustomobject]@{Code=$LASTEXITCODE;Message=(($msg|ForEach-Object {$_.ToString()}) -join ' ')}
        }
    }catch{$upState.Text=$_.Exception.Message}
    UpdateButtons
}
function PollToolUpdate {
    if(!$script:updateJob){return}
    $job=$script:updateJob
    if($job.State -in @('NotStarted','Running') -and ((Get-Date)-$script:updateStarted).TotalSeconds -lt 45){return}
    try{
        if($job.State -ne 'Completed'){throw 'Update check failed or timed out. You can retry after checking your GitHub sign-in.'}
        $result=Receive-Job -Job $job -ErrorAction Stop|Select-Object -Last 1
        if(!$result -or $result.Code -ne 0){throw ('Could not fetch updates. '+$result.Message)}
        CheckToolRepo
        $local=GitTool @('rev-parse','HEAD');$remote=GitTool @('rev-parse','refs/remotes/origin/main')
        if($local -eq $remote){$upState.Text='Already up to date. Commit: '+$local.Substring(0,7)}
        else{
            [void](GitTool @('merge-base','--is-ancestor',$local,$remote))
            [void](GitTool @('cat-file','-e',($remote+':Roblox Tool.bat')))
            $script:remoteCommit=$remote
            $upState.Text='Update available: '+$local.Substring(0,7)+' -> '+$remote.Substring(0,7)+'. Click Update and restart to install.'
        }
    }catch{$upState.Text=$_.Exception.Message;$script:remoteCommit=$null}
    finally{Remove-Job -Job $job -Force -ErrorAction SilentlyContinue;$script:updateJob=$null;UpdateButtons}
}
function ApplyToolUpdate([bool]$rollback){
    try{
        if($script:updateJob -or $script:on -or $script:editorOpen){throw 'Stop automated input and close editors before updating.'}
        if($script:launcherProcess -and !$script:launcherProcess.HasExited){throw 'Close the launcher console before updating.'}
        if(OldTimerRunning){throw 'Stop the legacy input timer before updating.'}
        CheckToolRepo
        $local=GitTool @('rev-parse','HEAD')
        if($rollback){$target=GitTool @('rev-parse','--verify',$script:backupRef);[void](GitTool @('merge-base','--is-ancestor',$target,$local));$verb='Restore previous version'}
        else{$target=$script:remoteCommit;if(!$target -or $target -ne (GitTool @('rev-parse','refs/remotes/origin/main'))){throw 'Check for updates again.'};[void](GitTool @('merge-base','--is-ancestor',$local,$target));$verb='Install update'}
        if($target -notmatch '^[0-9a-f]{40}$' -or $target -eq $local){throw 'No different version selected.'}
        [void](GitTool @('cat-file','-e',($target+':Roblox Tool.bat')))
        if([Windows.Forms.MessageBox]::Show($f,($verb+' and restart the control panel? Existing Roblox games will not be closed.'),'Confirm version change','YesNo','Question') -ne 'Yes'){return}
        SaveMacros
        SaveClicker
        CheckToolRepo
        if((GitTool @('rev-parse','HEAD')) -ne $local){throw 'Repository changed during confirmation. Check again.'}
        if($rollback){[void](GitTool @('reset','--keep',$target))}
        else{[void](GitTool @('update-ref',$script:backupRef,$local));[void](GitTool @('merge','--ff-only',$target))}
        $script:restartTool=$true;$f.Close()
    }catch{$upState.Text=$_.Exception.Message}
}
$updateTimer=New-Object Windows.Forms.Timer;$updateTimer.Interval=500
$updateTimer.Add_Tick({PollToolUpdate});$updateTimer.Start()
$f.Add_Shown({CheckToolUpdate})
$f.Add_FormClosed({$updateTimer.Stop();$updateTimer.Dispose();if($script:updateJob){Remove-Job -Job $script:updateJob -Force -ErrorAction SilentlyContinue;$script:updateJob=$null}})

try{[void]$f.ShowDialog()}finally{$t.Stop();ReleaseHeld;$t.Dispose()}
if($script:restartTool){Start-Process -FilePath $env:RCP}


} catch { [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Control Panel error') }
:POWERSHELL
$ErrorActionPreference = 'Stop'
try {
    # Shutdown scheduling uses a one-time Windows task, independent of this launcher.
    # No forced shutdown or global power-setting changes.
    function Get-ShutdownDate([string]$value, [datetime]$now) {
        $parsed = [datetime]::MinValue
        $formats = [string[]]@('H:mm','HH:mm','h:mm tt','hh:mm tt','h tt','hh tt')
        if (-not [datetime]::TryParseExact($value.Trim().ToUpperInvariant(), $formats, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$parsed)) { return $null }
        $when = $now.Date.Add($parsed.TimeOfDay)
        if ($when -le $now) { $when = $when.AddDays(1) }
        return $when
    }
    function Get-TimerStatusPath {
        Join-Path $env:LOCALAPPDATA ('RobloxDualLauncher\menu-toggle-status-session-{0}.json' -f [Diagnostics.Process]::GetCurrentProcess().SessionId)
    }
    function Get-ToggleRecord {
        try {
            $record = Get-Content -LiteralPath (Get-TimerStatusPath) -Raw -ErrorAction Stop | ConvertFrom-Json
            $proc = Get-Process -Id ([int]$record.ProcessId) -ErrorAction Stop
            if ($proc.StartTime.ToUniversalTime().Ticks.ToString() -ne [string]$record.StartedTicks -or $proc.SessionId -ne [Diagnostics.Process]::GetCurrentProcess().SessionId) { return $null }
            return $record
        } catch { return $null }
    }
    function Test-ToggleActive {
        try {
            $m = [Threading.Mutex]::OpenExisting('Local\RobloxLauncherMenuToggle-v18')
            try {
                try { $acquired = $m.WaitOne(0) } catch [Threading.AbandonedMutexException] { $acquired = $true }
                if ($acquired) { $m.ReleaseMutex(); return $false }
                return $true
            } finally { $m.Dispose() }
        } catch [Threading.WaitHandleCannotBeOpenedException] { return $false }
    }
    function Get-ToggleStopPath($record) {
        (Get-TimerStatusPath) + '.' + ([int]$record.ProcessId) + '.' + ([long]$record.StartedTicks) + '.stop'
    }
    function Write-ToggleLog([string]$message) {
        try {
            $path = Join-Path $env:LOCALAPPDATA 'RobloxDualLauncher\menu-toggle-v20.log'
            [void][IO.Directory]::CreateDirectory((Split-Path -LiteralPath $path))
            if ((Test-Path -LiteralPath $path) -and (Get-Item -LiteralPath $path).Length -gt 131072) { [IO.File]::WriteAllText($path,'') }
            [IO.File]::AppendAllText($path,((Get-Date -Format 'yyyy-MM-dd HH:mm:ss')+' '+$message+[Environment]::NewLine))
        } catch { }
    }
    function Write-ToggleStatus([string]$phase, [int]$interval, [datetime]$next, [int]$sent = 0, [int]$total = 0) {
        try {
            $path = Get-TimerStatusPath
            [void][IO.Directory]::CreateDirectory((Split-Path -LiteralPath $path))
            $proc = [Diagnostics.Process]::GetCurrentProcess()
            $record = [ordered]@{ ProcessId=$proc.Id; StartedTicks=$proc.StartTime.ToUniversalTime().Ticks.ToString(); Interval=$interval; Phase=$phase; Version=20; Sent=$sent; Total=$total; NextUtc=$next.ToUniversalTime().ToString('o') }
            $tmp = $path + '.' + $proc.Id + '.tmp'
            [IO.File]::WriteAllText($tmp, ($record | ConvertTo-Json -Compress))
            if ([IO.File]::Exists($path)) {
                $backup = $tmp + '.bak'
                [IO.File]::Replace($tmp,$path,$backup)
                [IO.File]::Delete($backup)
            }
            else { [IO.File]::Move($tmp,$path) }
        } catch { Write-Host '  Timer status could not be saved; the timer itself is unaffected.' -ForegroundColor Yellow }
    }
    function Show-TimerStatus {
        try {
            $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
            try { $name = 'RobloxLauncherShutdown-' + $identity.User.Value } finally { $identity.Dispose() }
            $task = $null
            try { $task = Get-ScheduledTask -TaskName $name -TaskPath '\' -ErrorAction Stop }
            catch { if ($_.CategoryInfo.Category -ne 'ObjectNotFound') { throw } }
            if ($task -and $task.State -ne 'Disabled') {
                $info = Get-ScheduledTaskInfo -TaskName $name -TaskPath '\' -ErrorAction Stop
                if ($info.NextRunTime -gt (Get-Date)) {
                    $left = $info.NextRunTime - (Get-Date)
                    $mins = [int][Math]::Max(0,[Math]::Ceiling($left.TotalMinutes))
                    Write-Host ('    Shutdown: {0} (in {1}h {2}m)' -f $info.NextRunTime.ToString('ddd, MMM d, h:mm tt'), [Math]::Floor($mins/60), ($mins % 60)) -ForegroundColor Green
                } elseif ($task.State -eq 'Running') { Write-Host '    Shutdown: Task running' -ForegroundColor Yellow }
                else { Write-Host '    Shutdown: No future schedule' -ForegroundColor DarkGray }
            } elseif ($task) { Write-Host '    Shutdown: Scheduled task disabled' -ForegroundColor Yellow }
            else { Write-Host '    Shutdown: Not scheduled' -ForegroundColor DarkGray }
        } catch { Write-Host '    Shutdown: Status unavailable (see option 9)' -ForegroundColor Yellow }
        try {
            if (-not (Test-ToggleActive)) { Write-Host '    Esc timer: Off' -ForegroundColor DarkGray; return }
            $record = Get-ToggleRecord
            if (-not $record) { Write-Host '    Esc timer: Starting or older timer active' -ForegroundColor Yellow; return }
            if ($record.Phase -eq 'waiting') {
                $next = [datetimeoffset]::Parse([string]$record.NextUtc).LocalDateTime
                $left = [Math]::Max(0,[Math]::Ceiling(($next - (Get-Date)).TotalMinutes))
                Write-Host ('    Esc timer: ON | Every {0} min | Next pass ~{1} ({2}m)' -f $record.Interval,$next.ToString('h:mm tt'),$left) -ForegroundColor Green
                if ($record.PSObject.Properties['Version'] -and $record.Version -eq 20) {
                    Write-Host ('    Last pass: {0}/{1} Esc pairs sent (game response unverified)' -f $record.Sent,$record.Total) -ForegroundColor $(if ($record.Sent -eq $record.Total) {'DarkGray'} else {'Yellow'})
                }
            } else { Write-Host ('    Esc timer: ON | Every {0} min | {1}' -f $record.Interval,$record.Phase) -ForegroundColor Green }
        } catch { Write-Host '    Esc timer: Status unavailable (see option 10)' -ForegroundColor Yellow }
    }
    function Show-ShutdownMenu {
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $taskName = 'RobloxLauncherShutdown-' + $identity.User.Value
        $identity.Dispose()
        while ($true) {
            Clear-Host
            Write-Host '  ==========================================' -ForegroundColor DarkCyan
            Write-Host '    PC SHUTDOWN TIMER | ONE-TIME SCHEDULE' -ForegroundColor Cyan
            Write-Host '  ==========================================' -ForegroundColor DarkCyan
            try {
                $task = Get-ScheduledTask -TaskName $taskName -TaskPath '\' -ErrorAction SilentlyContinue
                if ($task) {
                    $info = Get-ScheduledTaskInfo -TaskName $taskName -TaskPath '\' -ErrorAction Stop
                    if ($info.NextRunTime -gt (Get-Date)) {
                        Write-Host ('  Scheduled for: ' + $info.NextRunTime.ToString('ddd, MMM d, yyyy h:mm tt')) -ForegroundColor Green
                    } else { Write-Host '  No future shutdown scheduled.' -ForegroundColor DarkGray }
                } else { Write-Host '  No shutdown scheduled.' -ForegroundColor DarkGray }
                Write-Host '  [1] Set or change shutdown time'
                Write-Host '  [2] Cancel scheduled shutdown'
                Write-Host '  [0] Back / Exit'
                Write-Host ''
                Write-Host '  Save open work first. Shutdown closes the whole PC.' -ForegroundColor Yellow
                Write-Host '  Keep the PC awake and signed in; the display may turn off.'
                Write-Host '  Games can still disconnect while idle; this is not anti-AFK.'
                $choice = (Read-Host '  Select option').Trim()
                if ($choice -eq '0') { return }
                if ($choice -eq '1') {
                    $inputTime = Read-Host '  Enter time (example: 5:00 AM or 05:00), Enter to go back'
                    if ([string]::IsNullOrWhiteSpace($inputTime)) { continue }
                    $when = Get-ShutdownDate $inputTime (Get-Date)
                    if ($null -eq $when) { Write-Host '  Invalid time. Example: 5:00 AM or 23:30.' -ForegroundColor Yellow }
                    else {
                        Write-Host ('  PC will attempt to shut down on ' + $when.ToString('dddd, MMMM d, yyyy h:mm tt') + ' (Windows local time).') -ForegroundColor Yellow
                        Write-Host '  Open apps with unsaved work may prevent shutdown. This will replace any previous launcher timer.'
                        if ((Read-Host '  Confirm shutdown schedule? (Y/N)') -eq 'Y') {
                            $action = New-ScheduledTaskAction -Execute (Join-Path $env:SystemRoot 'System32\shutdown.exe') -Argument '/s /t 0'
                            $trigger = New-ScheduledTaskTrigger -Once -At $when
                            $principal = New-ScheduledTaskPrincipal -UserId $taskName.Substring('RobloxLauncherShutdown-'.Length) -LogonType Interactive -RunLevel Limited
                            $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
                            Register-ScheduledTask -TaskName $taskName -TaskPath '\' -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description 'One-time user-confirmed PC shutdown for Roblox Launcher' -Force -ErrorAction Stop | Out-Null
                            $verify = Get-ScheduledTaskInfo -TaskName $taskName -TaskPath '\' -ErrorAction Stop
                            if ($verify.NextRunTime -le (Get-Date)) { throw 'The task was created but Windows did not report a future run. Cancel it and try a later time.' }
                            Write-Host ('  Scheduled: ' + $verify.NextRunTime.ToString('ddd, MMM d, yyyy h:mm tt')) -ForegroundColor Green
                            Write-Host '  You may close this menu. Use Roblox Tool.bat /timer to cancel later.'
                        }
                    }
                } elseif ($choice -eq '2') {
                    if (-not $task) { Write-Host '  No launcher timer to cancel.' }
                    elseif ((Read-Host '  Cancel the launcher shutdown timer? (Y/N)') -eq 'Y') {
                        Unregister-ScheduledTask -TaskName $taskName -TaskPath '\' -Confirm:$false -ErrorAction Stop
                        Write-Host '  Shutdown timer canceled.' -ForegroundColor Green
                    }
                } else { Write-Host '  Invalid option.' -ForegroundColor Yellow }
            } catch {
                Write-Host ('  Timer error: ' + $_.Exception.Message) -ForegroundColor Red
                Write-Host '  Check that Windows Task Scheduler is available and your account can create tasks.'
            }
            Read-Host '  Press Enter to return to timer menu' | Out-Null
        }
    }
    if ($env:ROBLOX_LAUNCHER_MODE -eq 'timer') { Show-ShutdownMenu; exit 0 }
    # Optional timer worker. Hidden console, explicitly controlled from the menu.
    function Start-MenuToggle([int]$interval) {
        if ($interval -lt 1 -or $interval -gt 19) { throw 'Invalid menu-toggle interval.' }
        $session = [Diagnostics.Process]::GetCurrentProcess().SessionId
        $created = $false
        $mutex = New-Object System.Threading.Mutex($true, 'Local\RobloxLauncherMenuToggle-v18', [ref]$created)
        if (-not $created) { $mutex.Dispose(); return }
        $p = [Diagnostics.Process]::GetCurrentProcess()
        $stopPath = Get-ToggleStopPath ([pscustomobject]@{ProcessId=$p.Id;StartedTicks=$p.StartTime.ToUniversalTime().Ticks.ToString()})
        try {
            Write-ToggleStatus 'starting' $interval (Get-Date)
            Write-ToggleLog ('Started; interval '+$interval+' min.')
            Add-Type -AssemblyName System.Windows.Forms
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class RobloxMenuToggleV20 {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr h, int n);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", SetLastError=true)] private static extern uint SendInput(uint count, INPUT[] inputs, int size);
    [StructLayout(LayoutKind.Sequential)] private struct INPUT { public uint type; public InputUnion data; }
    [StructLayout(LayoutKind.Explicit)] private struct InputUnion {
        [FieldOffset(0)] public KEYBDINPUT key;
        [FieldOffset(0)] public MOUSEINPUT mouse;
    }
    [StructLayout(LayoutKind.Sequential)] private struct KEYBDINPUT { public ushort vk, scan; public uint flags, time; public UIntPtr extra; }
    [StructLayout(LayoutKind.Sequential)] private struct MOUSEINPUT { public int x,y; public uint data,flags,time; public UIntPtr extra; }
    public static bool Escape(IntPtr h, uint expectedPid) {
        uint actualPid;
        if (h == IntPtr.Zero || !IsWindow(h) || GetForegroundWindow() != h) return false;
        GetWindowThreadProcessId(h, out actualPid);
        if (actualPid != expectedPid || GetForegroundWindow() != h) return false;
        INPUT down = new INPUT(); down.type = 1; down.data.key.scan = 0x01; down.data.key.flags = 0x0008;
        INPUT up = down; up.data.key.flags = 0x0008 | 0x0002;
        if (SendInput(1, new INPUT[] { down }, Marshal.SizeOf(typeof(INPUT))) != 1) return false;
        System.Threading.Thread.Sleep(120);
        bool released = SendInput(1, new INPUT[] { up }, Marshal.SizeOf(typeof(INPUT))) == 1;
        return released && GetForegroundWindow() == h;
    }
}
'@
            function Get-TogglePlayers {
                @(Get-Process -Name RobloxPlayerBeta -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session -and $_.MainWindowHandle -ne [IntPtr]::Zero } | Sort-Object Id)
            }
            $shell = New-Object -ComObject WScript.Shell
            while (-not (Test-Path -LiteralPath $stopPath)) {
                $players = @(Get-TogglePlayers)
                if ($players.Count -eq 0) { Write-ToggleLog 'No running Roblox windows. Timer stopped.'; break }
                Write-ToggleStatus 'running' $interval (Get-Date)
                $original = [RobloxMenuToggleV20]::GetForegroundWindow()
                $lastTarget = [IntPtr]::Zero
                Write-Host ('  {0} | Checking {1} Roblox window(s)' -f (Get-Date -Format 'HH:mm:ss'), $players.Count) -ForegroundColor Cyan
                $sent = 0
                foreach ($player in $players) {
                    if (Test-Path -LiteralPath $stopPath) { break }
                    try {
                        $player.Refresh()
                        if ($player.HasExited) { continue }
                        $h = $player.MainWindowHandle
                        if ($h -eq [IntPtr]::Zero) { continue }
                        if ([RobloxMenuToggleV20]::IsIconic($h)) { [void][RobloxMenuToggleV20]::ShowWindowAsync($h,9); Start-Sleep -Milliseconds 300 }
                        [void]$shell.AppActivate($player.Id)
                        [void][RobloxMenuToggleV20]::SetForegroundWindow($h)
                        Start-Sleep -Milliseconds 800
                        if (-not [RobloxMenuToggleV20]::Escape($h,[uint32]$player.Id)) { Write-ToggleLog ('[SKIP] PID {0}: could not safely focus or send Esc.' -f $player.Id); continue }
                        $lastTarget = $h
                        Start-Sleep -Milliseconds 1800
                        if ([RobloxMenuToggleV20]::Escape($h,[uint32]$player.Id)) { $sent++; Write-ToggleLog ('[SENT] PID {0}: Esc pair sent (game response not verified).' -f $player.Id) }
                        else { Write-ToggleLog ('[SKIP] PID {0}: focus changed before second Esc; menu may remain open.' -f $player.Id) }
                    } catch { Write-ToggleLog ('[SKIP] PID {0}: {1}' -f $player.Id,$_.Exception.Message) }
                }
                if ($original -ne [IntPtr]::Zero -and $lastTarget -ne [IntPtr]::Zero -and [RobloxMenuToggleV20]::GetForegroundWindow() -eq $lastTarget -and [RobloxMenuToggleV20]::IsWindow($original)) { [void][RobloxMenuToggleV20]::SetForegroundWindow($original) }
                $watch = [Diagnostics.Stopwatch]::StartNew()
                Write-ToggleStatus 'waiting' $interval ((Get-Date).AddMinutes($interval)) $sent $players.Count
                Write-ToggleLog ('Next pass in {0} minute(s).' -f $interval)
                while ($watch.Elapsed.TotalSeconds -lt ($interval * 60)) {
                    if (Test-Path -LiteralPath $stopPath) { return }
                    $remaining = [Math]::Max(1, [Math]::Ceiling(($interval * 60) - $watch.Elapsed.TotalSeconds))
                    Start-Sleep -Seconds ([int][Math]::Min(1,$remaining))
                    if (@(Get-TogglePlayers).Count -eq 0) { Write-ToggleLog 'Roblox closed. Timer stopped.'; return }
                }
            }
        } catch { Write-ToggleLog ('Worker error: '+$_.Exception.Message); throw }
        finally {
            Write-ToggleLog 'Stopped.'
            Remove-Item -LiteralPath (Get-TimerStatusPath),$stopPath -ErrorAction SilentlyContinue
            $mutex.ReleaseMutex(); $mutex.Dispose()
        }
    }
    function Stop-MenuToggle {
        if (-not (Test-ToggleActive)) { Write-Host 'Esc timer is already off.'; return $true }
        $record = Get-ToggleRecord
        if (-not $record -or -not $record.PSObject.Properties['Version'] -or $record.Version -ne 20) {
            Write-Host 'An older timer or a starting timer is active. Close the old timer window, or retry in a moment.' -ForegroundColor Yellow
            return $false
        }
        [IO.File]::WriteAllText((Get-ToggleStopPath $record),'stop')
        for ($i=0; $i -lt 80; $i++) {
            if (-not (Test-ToggleActive)) { Write-Host 'Esc timer stopped.' -ForegroundColor Green; return $true }
            Start-Sleep -Milliseconds 100
        }
        Write-Host 'Stop requested; allow the current key pair to finish.' -ForegroundColor Yellow
        return $false
    }
    function Show-MenuToggleMenu {
        Clear-Host
        Write-Host '  ESC TIMER | OPTIONAL' -ForegroundColor Cyan
        $active = Test-ToggleActive
        if ($active) { Write-Host '  Status: ON' -ForegroundColor Green } else { Write-Host '  Status: Off' -ForegroundColor DarkGray }
        Write-Host '  [1] Start / change interval'
        Write-Host '  [2] Stop timer'
        Write-Host '  [0] Back'
        Write-Host '  Use only where permitted; idle prevention is not verified.' -ForegroundColor Yellow
        Write-Host '  The timer briefly focuses each game. Keep Windows awake and unlocked.'
        Write-Host '  No second window; it keeps running after the launcher closes until stopped or Roblox exits.'
        $choice = (Read-Host '  Select option').Trim()
        if ($choice -eq '0') { return }
        if ($choice -eq '2') { [void](Stop-MenuToggle); return }
        if ($choice -ne '1') { return }
        $interval = 15
        $raw = Read-Host '  Interval in minutes (1-19, Enter = 15)'
        if (-not [string]::IsNullOrWhiteSpace($raw) -and (-not [int]::TryParse($raw.Trim(), [ref]$interval) -or $interval -lt 1 -or $interval -gt 19)) { Write-Host 'Invalid interval.' -ForegroundColor Yellow; Read-Host 'Press Enter' | Out-Null; return }
        $players = @(Get-Process -Name RobloxPlayerBeta -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq [Diagnostics.Process]::GetCurrentProcess().SessionId -and $_.MainWindowHandle -ne [IntPtr]::Zero })
        if (-not $players.Count) { Write-Host 'Launch Roblox first.' -ForegroundColor Yellow; Read-Host 'Press Enter' | Out-Null; return }
        if ((Read-Host ('  Start timer every '+$interval+' min for all running Roblox windows? (Y/N)')) -ne 'Y') { return }
        if ($active -and -not (Stop-MenuToggle)) { return }
        # Only the numeric interval is interpolated; the exact launcher path is inherited via environment.
        $command = '$env:ROBLOX_LAUNCHER_MODE="afk-worker"; $env:ROBLOX_TOGGLE_INTERVAL="'+$interval+'"; $lines=Get-Content -LiteralPath $env:ROBLOX_MULTI_BAT -Encoding UTF8; $i=[Array]::IndexOf($lines, ":POWERSHELL"); if($i -lt 0){exit 1}; & ([scriptblock]::Create(($lines[($i+1)..($lines.Length-1)] -join [Environment]::NewLine)))'
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
        $worker = Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList @('-NoLogo','-NoProfile','-WindowStyle','Hidden','-EncodedCommand',$encoded) -WindowStyle Hidden -PassThru
        for ($i=0; $i -lt 60; $i++) {
            $worker.Refresh()
            if ($worker.HasExited) { break }
            $record = Get-ToggleRecord
            if ($record -and $record.ProcessId -eq $worker.Id -and (Test-ToggleActive)) { return }
            Start-Sleep -Milliseconds 100
        }
        Write-Host 'Timer did not confirm startup. Check menu status and menu-toggle-v20.log.' -ForegroundColor Yellow
        Read-Host 'Press Enter' | Out-Null
    }
    if ($env:ROBLOX_LAUNCHER_MODE -eq 'afk-worker') { Start-MenuToggle ([int]$env:ROBLOX_TOGGLE_INTERVAL); exit 0 }
    if ($env:ROBLOX_LAUNCHER_MODE -eq 'afk') { Show-MenuToggleMenu; exit 0 }
    $folder = Split-Path -LiteralPath $env:ROBLOX_MULTI_BAT
    # First-run dependency setup. Fetch only from Microsoft's official site.
    $toolHome = Join-Path $env:LOCALAPPDATA 'RobloxDualLauncher\Tools'
    $tool = Join-Path $toolHome 'handle64.exe'
    $acceptFile = Join-Path $toolHome 'handle-license-accepted.txt'
    function Test-MicrosoftHandle([string]$path) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $false }
        $signature = Get-AuthenticodeSignature -LiteralPath $path
        return ($signature.Status -eq 'Valid' -and $null -ne $signature.SignerCertificate -and $signature.SignerCertificate.Subject -match 'Microsoft Corporation')
    }
    if (-not (Test-MicrosoftHandle $tool) -or -not (Test-Path -LiteralPath $acceptFile -PathType Leaf)) {
        Write-Host 'WELCOME | First-time setup' -ForegroundColor Cyan
        Write-Host 'This launcher needs Microsoft Sysinternals Handle, a free Windows utility.'
        Write-Host 'We will download it directly from Microsoft, show its license and verify its digital signature.'
        Write-Host 'This is an unofficial Roblox tool. It can disconnect games, and Roblox may restrict concurrent clients.' -ForegroundColor Yellow
        if ((Read-Host 'Download the Microsoft utility now? (Y/N)') -ne 'Y') { exit 0 }
        $tempSetup = Join-Path ([IO.Path]::GetTempPath()) ('RobloxLauncherSetup-' + [guid]::NewGuid().ToString('N'))
        try {
            [void][IO.Directory]::CreateDirectory($tempSetup)
            $download = Join-Path $tempSetup 'Handle.zip'
            Write-Host 'Downloading Microsoft Handle...' -ForegroundColor Cyan
            Invoke-WebRequest -UseBasicParsing -Uri 'https://download.sysinternals.com/files/Handle.zip' -OutFile $download -TimeoutSec 60
            $extract = Join-Path $tempSetup 'Extracted'
            Expand-Archive -LiteralPath $download -DestinationPath $extract -ErrorAction Stop
            $candidate = Join-Path $extract 'handle64.exe'
            $license = Join-Path $extract 'Eula.txt'
            if (-not (Test-MicrosoftHandle $candidate)) { throw 'Microsoft signature verification failed. Nothing was installed.' }
            if (-not (Test-Path -LiteralPath $license -PathType Leaf)) { throw 'Microsoft license file missing. Nothing was installed.' }
            Write-Host ''
            Write-Host (Get-Content -LiteralPath $license -Raw)
            if ((Read-Host 'Do you accept the Microsoft Sysinternals license? Type YES to accept') -ne 'YES') { Write-Host 'Setup canceled. Nothing was installed.'; exit 0 }
            [void][IO.Directory]::CreateDirectory($toolHome)
            Copy-Item -LiteralPath $candidate -Destination $tool -Force
            Copy-Item -LiteralPath $license -Destination (Join-Path $toolHome 'Eula.txt') -Force
            if (-not (Test-MicrosoftHandle $tool)) { throw 'Installed utility could not be verified.' }
            [IO.File]::WriteAllText($acceptFile, ('Accepted locally: ' + (Get-Date -Format 'o')))
            Write-Host '[OK] Microsoft Handle installed and verified.' -ForegroundColor Green
        } finally {
            if (Test-Path -LiteralPath $tempSetup) { Remove-Item -LiteralPath $tempSetup -Recurse -Force -ErrorAction SilentlyContinue }
        }
    }
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA) | Where-Object { $_ }
    $browser = $null
    foreach ($relative in @('Microsoft\Edge\Application\msedge.exe')) {
        foreach ($root in $roots) {
            $candidate = Join-Path $root $relative
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $browser = $candidate; break }
        }
        if ($browser) { break }
    }
    if (-not $browser) { throw 'Microsoft Edge is required. Install it from https://www.microsoft.com/edge and run this file again.' }
    $profileRoot = Join-Path $env:LOCALAPPDATA 'RobloxDualLauncher'
    $edgeRoot = Join-Path $profileRoot 'EdgeProfiles'
    $legacyDbPath = Join-Path $profileRoot 'accounts-v9.json'
    [void][IO.Directory]::CreateDirectory($edgeRoot)
    $logPath = Join-Path $profileRoot 'launcher-v20.log'
    function Note([string]$message, [string]$color = 'Gray') {
        Write-Host $message -ForegroundColor $color
        try {
            [void][IO.Directory]::CreateDirectory($profileRoot)
            if ((Test-Path -LiteralPath $logPath) -and (Get-Item -LiteralPath $logPath).Length -gt 262144) {
                [IO.File]::WriteAllText($logPath, '')
            }
            [IO.File]::AppendAllText($logPath, ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $message + [Environment]::NewLine))
        } catch { }
    }
    function Open-Profile([string]$profile, [string]$url, [bool]$background = $false) {
        $argsList = @(('--user-data-dir="' + $profile + '"'), '--new-window', '--start-maximized', '--no-first-run', '--no-default-browser-check', '--disable-background-mode')
        if ($background) {
            $argsList += @('--remote-debugging-port=0','--remote-debugging-address=127.0.0.1','--disable-background-timer-throttling','--disable-renderer-backgrounding','--disable-backgrounding-occluded-windows')
        }
        Start-Process -FilePath $browser -ArgumentList ($argsList + @($url))
    }
    # Track only the newly opened top-level window in each dedicated profile.
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class RobloxLauncherWindows {
    private delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] private static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] private static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] private static extern bool IsWindow(IntPtr h);
    [DllImport("user32.dll")] private static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] private static extern bool ShowWindowAsync(IntPtr h, int cmd);
    public static bool SetMaximized(long handle, uint expectedPid) {
        var h = new IntPtr(handle);
        if (!IsWindow(h) || !BrowserWindow(h)) return false;
        uint pid; GetWindowThreadProcessId(h, out pid);
        if (pid != expectedPid) return false;
        return ShowWindowAsync(h, 3);
    }
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] private static extern int GetClassName(IntPtr h, StringBuilder b, int n);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", SetLastError=true)] private static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
    public sealed class Window {
        public long Handle { get; set; }
        public uint ProcessId { get; set; }
    }
    private static bool BrowserWindow(IntPtr h) {
        var b = new StringBuilder(128);
        GetClassName(h, b, b.Capacity);
        return b.ToString() == "Chrome_WidgetWin_1";
    }
    public static Window[] List() {
        var result = new List<Window>();
        EnumWindows(delegate(IntPtr h, IntPtr l) {
            if (BrowserWindow(h) && (IsWindowVisible(h) || IsIconic(h))) {
                uint pid; GetWindowThreadProcessId(h, out pid);
                result.Add(new Window { Handle = h.ToInt64(), ProcessId = pid });
            }
            return true;
        }, IntPtr.Zero);
        return result.ToArray();
    }
    public static bool Matches(long handle, uint expectedPid) {
        var h = new IntPtr(handle);
        if (!IsWindow(h) || !BrowserWindow(h)) return false;
        uint pid; GetWindowThreadProcessId(h, out pid);
        return pid == expectedPid;
    }
    public static bool Close(long handle, uint expectedPid) {
        var h = new IntPtr(handle);
        if (!IsWindow(h) || !BrowserWindow(h)) return false;
        uint pid; GetWindowThreadProcessId(h, out pid);
        if (pid != expectedPid) return false;
        return PostMessage(h, 0x0010, IntPtr.Zero, IntPtr.Zero);
    }
}
'@
    function Get-ProfileBrowserIds([string]$profile) {
        $expectedParent=[IO.Path]::GetFullPath($edgeRoot).TrimEnd('\')
        if ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($profile)) -ne $expectedParent -or [IO.Path]::GetFileName($profile) -notmatch '^(Main|Alternate|Account-[a-f0-9]{32})$') { throw 'Refusing to target a browser outside dedicated Edge profiles.' }
        $exe = [IO.Path]::GetFileName($browser)
        $pattern = '(?i)(?:^|\s)"?--user-data-dir(?:=|\s+)"?' + [regex]::Escape($profile) + '(?:"|\s|$)'
        $owners = @(Get-CimInstance Win32_Process -Filter "Name='$exe'" | Where-Object {
            $_.SessionId -eq $session -and $_.CommandLine -match $pattern -and $_.CommandLine -notmatch '(?i)(?:^|\s)"?--type='
        } | ForEach-Object { [uint32]$_.ProcessId })
        $owners
    }
    function Get-ProfileWindows([string]$profile) {
        $owners = @(Get-ProfileBrowserIds $profile)
        [RobloxLauncherWindows]::List() | Where-Object { $owners -contains $_.ProcessId }
    }
    function Open-TrackedProfileRaw([string]$profile, [string]$url, [bool]$background = $false) {
        $before = @([RobloxLauncherWindows]::List() | ForEach-Object { $_.Handle })
        $useCdp = $false
        if ($background) {
            if (@(Get-ProfileBrowserIds $profile).Count -ne 0) {
                throw 'A dedicated Roblox browser is still open. Close that launcher browser, not your normal browser, and retry.'
            }
            $portFile = Join-Path $profile 'DevToolsActivePort'
            if (Test-Path -LiteralPath $portFile) { Remove-Item -LiteralPath $portFile -Force }
            $useCdp = $true
        }
        Open-Profile $profile $url $useCdp
        $deadline = (Get-Date).AddSeconds(8)
        $owners = @()
        do {
            Start-Sleep -Milliseconds 250
            $owners = @(Get-ProfileBrowserIds $profile)
            $fresh = @([RobloxLauncherWindows]::List() | Where-Object { $owners -contains $_.ProcessId -and $before -notcontains $_.Handle })
            if ($fresh.Count -eq 1) {
                $tracked = [pscustomobject]@{Handle=$fresh[0].Handle; ProcessId=$fresh[0].ProcessId; UseCdp=$useCdp; Port=0; TargetId=''; Before=$before; Minimized=$false}
                [void][RobloxLauncherWindows]::SetMaximized($tracked.Handle, $tracked.ProcessId)
                Note 'Launcher window tracked.'
                return $tracked
            }
            if ($fresh.Count -gt 1) { break }
        } while ((Get-Date) -lt $deadline)
        if ($useCdp -and $owners.Count -eq 1) {
            Note 'Window handle unavailable; trying the isolated browser tab directly.' 'Yellow'
            return [pscustomobject]@{Handle=0L; ProcessId=$owners[0]; UseCdp=$true; Port=0; TargetId=''; Before=$before; Minimized=$false}
        }
        Note 'Could not safely track the browser. Manual Play/cleanup may be required.' 'Yellow'
    }
    function Find-TrackedWindow($window, [string]$profile) {
        if ($null -eq $window) { return }
        if (@(Get-ProfileBrowserIds $profile) -notcontains $window.ProcessId) { return }
        $matches = @([RobloxLauncherWindows]::List() | Where-Object { $_.ProcessId -eq $window.ProcessId -and $window.Before -notcontains $_.Handle })
        if ($window.Handle -ne 0) {
            $matches = @($matches | Where-Object { $_.Handle -eq $window.Handle })
        }
        if ($matches.Count -eq 1) { $window.Handle = $matches[0].Handle; return $matches[0] }
    }
    function Test-CdpOwner($window, [string]$profile, [int]$port) {
        if ($null -eq $window -or $port -lt 1 -or $port -gt 65535) { return $false }
        if (@(Get-ProfileBrowserIds $profile) -notcontains $window.ProcessId) { return $false }
        $listeners = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
        return ($listeners.Count -gt 0 -and @($listeners | Where-Object { $_.OwningProcess -ne $window.ProcessId -or $_.LocalAddress -notin @('127.0.0.1','::1') }).Count -eq 0)
    }
    # Dedicated Edge profile windows only: close leftovers before reuse.
    # No browser-wide taskkill, no deletion of preferences, cookies or login data.
    function Clear-ProfileWindows([string]$profile) {
        if (@(Get-ProfileBrowserIds $profile).Count -eq 0) { return }
        Note 'Closing leftover windows in this dedicated Roblox profile...' 'Yellow'
        foreach ($w in @(Get-ProfileWindows $profile)) {
            if (@(Get-ProfileBrowserIds $profile) -contains $w.ProcessId) {
                [void][RobloxLauncherWindows]::Close($w.Handle,$w.ProcessId)
            }
        }
        $until=(Get-Date).AddSeconds(5)
        do {
            if (@(Get-ProfileBrowserIds $profile).Count -eq 0) { return }
            Start-Sleep -Milliseconds 250
        } while ((Get-Date) -lt $until)
        throw 'Dedicated browser is still running. Close its windows or approve its close prompt, then retry. Your ordinary browser was not closed.'
    }
    function Test-LauncherPage($page) {
        if ($page.type -ne 'page' -or $page.id -notmatch '^[a-zA-Z0-9-]+$') { return $false }
        return ($page.url -match '^https://(?:[a-z0-9-]+\.)*roblox\.com(?:/|$)' -or $page.url -match '^(about:blank|(?:chrome|brave|edge)://newtab/?)$')
    }
    function Clear-StaleTabs($window,[string]$profile,[string]$keepId) {
        if (-not (Test-CdpOwner $window $profile $window.Port)) { throw 'Isolated DevTools owner not verified.' }
        $base="http://127.0.0.1:$($window.Port)"
        $targets=Invoke-RestMethod -Uri "$base/json/list" -TimeoutSec 2
        $stale=@($targets | Where-Object { $_.id -ne $keepId -and $_.type -eq 'page' -and $_.id -match '^[a-zA-Z0-9-]+$' })
        foreach ($tab in $stale) {
            # Confirm the profile/port again before closing a target.
            if (-not (Test-CdpOwner $window $profile $window.Port)) { throw 'Dedicated browser changed during cleanup.' }
            try { $null=Invoke-WebRequest -UseBasicParsing -Uri "$base/json/close/$($tab.id)" -TimeoutSec 2 } catch { }
        }
        if ($stale.Count -gt 0) {
            $ids=@($stale | ForEach-Object {$_.id})
            $remaining=@()
            for ($n=0;$n -lt 8;$n++) {
                $currentTargets=Invoke-RestMethod -Uri "$base/json/list" -TimeoutSec 2
                $remaining=@($currentTargets | Where-Object {$ids -contains $_.id})
                if ($remaining.Count -eq 0) { break }
                Start-Sleep -Milliseconds 250
            }
            if ($remaining.Count) { Note 'Some old tabs did not close; Auto Play will still target the exact new tab.' 'Yellow' }
            else { Note ('[OK] Removed '+$stale.Count+' old dedicated Edge tab(s).') 'Green' }
        }
    }
    function Open-TrackedProfile([string]$profile,[string]$url,[bool]$background=$false) {
        if (-not $background) { return (Open-TrackedProfileRaw $profile $url $false) }
        Clear-ProfileWindows $profile
        # Start with a blank page, then create one uniquely identified target via CDP.
        $window=Open-TrackedProfileRaw $profile 'about:blank' $true
        if ($null -eq $window) { throw 'Could not track dedicated browser.' }
        try {
            $until=(Get-Date).AddSeconds(8)
            $portFile=Join-Path $profile 'DevToolsActivePort'
            do {
                if (Test-Path -LiteralPath $portFile) {
                    $lines=@(Get-Content -LiteralPath $portFile -ErrorAction SilentlyContinue)
                    if ($lines.Count -ge 2 -and $lines[0] -match '^\d{1,5}$') {
                        $port=[int]$lines[0]
                        if (Test-CdpOwner $window $profile $port) { $window.Port=$port; break }
                    }
                }
                Start-Sleep -Milliseconds 250
            } while ((Get-Date) -lt $until)
            if ($window.Port -eq 0) { throw 'Isolated browser debugging port unavailable.' }
            $base="http://127.0.0.1:$($window.Port)"
            $encoded=[uri]::EscapeDataString($url)
            $target=Invoke-RestMethod -Method Put -Uri "$base/json/new?$encoded" -TimeoutSec 4
            if ($target.type -ne 'page' -or $target.id -notmatch '^[a-zA-Z0-9-]+$') { throw 'No unique new tab ID returned.' }
            $window.TargetId=[string]$target.id
            Clear-StaleTabs $window $profile $window.TargetId
            # Update the window handle after session-restored windows have closed.
            $windows=@(Get-ProfileWindows $profile)
            if ($windows.Count -eq 1) {
                $window.Handle=$windows[0].Handle
                $window.ProcessId=$windows[0].ProcessId
                [void][RobloxLauncherWindows]::SetMaximized($window.Handle,$window.ProcessId)
                $window.Minimized=$false
            } else { $window.Handle=0L; $window.Minimized=$false }
            Note '[OK] Fresh game/setup tab tracked by its exact ID.' 'Green'
            return $window
        } catch {
            Restore-TrackedProfile $window $profile
            throw
        }
    }
    function Close-TrackedProfile($window, [string]$profile) {
        if ($null -eq $window) { Note 'Browser not tracked; close only the dedicated Edge window manually.' 'Yellow'; return }
        if (@(Get-ProfileBrowserIds $profile).Count -eq 0) { Note 'Dedicated Edge already closed.' 'Green'; return }
        $socket=$null
        try {
            if (Test-CdpOwner $window $profile $window.Port) {
                $base="http://127.0.0.1:$($window.Port)"
                if ($window.TargetId -match '^[a-zA-Z0-9-]+$') { Clear-StaleTabs $window $profile $window.TargetId }
                $version=Invoke-RestMethod -Uri "$base/json/version" -TimeoutSec 2
                $address=[uri]$version.webSocketDebuggerUrl
                if ($address.Scheme -eq 'ws' -and $address.Host -eq '127.0.0.1' -and $address.Port -eq $window.Port -and $address.AbsolutePath -match '^/devtools/browser/[a-zA-Z0-9-]+$' -and (Test-CdpOwner $window $profile $window.Port)) {
                    $socket=[System.Net.WebSockets.ClientWebSocket]::new()
                    $cts=[System.Threading.CancellationTokenSource]::new(2500)
                    try { $socket.ConnectAsync($address,$cts.Token).GetAwaiter().GetResult() | Out-Null } finally { $cts.Dispose() }
                    # Browser.close may disconnect before replying. Verify process exit below.
                    try { $null=Invoke-CdpCommand $socket 'Browser.close' @{} 1 } catch { }
                }
            }
        } catch { Note 'Direct Edge shutdown unavailable; trying dedicated window close.' 'Yellow' }
        finally { if ($socket) { $socket.Dispose() } }
        $until=(Get-Date).AddSeconds(3)
        do {
            if (@(Get-ProfileBrowserIds $profile).Count -eq 0) { Note '[OK] Dedicated Edge browser closed (verified).' 'Green'; return }
            Start-Sleep -Milliseconds 250
        } while ((Get-Date) -lt $until)
        try {
            Clear-ProfileWindows $profile
            Note '[OK] Dedicated Edge browser closed (verified).' 'Green'
        } catch {
            Note 'Dedicated Edge did not exit. Close that window manually; personal browsers were not targeted.' 'Yellow'
            Restore-TrackedProfile $window $profile
        }
    }
    function Get-GamePlayers {
        @(Get-Process -Name RobloxPlayerBeta -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
    }
    # Close only existing Roblox Player and its launcher in this Windows session.
    # Never call this inside the per-account launch loop.
    function Get-ExistingRobloxClients {
        @(Get-Process -Name RobloxPlayerBeta,RobloxPlayerLauncher -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
    }
    function Clear-ExistingRobloxClients {
        $clients = @(Get-ExistingRobloxClients)
        if ($clients.Count -eq 0) { Note '[OK] No existing Roblox Player processes.' 'Green'; return }
        Note ('[STARTUP] Closing ' + $clients.Count + ' existing Roblox process(es). Active games will disconnect.') 'Yellow'
        foreach ($client in $clients) {
            try { if (-not $client.HasExited) { [void]$client.CloseMainWindow() } } catch { }
        }
        $deadline = (Get-Date).AddSeconds(4)
        while ((Get-Date) -lt $deadline) {
            if (@(Get-ExistingRobloxClients).Count -eq 0) { break }
            Start-Sleep -Milliseconds 250
        }
        # Handle background/tray clients that have no visible window and stubborn clients.
        $deadline = (Get-Date).AddSeconds(5)
        do {
            $remaining = @(Get-ExistingRobloxClients)
            if ($remaining.Count -eq 0) { break }
            foreach ($client in $remaining) {
                try {
                    if (-not $client.HasExited) { $client.Kill() }
                } catch {
                    if (-not $client.HasExited) { Note ('Could not stop PID ' + $client.Id + ': ' + $_.Exception.Message) 'Yellow' }
                }
            }
            Start-Sleep -Milliseconds 350
        } while ((Get-Date) -lt $deadline)
        # Check twice to catch a launcher briefly respawning a player.
        Start-Sleep -Milliseconds 400
        if (@(Get-ExistingRobloxClients).Count -gt 0) {
            throw 'Roblox is still running. Close it in Task Manager or check permissions, then retry. No new clients were started.'
        }
        Note '[OK] Existing Roblox Player processes closed and verified.' 'Green'
    }
    function Restore-TrackedProfile($window, [string]$profile) {
        if ($null -eq $window) { return }
        try {
            if ($window.TargetId -match '^[a-zA-Z0-9-]+$' -and (Test-CdpOwner $window $profile $window.Port)) {
                try { $null=Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$($window.Port)/json/activate/$($window.TargetId)" -TimeoutSec 2 } catch { }
            }
            $verified = Find-TrackedWindow $window $profile
            if ($null -ne $verified) {
                [void][RobloxLauncherWindows]::SetMaximized($verified.Handle, $verified.ProcessId)
                $window.Minimized = $false
            }
        } catch { }
    }
    function Invoke-CdpCommand([System.Net.WebSockets.ClientWebSocket]$socket, [string]$method, [hashtable]$params, [int]$messageId) {
        $cts = [System.Threading.CancellationTokenSource]::new(3500)
        try {
            $payload = @{id=$messageId; method=$method; params=$params} | ConvertTo-Json -Depth 6 -Compress
            $bytes = [Text.Encoding]::UTF8.GetBytes($payload)
            $segment = [ArraySegment[byte]]::new($bytes)
            $socket.SendAsync($segment, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $cts.Token).GetAwaiter().GetResult() | Out-Null
            $buffer = New-Object byte[] 16384
            do {
                $stream = [IO.MemoryStream]::new()
                try {
                    do {
                        $packet = $socket.ReceiveAsync([ArraySegment[byte]]::new($buffer), $cts.Token).GetAwaiter().GetResult()
                        if ($packet.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close) { throw 'DevTools disconnected.' }
                        $stream.Write($buffer, 0, $packet.Count)
                        if ($stream.Length -gt 1048576) { throw 'Unexpectedly large DevTools response.' }
                    } until ($packet.EndOfMessage)
                    $reply = [Text.Encoding]::UTF8.GetString($stream.ToArray()) | ConvertFrom-Json
                } finally { $stream.Dispose() }
            } until ($reply.id -eq $messageId)
            if ($reply.error -or $reply.result.exceptionDetails) { throw 'DevTools evaluation failed.' }
            return $reply.result
        } finally { $cts.Dispose() }
    }
    function Invoke-BackgroundPlay($window, [string]$profile) {
        if ($null -eq $window -or -not $window.UseCdp) { return 'unavailable' }
        $deadline = (Get-Date).AddSeconds(12)
        $portFile = Join-Path $profile 'DevToolsActivePort'
        $socket = $null
        $attempted = $false
        $last = 'waiting for browser debugging port'
        $pagePattern = '^https://(?:www\.)?roblox\.com/games/' + $placeId + '(?:[/?#]|$)'
        $selector = @'
(() => {
  if (!['roblox.com','www.roblox.com'].includes(location.hostname) || location.protocol !== 'https:' || !/^GAMEPATH(?:\/|$)/.test(location.pathname)) return {status:'wrong-page'};
  const visible = e => {
    if (e.disabled || e.getAttribute('aria-disabled') === 'true' || e.closest('[hidden],[aria-hidden="true"],[inert]')) return false;
    const style = getComputedStyle(e);
    return style.display !== 'none' && style.visibility === 'visible' && e.getClientRects().length > 0;
  };
  const controls = [...document.querySelectorAll('button,[role="button"],a#game-detail-play-button,a#game-details-play-button')];
  const safe = e => !/buy|purchase|robux|subscribe|install|download/i.test((e.getAttribute('aria-label')||'')+' '+(e.innerText||''));
  const exact = '#game-detail-play-button,#game-details-play-button,#play-button,[data-testid="game-play-button"],[data-testid="play-button"],[data-testid="game-details-play-button"],[data-testid="game-detail-play-button"],#game-play-button,[data-testid="experience-play-button"],button.btn-common-play-game-lg,button.btn-play-game';
  const known = controls.filter(e => visible(e) && safe(e) && (e.matches(exact) || e.querySelector(exact)));
  const named = controls.filter(e => visible(e) && safe(e) && /^(play|play game|play experience)$/i.test((e.getAttribute('aria-label')||e.getAttribute('title')||e.innerText||'').trim()));
  const candidates = known.length ? known : named;
  const unique = candidates.filter(e => !candidates.some(child => child !== e && e.contains(child)));
  if (unique.length !== 1) return {status:unique.length ? 'ambiguous' : 'not-ready'};
  const e = unique[0];
  e.scrollIntoView({block:'center',inline:'center'});
  const r = e.getBoundingClientRect(), x = r.left+r.width/2, y = r.top+r.height/2;
  const hit = document.elementFromPoint(x,y);
  if (!hit || !(e===hit || e.contains(hit))) return {status:'obscured'};
  return {status:'ready', x, y};
})()
'@
        $selector = $selector.Replace('GAMEPATH', ('\/games\/' + $placeId))
        try {
            do {
                if ((Get-Date) -ge $deadline) { Note ("Auto Play: " + $last) 'Yellow'; return 'unavailable' }
                if (@(Get-GamePlayers | Where-Object { $existingIds -notcontains $_.Id -and $_.MainWindowHandle -ne 0 }).Count -gt 0) { return 'already-started' }
                Start-Sleep -Milliseconds 250
                if (-not (Test-Path -LiteralPath $portFile)) { continue }
                $portLines = @(Get-Content -LiteralPath $portFile -ErrorAction SilentlyContinue)
                if ($portLines.Count -lt 2 -or $portLines[0] -notmatch '^\d{1,5}$') { continue }
                $port = [int]$portLines[0]
                if ($port -lt 1 -or $port -gt 65535) { continue }
                if ($window.Port -ne $port) {
                    $last = 'checking isolated debugging port'
                    if (-not (Test-CdpOwner $window $profile $port)) { continue }
                    $window.Port = $port
                }
                $last = 'waiting for game page'
                try { $targets = Invoke-RestMethod -Uri "http://127.0.0.1:$port/json/list" -TimeoutSec 2 } catch { continue }
                $pages = @($targets | Where-Object { $_.type -eq 'page' -and $_.id -eq $window.TargetId -and $_.url -match $pagePattern })
                if ($pages.Count -ne 1) { continue }
                $address = [uri]$pages[0].webSocketDebuggerUrl
                if ($address.Scheme -ne 'ws' -or $address.Host -ne '127.0.0.1' -or $address.Port -ne $port -or $address.AbsolutePath -ne ('/devtools/page/' + $window.TargetId) -or $pages[0].id -notmatch '^[a-zA-Z0-9-]+$') { return 'unavailable' }
                $window.TargetId = [string]$pages[0].id
                $socket = [System.Net.WebSockets.ClientWebSocket]::new()
                $cts = [System.Threading.CancellationTokenSource]::new(2500)
                try { $socket.ConnectAsync($address, $cts.Token).GetAwaiter().GetResult() | Out-Null } finally { $cts.Dispose() }
                break
            } while ($true)
            $messageId = 0
            $restored = $false
            do {
                if (@(Get-GamePlayers | Where-Object { $existingIds -notcontains $_.Id -and $_.MainWindowHandle -ne 0 }).Count -gt 0) { return 'already-started' }
                $messageId++
                $reply = Invoke-CdpCommand $socket 'Runtime.evaluate' @{expression=$selector; returnByValue=$true} $messageId
                $hit = $reply.result.value
                $last = [string]$hit.status
                if ($last -eq 'ready') {
                    $attempted = $true
                    $messageId++
                    $null = Invoke-CdpCommand $socket 'Input.dispatchMouseEvent' @{type='mousePressed';x=[double]$hit.x;y=[double]$hit.y;button='left';buttons=1;clickCount=1} $messageId
                    $messageId++
                    $null = Invoke-CdpCommand $socket 'Input.dispatchMouseEvent' @{type='mouseReleased';x=[double]$hit.x;y=[double]$hit.y;button='left';buttons=0;clickCount=1} $messageId
                    Note 'Play activated with a browser-local click.' 'Green'
                    return 'clicked'
                }
                if ($last -eq 'ambiguous') { break }
                if (-not $restored -and ($last -eq 'obscured' -or ((Get-Date).AddSeconds(5) -ge $deadline))) {
                    Restore-TrackedProfile $window $profile
                    $restored = $true
                    Note 'Maximized game tab to finish Play detection.' 'Yellow'
                }
                Start-Sleep -Milliseconds 300
            } while ((Get-Date) -lt $deadline)
            Note ('Auto Play: ' + $last + '; use manual Play.') 'Yellow'
            return 'unavailable'
        } catch {
            Note ('Auto Play failed during ' + $last + ': ' + $_.Exception.Message + '. Check the game tab.') 'Yellow'
            if ($attempted) { return 'uncertain' }
            return 'unavailable'
        } finally { if ($null -ne $socket) { $socket.Dispose() } }
    }
    function Start-AccountGame($window, [string]$profile, [string]$label, [int[]]$existingIds) {
        Note "Looking for Play in the $label game tab..."
        $backgroundResult = Invoke-BackgroundPlay $window $profile
        $restored = $false
        if ($backgroundResult -eq 'unavailable') {
            Restore-TrackedProfile $window $profile
            $restored = $true
            Note 'Click Play manually if needed. No Enter press required.' 'Yellow'
        } else { Note 'Waiting for Roblox Player...' }
        $restoreAt = (Get-Date).AddSeconds(6)
        $deadline = (Get-Date).AddSeconds(75)
        do {
            $newPlayers = @(Get-GamePlayers | Where-Object { $existingIds -notcontains $_.Id -and $_.MainWindowHandle -ne 0 })
            if ($newPlayers.Count -gt 0) {
                $newId = $newPlayers[0].Id
                Note 'Roblox window detected; checking process stability (4 seconds).'
                Start-Sleep -Seconds 4
                if (@(Get-GamePlayers | Where-Object { $_.Id -eq $newId -and $_.MainWindowHandle -ne 0 }).Count -gt 0) { return $true }
            }
            if (-not $restored -and (Get-Date) -ge $restoreAt) {
                Restore-TrackedProfile $window $profile
                $restored = $true
                Note 'Browser maximized. Approve any Roblox permission prompt or click Play if needed.' 'Yellow'
            }
            Start-Sleep -Milliseconds 400
        } while ((Get-Date) -lt $deadline)
        Note 'No new Roblox desktop window confirmed. Browser left open for retry.' 'Yellow'
        return $false
    }
    $session = (Get-Process -Id $PID).SessionId
    # Store only the public numeric place ID, never credentials or URL query tokens.
    $savedGamePath = Join-Path $profileRoot 'saved-game.txt'
    function Get-PlaceId([string]$value) {
        if ([string]::IsNullOrWhiteSpace($value)) { return }
        $value = $value.Trim()
        if ($value -match '^[1-9][0-9]{0,19}$') { return $value }
        if ($value -match '^https://(?:www\.)?roblox\.com/games/([1-9][0-9]{0,19})(?:[/?#].*)?$') { return $Matches[1] }
    }
    function Get-SavedPlaceId {
        if (-not (Test-Path -LiteralPath $savedGamePath -PathType Leaf)) { return }
        try {
            $value = [IO.File]::ReadAllText($savedGamePath).Trim()
            if ($value -match '^[1-9][0-9]{0,19}$') { return $value }
        } catch { Write-Host 'Saved game could not be read. Set it again.' -ForegroundColor Yellow }
    }
    $dbPath = Join-Path $profileRoot 'accounts-edge-v13.json'
    function Save-Accounts {
        [void][IO.Directory]::CreateDirectory($profileRoot)
        $tmp = $dbPath + '.tmp'
        [IO.File]::WriteAllText($tmp, (ConvertTo-Json -InputObject @($script:accounts) -Depth 4), [Text.UTF8Encoding]::new($false))
        if (Test-Path -LiteralPath $dbPath) { [IO.File]::Replace($tmp, $dbPath, ($dbPath + '.bak')) }
        else { [IO.File]::Move($tmp, $dbPath) }
    }
    function New-Account([string]$key, [string]$name, [string]$game) {
        [pscustomobject]@{Profile=$key; Name=$name; Username=''; UserId=''; NameChecked=$false; PlaceId=$game}
    }
    function Account-Path($account) {
        if ($account.Profile -notmatch '^(Main|Alternate|Account-[a-f0-9]{32})$') { throw 'Invalid saved profile key.' }
        Join-Path $edgeRoot $account.Profile
    }
    function Clean-Name([string]$value) {
        $v = ($value -replace '[\p{Cc}\p{Cf}]','').Trim()
        if ($v.Length -gt 80) { $v = $v.Substring(0,80) }
        $v
    }
    function Account-Label($account) {
        if ($account.Username -and $account.Username -ne $account.Name) { return ('{0} (@{1})' -f $account.Name,$account.Username) }
        return [string]$account.Name
    }
    # Windows PowerShell 5.1 can emit a JSON array as a single pipeline object.
    # Flatten explicitly, then construct new account records with a complete schema.
    function Expand-AccountRecords($node) {
        if ($node -is [System.Array]) {
            foreach ($entry in $node) { Expand-AccountRecords $entry }
        } elseif ($null -ne $node) {
            Write-Output $node
        } else {
            throw 'Null record in account database. Original data left unchanged.'
        }
    }
    function Get-AccountField($record,[string]$key,[string]$default = '') {
        $property = $record.PSObject.Properties[$key]
        if ($null -eq $property -or $null -eq $property.Value) { return $default }
        if ($property.Value -is [System.Array] -or $property.Value -is [System.Management.Automation.PSCustomObject]) {
            throw ('Invalid account field: '+$key+'. Original data left unchanged.')
        }
        return [string]$property.Value
    }
    function Read-AccountDatabase([string]$path) {
        $raw = [IO.File]::ReadAllText($path).Trim()
        if ($raw -eq '[]' -or $raw -match '^\[\s*\]$') { return }
        if (-not $raw -or $raw -eq 'null') { throw 'Empty account database. Original data left unchanged.' }
        $decoded = ConvertFrom-Json -InputObject $raw -ErrorAction Stop
        $seen = @{}
        foreach ($record in @(Expand-AccountRecords $decoded)) {
            if ($record -isnot [System.Management.Automation.PSCustomObject]) { throw 'Invalid account record. Original data left unchanged.' }
            $key = Get-AccountField $record 'Profile'
            if ($key -notmatch '^(Main|Alternate|Account-[a-f0-9]{32})$' -or $seen.ContainsKey($key)) {
                throw 'Invalid or duplicate profile key. Original data left unchanged.'
            }
            $seen[$key] = $true
            $name = Clean-Name (Get-AccountField $record 'Name' $key)
            if (-not $name) { $name = $key }
            $game = Get-AccountField $record 'PlaceId'
            if ($game -and $game -notmatch '^[1-9][0-9]{0,19}$') { throw 'Invalid saved place ID. Original data left unchanged.' }
            $a = New-Account $key $name $game
            $a.Username = Clean-Name (Get-AccountField $record 'Username')
            $a.UserId = Get-AccountField $record 'UserId'
            $a.NameChecked = [bool]$a.UserId
            $checkedProperty = $record.PSObject.Properties['NameChecked']
            if ($null -ne $checkedProperty) {
                $flag = $checkedProperty.Value
                if ($flag -is [bool]) { $a.NameChecked = $flag }
                elseif ([string]$flag -eq 'true') { $a.NameChecked = $true }
                elseif ([string]$flag -eq 'false') { $a.NameChecked = $false }
            }
            $a
        }
    }
    $script:accounts = @()
    if (Test-Path -LiteralPath $dbPath) {
        $script:accounts = @(Read-AccountDatabase $dbPath)
    } elseif (Test-Path -LiteralPath $legacyDbPath) {
        $script:accounts = @(Read-AccountDatabase $legacyDbPath)
        foreach ($a in $script:accounts) { $a.NameChecked = $false; $a.UserId = ''; $a.Username = '' }
        Save-Accounts
        Note 'Imported saved names and game IDs. Sign into each new Edge profile once.' 'Yellow'
    } else {
        $legacy = [string](Get-SavedPlaceId)
        foreach ($key in @('Main','Alternate')) {
            if (Test-Path -LiteralPath (Join-Path $profileRoot $key) -PathType Container) {
                $script:accounts += New-Account $key $key $legacy
            }
        }
        Save-Accounts
    }
    function Get-Identity($window, [string]$profile) {
        if ($null -eq $window -or -not $window.UseCdp) { return }
        $socket = $null
        try {
            $file = Join-Path $profile 'DevToolsActivePort'
            $lines = @(Get-Content -LiteralPath $file -ErrorAction Stop)
            if ($lines.Count -lt 2 -or $lines[0] -notmatch '^\d{1,5}$') { return }
            $port = [int]$lines[0]
            if (-not (Test-CdpOwner $window $profile $port)) { return }
            $window.Port = $port
            $targets = Invoke-RestMethod -Uri "http://127.0.0.1:$port/json/list" -TimeoutSec 2
            $pages = @($targets | Where-Object { $_.type -eq 'page' -and $_.id -eq $window.TargetId -and $_.url -match '^https://(?:www\.)?roblox\.com/' })
            if ($pages.Count -ne 1 -or $pages[0].id -notmatch '^[a-zA-Z0-9-]+$') { return }
            $address = [uri]$pages[0].webSocketDebuggerUrl
            if ($address.Scheme -ne 'ws' -or $address.Host -ne '127.0.0.1' -or $address.Port -ne $port -or $address.AbsolutePath -ne ('/devtools/page/' + $pages[0].id)) { return }
            $window.TargetId = [string]$pages[0].id
            $socket = [System.Net.WebSockets.ClientWebSocket]::new()
            $cts = [System.Threading.CancellationTokenSource]::new(2500)
            try { $socket.ConnectAsync($address,$cts.Token).GetAwaiter().GetResult() | Out-Null } finally { $cts.Dispose() }
            # Navigate the isolated signed-in tab to Roblox's own identity endpoint.
            # The browser supplies its session normally; never read or export cookies.
            $null = Invoke-CdpCommand $socket 'Page.navigate' @{url='https://users.roblox.com/v1/users/authenticated'} 1
            $expr = @'
(() => {
 if (location.origin !== 'https://users.roblox.com' || location.pathname !== '/v1/users/authenticated') return null;
 try { const a=JSON.parse(document.body.innerText); if (!a.id || !a.name) return null; return {id:String(a.id),name:String(a.name),displayName:String(a.displayName||a.name)}; } catch { return null; }
})()
'@
            $identity = $null
            for ($n=2; $n -lt 10; $n++) {
                Start-Sleep -Milliseconds 350
                try { $r = Invoke-CdpCommand $socket 'Runtime.evaluate' @{expression=$expr;returnByValue=$true} $n } catch { continue }
                $v = $r.result.value
                if ($v -and $v.id -match '^[1-9][0-9]{0,19}$' -and $v.name) { $identity=$v; break }
            }
            return $identity
        } catch { Note 'Automatic account name detection unavailable.' 'Yellow' }
        finally {
            if ($socket) {
                try { $null = Invoke-CdpCommand $socket 'Page.navigate' @{url='https://www.roblox.com/home'} 20 } catch { }
                $socket.Dispose()
            }
        }
    }
    function Read-Game($account) {
        Write-Host 'Choose a public game in the dedicated Roblox browser. Do NOT click Play.'
        Write-Host 'Copy the URL (Ctrl+L, Ctrl+C) and paste it here.'
        if ($account.PlaceId) { Write-Host ('Current game: https://www.roblox.com/games/' + $account.PlaceId) }
        while ($true) {
            $value = (Read-Host 'Game URL or place ID (Enter to keep current / cancel)').Trim()
            if (-not $value) { return }
            $id = Get-PlaceId $value
            if ($id) { $account.PlaceId = $id; return }
            Write-Host 'Invalid public Roblox game link. Try again.' -ForegroundColor Yellow
        }
    }
    function Configure-Account($account,[bool]$login,[bool]$game) {
        $profile = Account-Path $account
        $window = $null
        try {
            $window = Open-TrackedProfile $profile 'https://www.roblox.com/home' $true
            Restore-TrackedProfile $window $profile
            if ($login) {
                Read-Host ('Log in to '+(Account-Label $account)+' in Edge, then press Enter here') | Out-Null
                $identity = Get-Identity $window $profile
                if ($identity) {
                    $id = [string]$identity.id
                    if (@($script:accounts | Where-Object { $_.Profile -ne $account.Profile -and $_.UserId -eq $id }).Count -gt 0) { throw 'This Roblox user is already saved in another profile. Sign in to a different account.' }
                    $account.UserId = $id
                    $account.Username = Clean-Name $identity.name
                    $account.Name = Clean-Name $identity.displayName
                    $account.NameChecked = $true
                    Note ('Detected account: ' + (Account-Label $account)) 'Green'
                } else {
                    Write-Host 'Could not verify the signed-in name. Check the browser. Enter a local label, or cancel.' -ForegroundColor Yellow
                    $name = Clean-Name (Read-Host 'Account label (Enter to cancel)')
                    if (-not $name) { return $false }
                    $account.Name = $name; $account.Username = ''; $account.UserId = ''; $account.NameChecked = $true
                }
            }
            if ($game) { Read-Game $account }
            return $true
        } finally {
            if ($window) { Close-TrackedProfile $window $profile }
            else { Note 'Close only the dedicated launcher window if it remains open.' 'Yellow' }
        }
    }
    function Show-Accounts {
        if ($script:accounts.Count -eq 0) { Write-Host '  No saved accounts. Use option 2 to add one.' -ForegroundColor Yellow; return }
        for ($i=0;$i -lt $script:accounts.Count;$i++) {
            $a=$script:accounts[$i]; $game=if($a.PlaceId){$a.PlaceId}else{'not set'}
            $verified=if($a.UserId){''}else{' [name unverified]'}
            Write-Host ('  [{0}] {1}{2}  | Game: {3}' -f ($i+1),(Account-Label $a),$verified,$game)
        }
    }
    function Select-Accounts([bool]$multiple) {
        Show-Accounts
        if ($script:accounts.Count -eq 0) { return }
        $prompt=if($multiple){'Select numbers separated by commas, A for all, Enter to cancel'}else{'Select account number (Enter to cancel)'}
        while ($true) {
            $inputValue=(Read-Host $prompt).Trim()
            if (-not $inputValue) { return }
            if ($multiple -and $inputValue -eq 'A') { return $script:accounts }
            $items=@($inputValue -split '\s*,\s*')
            if (-not $multiple -and $items.Count -ne 1) { continue }
            $indices=@(); $valid=$true
            foreach($item in $items) {
                $number=0
                if (-not [int]::TryParse($item,[ref]$number) -or $number -lt 1 -or $number -gt $script:accounts.Count) { $valid=$false; break }
                if ($indices -notcontains $number) { $indices += $number }
            }
            if ($valid) { foreach($number in $indices){ $script:accounts[$number-1] }; return }
            Write-Host 'Invalid account selection.' -ForegroundColor Yellow
        }
    }

    function Prepare-NextClient {
                $closeCode = {
                    param($tool, $session)
                    $ErrorActionPreference = 'Stop'
                    try {
                        $players = @(Get-Process -Name RobloxPlayerBeta -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
                        if ($players.Count -eq 0) { throw 'Roblox is no longer running.' }
                        $closed = 0
                        foreach ($player in $players) {
                            $procId = $player.Id
                            Write-Host "Searching Roblox PID $procId ..."
                            $rows = @(& $tool -accepteula -nobanner -a -p $procId ROBLOX_singletonEvent 2>&1 | ForEach-Object { $_.ToString() })
                            $scanExit = $LASTEXITCODE
                            if (($rows -join "`n") -match '(?i)access is denied|access denied|error opening|unable to open') { throw "Cannot inspect PID $procId." }
                            $matched = 0
                            foreach ($line in $rows) {
                                $hex = $null
                                if ($line -match '(?i)^\s*RobloxPlayerBeta\.exe\s+pid:\s*(\d+)\s+type:\s*Event\s+([0-9a-f]+):\s+.*\\ROBLOX_singletonEvent\s*$') {
                                    if ([int]$Matches[1] -eq $procId) { $hex = $Matches[2] }
                                } elseif ($line -match '(?i)^\s*([0-9a-f]+):\s+Event\s+.*\\ROBLOX_singletonEvent\s*$') {
                                    $hex = $Matches[1]
                                }
                                if (-not $hex) { continue }
                                $matched++
                                Write-Host "Closing singleton event $hex in PID $procId ..."
                                $result = @(& $tool -accepteula -nobanner -c $hex -p $procId -y 2>&1 | ForEach-Object { $_.ToString() })
                                $closeExit = $LASTEXITCODE
                                $result | ForEach-Object { Write-Host $_ }
                                if ($closeExit -ne 0 -or ($result -join "`n") -notmatch '(?i)handle closed') { throw "Could not confirm closure in PID $procId." }
                                $closed++
                            }
                            if ($matched -eq 0) {
                                if (($rows -join "`n") -match '(?i)no matching handles found') { Write-Host 'No matching event in this process.' }
                                else { $rows | ForEach-Object { Write-Host $_ }; throw "Unrecognized Handle output (exit $scanExit). No further handles will be closed." }
                            }
                        }
                        if ($closed -eq 0) { Write-Host 'No matching singleton event found; it may already be closed.' }
                        Write-Host "Closed $closed singleton event handle(s)."
                        exit 0
                    } catch {
                        Write-Host $_.Exception.Message -ForegroundColor Red
                        Start-Sleep -Seconds 3
                        exit 1
                    }
                }
                # Elevate only Handle work, not the new Roblox client.
                $quotedTool = $tool.Replace("'", "''")
                $command = "& { $($closeCode.ToString()) } '$quotedTool' $session"
                $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
                Write-Host 'Approve the administrator prompt to close the singleton event.'
                $worker = Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList @('-NoLogo','-NoProfile','-EncodedCommand',$encoded) -Verb RunAs -Wait -PassThru
                if ($worker.ExitCode -ne 0) { throw 'The handle operation did not complete successfully. Roblox will not be launched automatically.' }
    }
    # Arrange only the Roblox Player windows in this Windows session.
    # Use monitor work area rather than full screen so the taskbar stays clear.
    function Arrange-GameWindows([int[]]$orderedIds) {
        try {
            $players = @(Get-GamePlayers | Where-Object { $_.MainWindowHandle -ne 0 })
            $targets = @()
            foreach ($gameId in $orderedIds) {
                $p = @($players | Where-Object { $_.Id -eq $gameId })
                if ($p.Count -eq 1) { $targets += $p[0] }
            }
            if ($targets.Count -lt 2) { Note 'Need at least two Roblox game windows to arrange.' 'Yellow'; return }
            if (-not ('RobloxGameLayout' -as [type])) {
                Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Threading;
public static class RobloxGameLayout {
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)]
    private struct MonitorInfo { public int Size; public Rect Monitor, Work; public uint Flags; }
    [StructLayout(LayoutKind.Sequential)]
    private struct Point { public int X, Y; }
    [DllImport("user32.dll")] private static extern IntPtr MonitorFromPoint(Point p, uint flags);
    [DllImport("user32.dll", CharSet=CharSet.Auto)] private static extern bool GetMonitorInfo(IntPtr m, ref MonitorInfo info);
    [DllImport("user32.dll")] private static extern bool IsWindow(IntPtr h);
    [DllImport("user32.dll")] private static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] private static extern bool IsZoomed(IntPtr h);
    [DllImport("user32.dll")] private static extern bool ShowWindowAsync(IntPtr h, int cmd);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", SetLastError=true)] private static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hgt, uint flags);
    [DllImport("user32.dll")] private static extern bool GetWindowRect(IntPtr h, out Rect rect);
    [DllImport("user32.dll")] private static extern IntPtr SetThreadDpiAwarenessContext(IntPtr ctx);
    private static IntPtr EnterDpi() { try { return SetThreadDpiAwarenessContext(new IntPtr(-4)); } catch { return IntPtr.Zero; } }
    private static void LeaveDpi(IntPtr old) { if (old != IntPtr.Zero) SetThreadDpiAwarenessContext(old); }
    private static bool Owns(IntPtr h, uint expected) { uint p; return IsWindow(h) && GetWindowThreadProcessId(h, out p) != 0 && p == expected; }
    public static Rect WorkArea() {
        IntPtr old = EnterDpi();
        try {
            IntPtr m = MonitorFromPoint(new Point { X=0, Y=0 }, 1);
            MonitorInfo info = new MonitorInfo(); info.Size=Marshal.SizeOf(typeof(MonitorInfo));
            if (m == IntPtr.Zero || !GetMonitorInfo(m, ref info)) throw new InvalidOperationException("Cannot read primary monitor work area.");
            return info.Work;
        } finally { LeaveDpi(old); }
    }
    public static bool Place(long handle, uint expectedPid, int x, int y, int w, int hgt) {
        IntPtr old = EnterDpi();
        try {
            IntPtr h = new IntPtr(handle);
            if (!Owns(h, expectedPid)) return false;
            if (IsIconic(h) || IsZoomed(h)) {
                ShowWindowAsync(h, 9);
                for (int i=0; i<20 && (IsIconic(h) || IsZoomed(h)); i++) Thread.Sleep(50);
            }
            if (!Owns(h, expectedPid) || IsIconic(h) || IsZoomed(h)) return false;
            // NOZORDER | NOACTIVATE | ASYNCWINDOWPOS: avoid stealing focus.
            if (!SetWindowPos(h, IntPtr.Zero, x, y, w, hgt, 0x4014)) return false;
            for (int i=0; i<20; i++) {
                Thread.Sleep(75);
                Rect r;
                if (!Owns(h, expectedPid)) return false;
                if (GetWindowRect(h, out r) && Math.Abs(r.Left-x)<=12 && Math.Abs(r.Top-y)<=12 && Math.Abs(r.Right-(x+w))<=12 && Math.Abs(r.Bottom-(y+hgt))<=12) return true;
            }
            return false;
        } finally { LeaveDpi(old); }
    }
}
'@
            }
            $area = [RobloxGameLayout]::WorkArea()
            $width = $area.Right - $area.Left; $height = $area.Bottom - $area.Top
            $n = $targets.Count
            $cols = [int][Math]::Ceiling([Math]::Sqrt($n))
            $rows = [int][Math]::Ceiling($n / [double]$cols)
            $arranged = 0
            for ($i=0; $i -lt $n; $i++) {
                $row = [int][Math]::Floor($i / [double]$cols)
                $col = $i % $cols
                $rowCols = [Math]::Min($cols, $n - $row * $cols)
                $x = $area.Left + [int][Math]::Floor($col * $width / [double]$rowCols)
                $right = $area.Left + [int][Math]::Floor(($col+1) * $width / [double]$rowCols)
                $y = $area.Top + [int][Math]::Floor($row * $height / [double]$rows)
                $bottom = $area.Top + [int][Math]::Floor(($row+1) * $height / [double]$rows)
                $p = $targets[$i]; $p.Refresh()
                if ([RobloxGameLayout]::Place($p.MainWindowHandle.ToInt64(), [uint32]$p.Id, $x, $y, ($right-$x), ($bottom-$y))) { $arranged++ }
                else { Note ('Layout not verified for Roblox PID '+$p.Id+'. Try windowed mode or option 7 again.') 'Yellow' }
            }
            if ($arranged -eq $n) { Note ('[OK] Arranged '+$n+' Roblox windows on the primary monitor.') 'Green' }
            else { Note ('Arranged '+$arranged+' of '+$n+' Roblox windows. Some clients may enforce minimum dimensions.') 'Yellow' }
        } catch { Note ('Window arrangement failed: '+$_.Exception.Message) 'Yellow' }
    }
    # Keep the shared private server separate from each saved public game.
    # Store the invite with Windows DPAPI (current Windows user), not in the log.
    $privatePath = Join-Path $profileRoot 'private-server-v16.dat'
    function Get-PrivateServerUrl([string]$value) {
        if ([string]::IsNullOrWhiteSpace($value)) { return }
        $value = $value.Trim()
        if ($value.Length -gt 2048) { return }
        if ($value -match '^https://(?:www\.)?roblox\.com/share\?(?:code=([A-Za-z0-9_-]{1,256})&type=Server|type=Server&code=([A-Za-z0-9_-]{1,256}))$') {
            $code = if ($Matches[1]) { $Matches[1] } else { $Matches[2] }
            return ('https://www.roblox.com/share?code='+$code+'&type=Server')
        }
        if ($value -match '^https://(?:www\.)?roblox\.com/games/([1-9][0-9]{0,19})(?:/[A-Za-z0-9_.%~-]*)?/?\?privateServerLinkCode=([A-Za-z0-9_-]{1,256})$') {
            return ('https://www.roblox.com/games/'+$Matches[1]+'?privateServerLinkCode='+$Matches[2])
        }
    }
    function Read-PrivateServer {
        if (-not (Test-Path -LiteralPath $privatePath -PathType Leaf)) { return }
        $secret=$null; $ptr=[IntPtr]::Zero
        try {
            $secret=ConvertTo-SecureString -String ([IO.File]::ReadAllText($privatePath).Trim()) -ErrorAction Stop
            $ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
            Get-PrivateServerUrl ([Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr))
        } catch { Write-Host 'Saved private link cannot be read. Use option 8 to replace it.' -ForegroundColor Yellow }
        finally { if ($ptr -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }; if ($secret) { $secret.Dispose() } }
    }
    function Save-PrivateServer {
        Write-Host 'Copy the private server invitation from Roblox (Servers > Configure).'
        Write-Host 'Paste the entire link here. It is saved for this Windows user only.'
        while ($true) {
            $value=(Read-Host 'Private server link (Enter to cancel)').Trim()
            if (-not $value) { return }
            $url=Get-PrivateServerUrl $value
            if (-not $url) { Write-Host 'Not a supported Roblox private server link. Copy the official server invite, not a public game URL.' -ForegroundColor Yellow; continue }
            $secret=ConvertTo-SecureString -String $url -AsPlainText -Force
            try {
                $encrypted=ConvertFrom-SecureString -SecureString $secret
                $temp=$privatePath+'.tmp'
                [IO.File]::WriteAllText($temp,$encrypted)
                if (Test-Path -LiteralPath $privatePath) { [IO.File]::Replace($temp,$privatePath,$null) }
                else { [IO.File]::Move($temp,$privatePath) }
            } finally { $secret.Dispose() }
            Note '[OK] Private server invitation saved.' 'Green'
            return $url
        }
    }
    function Start-PrivateServerGame($window,[string]$profile,[string]$label,[int[]]$existingIds,[string]$privateUrl) {
        # Invite pages can launch Roblox themselves. Never click the public Play button
        # or fall back to a public game when a private invitation fails.
        if (-not (Test-CdpOwner $window $profile $window.Port)) { throw 'Could not verify the dedicated Edge browser for the private invitation.' }
        $socket=$null
        try {
            $targets=Invoke-RestMethod -Uri "http://127.0.0.1:$($window.Port)/json/list" -TimeoutSec 2
            $pages=@($targets | Where-Object { $_.type -eq 'page' -and $_.id -eq $window.TargetId })
            if ($pages.Count -ne 1) { throw 'Private invite tab not found.' }
            $address=[uri]$pages[0].webSocketDebuggerUrl
            if ($address.Scheme -ne 'ws' -or $address.Host -ne '127.0.0.1' -or $address.Port -ne $window.Port -or $address.AbsolutePath -ne ('/devtools/page/'+$window.TargetId)) { throw 'Unexpected browser connection.' }
            $socket=[System.Net.WebSockets.ClientWebSocket]::new()
            $cts=[System.Threading.CancellationTokenSource]::new(2500)
            try { $socket.ConnectAsync($address,$cts.Token).GetAwaiter().GetResult() | Out-Null } finally { $cts.Dispose() }
            $null=Invoke-CdpCommand $socket 'Page.navigate' @{url=$privateUrl} 1
        } catch { throw 'Could not open the private server invitation. Check the saved link and retry.' }
        finally { if ($socket) { $socket.Dispose() } }
        Restore-TrackedProfile $window $profile
        Note ('Opening private server invitation for '+$label+'.')
        Write-Host 'Approve Open Roblox or a private-server Join prompt in Edge if needed.' -ForegroundColor Yellow
        Write-Host 'If the invite is invalid, expired, or denied, do not click ordinary public Play.' -ForegroundColor Yellow
        $begin=Get-Date; $deadline=$begin.AddSeconds(75); $nextUpdate=$begin.AddSeconds(10)
        do {
            $players=@(Get-GamePlayers | Where-Object { $existingIds -notcontains $_.Id -and $_.MainWindowHandle -ne 0 })
            if ($players.Count -eq 1) {
                $newId=$players[0].Id
                Start-Sleep -Seconds 4
                if (@(Get-GamePlayers | Where-Object { $_.Id -eq $newId -and $_.MainWindowHandle -ne 0 }).Count -eq 1) { return $true }
            }
            if ((Get-Date) -ge $nextUpdate) {
                Write-Host ('Waiting for Roblox window... {0}s / 75s' -f [int]((Get-Date)-$begin).TotalSeconds)
                $nextUpdate=(Get-Date).AddSeconds(10)
            }
            Start-Sleep -Milliseconds 400
        } while ((Get-Date) -lt $deadline)
        Note 'No new Roblox window detected. Check the private invitation and account permissions.' 'Yellow'
        return $false
    }
    function Launch-Selected($selected,[string]$privateUrl = '',[string]$publicOverride = '') {
        if ($publicOverride -and ($privateUrl -or $publicOverride -notmatch '^[1-9][0-9]{0,19}$')) { throw 'Invalid or conflicting public game selection.' }
        if ($selected.Count -eq 0) { return }
        if (@(Get-ExistingRobloxClients).Count -gt 0) {
            if ((Read-Host 'Starting a new batch will close current Roblox games. Continue? (Y/N)') -ne 'Y') { return }
            Clear-ExistingRobloxClients
        }
        foreach ($a in $selected) {
            $profile = Account-Path $a
            if (-not (Test-Path -LiteralPath $profile -PathType Container)) { $a.NameChecked = $false }
            $needsGame = (-not $privateUrl -and -not $publicOverride -and -not $a.PlaceId)
            if ($needsGame -or -not $a.NameChecked) {
                if (-not (Configure-Account $a (-not $a.NameChecked) $needsGame)) { return }
                Save-Accounts
            }
            if (-not $privateUrl -and -not $publicOverride -and -not $a.PlaceId) { throw ('No saved game: ' + (Account-Label $a)) }
        }
        if (@(Get-ExistingRobloxClients).Count -gt 0) { Clear-ExistingRobloxClients }
        $started=@()
        for ($i=0; $i -lt $selected.Count; $i++) {
            $a=$selected[$i]; $profile=Account-Path $a; $placeId=if($publicOverride){$publicOverride}else{[string]$a.PlaceId}
            $window=$null
            try {
                $existingIds=@(Get-GamePlayers | ForEach-Object {$_.Id})
                if (@($started | Where-Object { $existingIds -notcontains $_ }).Count -gt 0) { throw 'A previously launched client exited.' }
                if ($existingIds.Count -gt 0) { Prepare-NextClient }
                $destination=if($privateUrl){'Private server'}else{'Game '+$placeId}
                Write-Host ('  [{0}/{1}] {2} | {3}' -f ($i+1),$selected.Count,(Account-Label $a),$destination) -ForegroundColor Cyan
                if ($privateUrl) {
                    # Create a blank tracked tab, clear stale tabs, then navigate the invite once.
                    $window=Open-TrackedProfile $profile 'about:blank' $true
                    $launched=Start-PrivateServerGame $window $profile (Account-Label $a) $existingIds $privateUrl
                } else {
                    $window=Open-TrackedProfile $profile ('https://www.roblox.com/games/'+$placeId) $true
                    $launched=Start-AccountGame $window $profile (Account-Label $a) $existingIds
                }
                if (-not $launched) { throw 'New game window not detected; remaining launches stopped.' }
                $now=@(Get-GamePlayers | Where-Object {$_.MainWindowHandle -ne 0} | ForEach-Object {$_.Id})
                if (@($started | Where-Object {$now -notcontains $_}).Count -gt 0) { throw 'A previous client is no longer running.' }
                $newIds=@($now | Where-Object {$existingIds -notcontains $_})
                if ($newIds.Count -ne 1) { throw 'Could not uniquely identify the newly launched Roblox client.' }
                $started += $newIds[0]
                Close-TrackedProfile $window $profile
            } catch {
                if ($window) { Restore-TrackedProfile $window $profile }
                throw
            }
        }
        if ($started.Count -ge 2 -and $env:ROBLOX_NO_ARRANGE -ne '1') { Arrange-GameWindows $started }
        Note ('Launch finished: ' + $started.Count + ' new Roblox windows detected.') 'Green'
        Write-Host 'Window detection does not prove that each game server finished loading.'
        if ($privateUrl) { Write-Host 'Check the in-game player list to confirm all accounts joined the intended private server.' -ForegroundColor Yellow }
    }
    try { $Host.UI.RawUI.WindowTitle='Roblox Multi-Account Launcher | Easy Setup' } catch { }
    $closeExisting=$true
    if ($env:ROBLOX_LAUNCHER_MODE -ne 'play' -and @(Get-ExistingRobloxClients).Count -gt 0) {
        Write-Host 'Roblox games are already running.' -ForegroundColor Yellow
        if ((Read-Host 'Close them now? Y = close, N = keep them running') -ne 'Y') { $closeExisting=$false }
    }
    if ($closeExisting -and $env:ROBLOX_LAUNCHER_MODE -ne 'play') { Clear-ExistingRobloxClients; Start-Sleep -Milliseconds 700 }
    if ($env:ROBLOX_LAUNCHER_MODE -eq 'play') {
        # Started from the control panel: launch the ticked accounts, then return to the panel.
        try {
            $picked=@()
            if($env:ROBLOX_PLAY_PROFILES){
                foreach($key in ($env:ROBLOX_PLAY_PROFILES -split ',')){
                    if($key -notmatch '^(Main|Alternate|Account-[a-f0-9]{32})$'){throw 'Invalid account selection.'}
                    $found=@($script:accounts|Where-Object {$_.Profile -eq $key})
                    if($found.Count -ne 1){throw 'Account list changed. Reload the control panel account list.'}
                    if($picked.Profile -notcontains $key){$picked+=@($found[0])}
                }
            }else{$picked=@($env:ROBLOX_PLAY -split ',' | ForEach-Object { $script:accounts[[int]$_] })}
            if(!$picked.Count){throw 'No accounts selected.'}
            $url=''
            if ($env:ROBLOX_PLAY_PRIVATE -eq '1') {
                $url=if ($env:ROBLOX_PLAY_PRIVATE_URL) { Get-PrivateServerUrl $env:ROBLOX_PLAY_PRIVATE_URL } else { Read-PrivateServer }
                if (-not $url) { throw 'No saved private server link. Add one with menu option 8.' }
            }
            $publicOverride=[string]$env:ROBLOX_PLAY_PLACE_ID
            if($publicOverride -and ($publicOverride -notmatch '^[1-9][0-9]{0,19}$' -or $url)){throw 'Invalid or conflicting public game selection.'}
            Launch-Selected $picked $url $publicOverride
        } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }
        exit 0
    }
    while ($true) {
        Clear-Host
        Write-Host '  ======================================================' -ForegroundColor DarkCyan
        Write-Host '    ROBLOX / MULTI-ACCOUNT LAUNCHER | V23 PANEL BACKEND' -ForegroundColor Cyan
        Write-Host '    Browser: Microsoft Edge (maximized, dedicated profiles)' -ForegroundColor Cyan
        Write-Host ('    Saved accounts: {0} | Running players: {1}' -f $script:accounts.Count,@(Get-GamePlayers).Count)
        Show-TimerStatus
        Write-Host '  ======================================================' -ForegroundColor DarkCyan
        Show-Accounts
        Write-Host ''
        Write-Host '  Existing Roblox games close after confirmation at startup and before a new batch.' -ForegroundColor DarkGray
        if ($script:accounts.Count -eq 0) { Write-Host '  FIRST TIME? Choose 2, log in, then copy the game link. Repeat for another account.' -ForegroundColor Yellow }
        Write-Host '  [1] Play saved accounts' -ForegroundColor Cyan
        Write-Host '  [2] Add an account (start here if new)'
        Write-Host '  [3] Refresh login / detect account name'
        Write-Host '  [4] Change saved game for an account'
        Write-Host '  [5] Help / troubleshooting'
        Write-Host '  [6] Remove account from list (keeps browser data)'
        Write-Host '  [7] Arrange running Roblox windows'
        Write-Host '  [8] Play together in a private server' -ForegroundColor Cyan
        if (Test-Path -LiteralPath $privatePath) { Write-Host '      Private invite saved (hidden)' -ForegroundColor DarkGray }
        Write-Host '  [9] PC shutdown timer' -ForegroundColor Cyan
        Write-Host '  [10] Optional menu-toggle timer (Esc)' -ForegroundColor Cyan
        Write-Host '  [0] Exit'
        Write-Host '  [Enter] Refresh timer status' -ForegroundColor DarkGray
        $choice=(Read-Host '  Select option').Trim()
        if ($choice -eq '0') { break }
        if ($choice -eq '') { continue }
        try {
            switch ($choice) {
                '1' { $selected=@(Select-Accounts $true); if ($selected.Count) { Launch-Selected $selected } }
                '2' {
                    $a=New-Account ('Account-'+[guid]::NewGuid().ToString('N')) 'New account' ''
                    if (Configure-Account $a $true $true) { $script:accounts += $a; Save-Accounts; Note 'Account saved.' 'Green' }
                }
                '3' { $a=Select-Accounts $false; if ($a -and (Configure-Account $a $true $false)) { Save-Accounts } }
                '4' { $a=Select-Accounts $false; if ($a -and (Configure-Account $a $false $true)) { Save-Accounts } }
                '5' {
                    Write-Host 'Choose A for all accounts, or a list such as 1,3.'
                    Write-Host 'Existing account names and game IDs are imported once. Edge requires fresh logins; original Brave data is retained.'
                    Write-Host 'Display names are cached; refresh via option 3 if changed.'
                    Write-Host 'Option 1 plays each saved public game. Option 8 joins one private server with selected accounts.'
                    Write-Host 'Private invitations are saved locally with Windows user encryption; do not share them or browser profiles.'
                    Write-Host 'No fixed account count; PC resources and Roblox compatibility determine the practical limit.'
                    Write-Host 'Existing Roblox Player and PlayerLauncher processes in this Windows session are closed after confirmation at startup and before a new batch.'
                    Write-Host 'Active games disconnect; stubborn background players are force-stopped. Roblox Studio and browsers are not targeted by startup cleanup.'
                    Write-Host 'Old dedicated Edge profile windows are closed before reuse. Ordinary Edge and Brave windows are not targeted.'
                    Write-Host 'All old tabs in dedicated Edge profiles are cleared; do not use these profiles for ordinary browsing.'
                    Write-Host 'Dedicated Edge windows open maximized and close after launch; ordinary browser windows are not resized.'
                    Write-Host 'If Auto Play fails, click Play manually; the script waits for a new game window.'
                    Write-Host 'Forced handle closure can cause instability; concurrent sessions are unofficial.'
                    Write-Host 'Two launched games are arranged left/right; three or more use a grid. Option 7 rearranges windows while this launcher remains open.'
                    Write-Host 'Option 9 schedules or cancels a one-time Windows shutdown. Use Roblox Tool.bat /timer to change it without closing running games.'
                    Write-Host 'Option 10 starts, changes or stops the optional Esc timer in this menu. The worker is hidden and stops when Roblox closes; an idle reset is not guaranteed.'
                    Write-Host ('Log: '+$logPath)
                }
                '6' {
                    $a=Select-Accounts $false
                    if ($a -and (Read-Host ('Remove '+(Account-Label $a)+' from list? Type YES')) -ceq 'YES') {
                        $script:accounts=@($script:accounts | Where-Object {$_.Profile -ne $a.Profile}); Save-Accounts
                        Note 'Removed from list; browser profile files retained.' 'Green'
                    }
                }
                '7' { $runningIds = @(Get-GamePlayers | Where-Object { $_.MainWindowHandle -ne 0 } | Sort-Object Id | ForEach-Object { $_.Id }); Arrange-GameWindows $runningIds }
                '8' {
                    $invite=Read-PrivateServer
                    Write-Host 'PRIVATE SERVER | All selected accounts use one invite' -ForegroundColor Cyan
                    if ($invite) { Write-Host '  [1] Play using saved private server' }
                    Write-Host '  [2] Add / replace private server link'
                    if ($invite -or (Test-Path -LiteralPath $privatePath)) { Write-Host '  [3] Forget saved private server link' }
                    Write-Host '  [0] Back'
                    $privateChoice=(Read-Host 'Choose').Trim()
                    if ($privateChoice -eq '3') {
                        if ((Read-Host 'Forget the saved invite? (Y/N)') -eq 'Y') { Remove-Item -LiteralPath $privatePath -Force -ErrorAction SilentlyContinue; Note 'Saved invitation removed.' 'Green' }
                    } elseif ($privateChoice -eq '2' -or ($privateChoice -eq '1' -and $invite)) {
                        if ($privateChoice -eq '2') { $invite=Save-PrivateServer }
                        if ($invite) {
                            Write-Host 'Choose the accounts to join. The server must allow each account.'
                            $selected=@(Select-Accounts $true)
                            if ($selected.Count) { Launch-Selected $selected $invite }
                        }
                    }
                }
                '9' { Show-ShutdownMenu }
                '10' { Show-MenuToggleMenu }
                default { Write-Host 'Invalid option.' -ForegroundColor Yellow }
            }
        } catch { Note ('ERROR: '+$_.Exception.Message+' (PowerShell line '+$_.InvocationInfo.ScriptLineNumber+')') 'Red' }
        if ($choice -ne '10') { Read-Host 'Press Enter to return to menu' | Out-Null }
    }
    exit 0
} catch {
    $message = 'STARTUP ERROR: '+$_.Exception.Message+' (PowerShell line '+$_.InvocationInfo.ScriptLineNumber+')'
    if (Get-Command Note -ErrorAction SilentlyContinue) { Note $message 'Red'; Write-Host ('Log: '+$logPath) }
    else { Write-Host $message -ForegroundColor Red }
    exit 1
}
