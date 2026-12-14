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
Add-Type -ErrorAction Stop -ErrorVariable +startupCompileErrors -ReferencedAssemblies System.Drawing,System.Windows.Forms -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Text; using SWF=System.Windows.Forms;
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
 // Standard Win32 mouse input. No device emulation or game-specific hooks.
 [StructLayout(LayoutKind.Sequential)] struct MouseInput {
  public int dx,dy; public uint mouseData,dwFlags,time; public UIntPtr dwExtraInfo;
 }
 [StructLayout(LayoutKind.Sequential)] struct MouseInputPacket {
  public uint type; public MouseInput mouse;
 }
 [DllImport("user32.dll",SetLastError=true)] static extern uint SendInput(uint n,MouseInputPacket[] inputs,int size);
 public static void MovePointer(int x,int y){
  Rectangle v=System.Windows.Forms.SystemInformation.VirtualScreen;
  if(!v.Contains(x,y)) throw new ArgumentOutOfRangeException("point","Point is outside the virtual desktop.");
  int nx=(int)(((2L*((long)x-v.Left)+1)*65536L)/(2L*v.Width));
  int ny=(int)(((2L*((long)y-v.Top)+1)*65536L)/(2L*v.Height));
  MouseInputPacket packet=new MouseInputPacket{type=0,mouse=new MouseInput{dx=nx,dy=ny,dwFlags=0x0001|0x4000|0x8000}};
  if(SendInput(1,new MouseInputPacket[]{packet},Marshal.SizeOf(typeof(MouseInputPacket)))!=1)
   throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error(),"Windows did not accept the mouse movement event.");
 }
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
public sealed class ClickMarker : System.Windows.Forms.Form {
 readonly int number;
 public ClickMarker(int n,int x,int y) {
  number=n; FormBorderStyle=System.Windows.Forms.FormBorderStyle.None;
  StartPosition=System.Windows.Forms.FormStartPosition.Manual; ShowInTaskbar=false;
  TopMost=true; AutoScaleMode=System.Windows.Forms.AutoScaleMode.None;
  ClientSize=new Size(44,44); Location=new Point(x-22,y-22);
  BackColor=Color.Magenta; TransparencyKey=Color.Magenta;
  Opacity=0.85; DoubleBuffered=true;
 }
 protected override bool ShowWithoutActivation { get { return true; } }
 protected override System.Windows.Forms.CreateParams CreateParams {
  get { var p=base.CreateParams; p.ExStyle |= 0x00000020 | 0x00080000 | 0x08000000 | 0x00000080; return p; }
 }
 protected override void WndProc(ref System.Windows.Forms.Message m) {
  if(m.Msg==0x84){m.Result=new IntPtr(-1);return;}
  if(m.Msg==0x21){m.Result=new IntPtr(3);return;}
  base.WndProc(ref m);
 }
 protected override void OnPaint(System.Windows.Forms.PaintEventArgs e) {
  base.OnPaint(e); var g=e.Graphics; g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
  using(var p=new Pen(Color.Red,3)) g.DrawEllipse(p,3,3,37,37);
  using(var p=new Pen(Color.White,1)) {g.DrawLine(p,19,22,25,22);g.DrawLine(p,22,19,22,25);}
  using(var font=new Font("Segoe UI",10,FontStyle.Bold,GraphicsUnit.Pixel))
  using(var sf=new StringFormat(){Alignment=StringAlignment.Center,LineAlignment=StringAlignment.Center}) {
   g.FillRectangle(Brushes.DarkRed,10,4,24,13);g.DrawString(number.ToString(),font,Brushes.White,new RectangleF(10,4,24,13),sf);
  }
 }
}
public sealed class MacroRow : IDisposable {
 public string Line, Caption;
 readonly string path; readonly bool mark; readonly int x,y;
 const int CacheLimit=128;
 sealed class Entry { public Bitmap Image; public LinkedListNode<string> Node; }
 static readonly Dictionary<string,Entry> cache=new Dictionary<string,Entry>();
 static readonly LinkedList<string> recent=new LinkedList<string>();
 public MacroRow(string line,string caption,string path,bool mark,int x,int y){
  Line=line; Caption=caption; this.path=path; this.mark=mark; this.x=x; this.y=y;
 }
 public Image Thumb { get {
  if(String.IsNullOrEmpty(path))return null;
  string key=path+"|"+mark+"|"+x+"|"+y; Entry ready;
  if(cache.TryGetValue(key,out ready)){recent.Remove(ready.Node);recent.AddFirst(ready.Node);return ready.Image;}
  Bitmap b=null;
  try{using(var i=Image.FromFile(path)){
   b=new Bitmap(72,44); using(var g=Graphics.FromImage(b)){
    g.Clear(Color.FromArgb(70,74,86));
    float k=Math.Min(70f/i.Width,42f/i.Height), w=i.Width*k, h=i.Height*k, left=(72-w)/2, top=(44-h)/2;
    g.DrawImage(i,left,top,w,h);
    if(mark){
     var v=System.Windows.Forms.SystemInformation.VirtualScreen;
     float cx=left+Math.Min(48,x-v.Left)*k, cy=top+Math.Min(32,y-v.Top)*k;
     g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
     using(var halo=new Pen(Color.White,4))g.DrawEllipse(halo,cx-6,cy-6,12,12);
     using(var red=new Pen(Color.Red,2)){g.DrawEllipse(red,cx-6,cy-6,12,12);g.FillEllipse(Brushes.Red,cx-1.5f,cy-1.5f,3,3);}
    }
   }
   while(cache.Count>=CacheLimit){var old=recent.Last;var victim=cache[old.Value];cache.Remove(old.Value);recent.RemoveLast();victim.Image.Dispose();}
   var entry=new Entry{Image=b,Node=recent.AddFirst(key)};cache.Add(key,entry);b=null;return entry.Image;
  }}catch{return null;}finally{if(b!=null)b.Dispose();}
 }}
 public static void ClearCache(){foreach(var e in cache.Values)e.Image.Dispose();cache.Clear();recent.Clear();}
 public override string ToString(){return Caption;}
 public void Dispose(){}
}
// Fully self-painted, double-buffered list: rows are never erased on screen, so dragging cannot flicker.
public sealed class MacroList : SWF.Control {
 public readonly List<object> Items=new List<object>();
 readonly List<object> chosen=new List<object>();
 readonly Dictionary<object,float> shown=new Dictionary<object,float>();
 readonly SWF.Timer frame=new SWF.Timer();
 readonly System.Diagnostics.Stopwatch clock=new System.Diagnostics.Stopwatch();
 public int ItemHeight=48;
 public SWF.SelectionMode SelectionMode=SWF.SelectionMode.One;
 public event EventHandler Reordered;
 float scroll, wanted; int anchor, caret, collapse=-1, gap; Point press, mouse; float grab; object lead;
 bool armed, dragging, barDrag, updating; float barGrab;
 public bool Dragging {get{return dragging;}}
 public MacroList(){
  SetStyle(SWF.ControlStyles.UserPaint|SWF.ControlStyles.AllPaintingInWmPaint|SWF.ControlStyles.OptimizedDoubleBuffer|SWF.ControlStyles.ResizeRedraw|SWF.ControlStyles.Selectable,true);
  TabStop=true;BackColor=Color.FromArgb(33,36,43);ForeColor=Color.FromArgb(233,235,239);
  frame.Interval=15;frame.Tick+=Step;
 }
 bool Multi {get{return SelectionMode==SWF.SelectionMode.MultiExtended;}}
 public void BeginUpdate(){updating=true;}
 public void EndUpdate(){updating=false;scroll=wanted=Limit(wanted);Invalidate();}
 public bool GetSelected(int i){return chosen.Contains(Items[i]);}
 public void SetSelected(int i,bool on){if(on){if(!chosen.Contains(Items[i]))chosen.Add(Items[i]);}else chosen.Remove(Items[i]);Invalidate();}
 public int[] SelectedIndices {get{var l=new List<int>();for(int i=0;i<Items.Count;i++)if(chosen.Contains(Items[i]))l.Add(i);return l.ToArray();}}
 public int SelectedIndex {
  get{var s=SelectedIndices;return s.Length>0?s[0]:-1;}
  set{chosen.Clear();if(value>=0&&value<Items.Count){chosen.Add(Items[value]);anchor=caret=value;Reveal(value);}Invalidate();}
 }
 public int TopIndex {get{return (int)(wanted/ItemHeight);}set{scroll=wanted=Limit(value*ItemHeight);Invalidate();}}
 public void SelectAll(){if(!Multi)return;Only(0,Items.Count-1);}
 void Only(int a,int b){chosen.Clear();for(int i=Math.Max(0,Math.Min(a,b));i<=Math.Min(Items.Count-1,Math.Max(a,b));i++)chosen.Add(Items[i]);Invalidate();}
 float Limit(float v){int rows=dragging?Items.Count-chosen.Count+1:Items.Count;return Math.Max(0,Math.Min(v,Math.Max(0,rows*ItemHeight-ClientSize.Height)));}
 void Reveal(int i){float top=i*ItemHeight;if(top<wanted)wanted=Limit(top);else if(top+ItemHeight>wanted+ClientSize.Height)wanted=Limit(top+ItemHeight-ClientSize.Height);if(!IsHandleCreated)scroll=wanted;else Animate();}
 void Animate(){if(!frame.Enabled){clock.Reset();clock.Start();frame.Start();}}
 List<object> Others(){var l=new List<object>();foreach(var o in Items)if(!chosen.Contains(o))l.Add(o);return l;}
 // Every moving thing eases toward its target once per frame, then the timer stops.
 void Step(object sender,EventArgs args){
  float seconds=Math.Min(0.05f,(float)clock.Elapsed.TotalSeconds);clock.Reset();clock.Start();
  float ease=1-(float)Math.Exp(-seconds*22);bool busy=false;
  if(dragging){
   int depth=mouse.Y<36?mouse.Y-36:mouse.Y>ClientSize.Height-36?mouse.Y-(ClientSize.Height-36):0;
   if(depth!=0){
    float near=Math.Min(36,Math.Abs(depth))/36f, far=Math.Min(80,Math.Max(0,Math.Abs(depth)-36))/80f;
    wanted=scroll=Limit(scroll+Math.Sign(depth)*(50+190*near+360*far)*seconds);
   }
   Aim();busy=true;
  }
  if(Math.Abs(wanted-scroll)>0.5f){scroll+=(wanted-scroll)*ease;busy=true;}else scroll=wanted;
  var keys=new List<object>(shown.Keys);
  foreach(var o in keys){float at=shown[o]*(1-ease);if(Math.Abs(at)<0.5f)shown.Remove(o);else{shown[o]=at;busy=true;}}
  Invalidate();Update();if(!busy)frame.Stop();
 }
 int RowAt(int y){int i=(int)((y+scroll)/ItemHeight);return y>=0&&i>=0&&i<Items.Count?i:-1;}
 bool HasBar {get{return Items.Count*ItemHeight>ClientSize.Height;}}
 Rectangle Thumb(){float all=Items.Count*ItemHeight;int h=Math.Max(28,(int)(ClientSize.Height*ClientSize.Height/all));int y=(int)((ClientSize.Height-h)*scroll/Math.Max(1,all-ClientSize.Height));return new Rectangle(ClientSize.Width-10,y,8,h);}
 protected override void OnMouseDown(SWF.MouseEventArgs e){
  base.OnMouseDown(e);Focus();if(e.Button!=SWF.MouseButtons.Left)return;Cancel();
  if(HasBar&&e.X>=ClientSize.Width-12){var t=Thumb();barDrag=true;barGrab=t.Contains(e.Location)?e.Y-t.Y:t.Height/2f;Bar(e.Y);return;}
  int i=RowAt(e.Y);if(i<0){chosen.Clear();Invalidate();return;}
  var k=SWF.Control.ModifierKeys;
  if(Multi&&(k&SWF.Keys.Control)!=0){SetSelected(i,!GetSelected(i));anchor=caret=i;return;}
  if(Multi&&(k&SWF.Keys.Shift)!=0){Only(Math.Min(anchor,Items.Count-1),i);caret=i;}
  else{anchor=caret=i;if(!GetSelected(i))Only(i,i);else if(chosen.Count>1)collapse=i;}
  if(e.Clicks>1){Only(i,i);collapse=-1;return;}
  armed=true;press=mouse=e.Location;lead=Items[i];grab=e.Y+scroll-i*ItemHeight;
 }
 void Bar(int y){var t=Thumb();float all=Items.Count*ItemHeight;wanted=scroll=Limit((y-barGrab)*(all-ClientSize.Height)/Math.Max(1,ClientSize.Height-t.Height));Invalidate();}
 protected override void OnMouseMove(SWF.MouseEventArgs e){
  base.OnMouseMove(e);if(barDrag){Bar(e.Y);return;}
  if(!armed||e.Button!=SWF.MouseButtons.Left)return;mouse=e.Location;
  if(!dragging){if(Math.Abs(e.Y-press.Y)<5&&Math.Abs(e.X-press.X)<5)return;Lift();}
  Aim();Animate();Invalidate();
 }
 // Rows stay where they are on screen at the moment of lifting, then glide to their new places.
 void Lift(){
  int before=0;for(int i=0;i<Items.Count&&Items[i]!=lead;i++)if(!chosen.Contains(Items[i]))before++;
  shown.Clear();int k=0;
  for(int i=0;i<Items.Count;i++){if(chosen.Contains(Items[i]))continue;float from=i*ItemHeight,to=(k+(k>=before?1:0))*ItemHeight;if(from!=to)shown[Items[i]]=from-to;k++;}
  dragging=true;collapse=-1;gap=before;Cursor=SWF.Cursors.SizeNS;Animate();
 }
 void Aim(){
  int count=Items.Count-chosen.Count;
  int next=Math.Max(0,Math.Min(count,(int)Math.Floor((mouse.Y+scroll-grab+ItemHeight/2f)/ItemHeight)));
  if(next==gap)return;var rest=Others();
  for(int k=0;k<rest.Count;k++){
   int was=k+(k>=gap?1:0),now=k+(k>=next?1:0);if(was==now)continue;
   float offset;shown.TryGetValue(rest[k],out offset);shown[rest[k]]=offset+(was-now)*ItemHeight;
  }
  gap=next;
 }
 protected override void OnMouseUp(SWF.MouseEventArgs e){
  barDrag=false;
  if(dragging)Drop();else if(collapse>=0&&collapse<Items.Count)Only(collapse,collapse);
  armed=false;collapse=-1;base.OnMouseUp(e);
 }
 void Drop(){
  var before=new List<object>(Items);var rest=Others();var moving=new List<object>();foreach(var o in Items)if(chosen.Contains(o))moving.Add(o);
  float ghost=mouse.Y+scroll-grab;int lift=moving.IndexOf(lead);
  rest.InsertRange(Math.Min(gap,rest.Count),moving);
  // Rows below the gap move from "one row of space" to "as many rows as were dropped".
  for(int i=0;i<rest.Count;i++){
   var o=rest[i];float offset;shown.TryGetValue(o,out offset);
   if(chosen.Contains(o))offset=ghost+(moving.IndexOf(o)-lift)*ItemHeight-i*ItemHeight;
   else if(i>=gap+moving.Count)offset+=(1-moving.Count)*ItemHeight;
   if(Math.Abs(offset)>0.5f)shown[o]=Math.Max(-ClientSize.Height,Math.Min(ClientSize.Height,offset));else shown.Remove(o);
  }
  dragging=false;armed=false;Cursor=SWF.Cursors.Default;
  Items.Clear();Items.AddRange(rest);anchor=caret=Math.Min(gap,Items.Count-1);wanted=Limit(wanted);Animate();Invalidate();
  bool changed=false;for(int i=0;i<Items.Count;i++)if(Items[i]!=before[i]){changed=true;break;}
  if(changed&&Reordered!=null)Reordered(this,EventArgs.Empty);
 }
 void Cancel(){armed=false;barDrag=false;collapse=-1;if(!dragging)return;dragging=false;shown.Clear();Cursor=SWF.Cursors.Default;wanted=scroll=Limit(wanted);Invalidate();}
 protected override void OnMouseCaptureChanged(EventArgs e){base.OnMouseCaptureChanged(e);if(dragging&&!Capture&&(SWF.Control.MouseButtons&SWF.MouseButtons.Left)!=0)Cancel();}
 protected override void OnMouseWheel(SWF.MouseEventArgs e){
  var h=e as SWF.HandledMouseEventArgs;if(h!=null)h.Handled=true;
  wanted=Limit(wanted-e.Delta/120f*ItemHeight);Animate();
 }
 protected override bool IsInputKey(SWF.Keys key){var c=key&SWF.Keys.KeyCode;return c==SWF.Keys.Up||c==SWF.Keys.Down||base.IsInputKey(key);}
 protected override void OnKeyDown(SWF.KeyEventArgs e){
  if(e.KeyCode==SWF.Keys.Escape&&dragging){Cancel();e.Handled=true;return;}
  base.OnKeyDown(e);if(e.Handled||e.Control||Items.Count==0)return;
  int to=caret;
  if(e.KeyCode==SWF.Keys.Up)to--;else if(e.KeyCode==SWF.Keys.Down)to++;else if(e.KeyCode==SWF.Keys.Home)to=0;else if(e.KeyCode==SWF.Keys.End)to=Items.Count-1;else return;
  to=Math.Max(0,Math.Min(Items.Count-1,to));
  if(Multi&&e.Shift)Only(Math.Min(anchor,Items.Count-1),to);else{Only(to,to);anchor=to;}
  caret=to;Reveal(to);e.Handled=true;
 }
 public void MoveBy(int step){
  var s=SelectedIndices;if(s.Length==0)return;
  int to=step<0?Math.Max(0,s[0]-1):Math.Min(Items.Count,s[s.Length-1]+2);
  int target=to;foreach(int i in s)if(i<to)target--;
  if(target==s[0]&&s[s.Length-1]-s[0]==s.Length-1)return;
  var before=new List<object>(Items);var rest=Others();var moving=new List<object>();foreach(int i in s)moving.Add(Items[i]);
  rest.InsertRange(target,moving);Items.Clear();Items.AddRange(rest);
  for(int i=0;i<Items.Count;i++){int was=before.IndexOf(Items[i]);if(was!=i)shown[Items[i]]=(was-i)*ItemHeight;}
  anchor=caret=target;Reveal(step<0?target:target+moving.Count-1);Animate();Invalidate();
  if(Reordered!=null)Reordered(this,EventArgs.Empty);
 }
 protected override void OnEnabledChanged(EventArgs e){base.OnEnabledChanged(e);Cancel();Invalidate();}
 void Draw(Graphics g,object item,int number,int y,int width,bool selected,int extra){
  var row=item as MacroRow;if(row==null||y>ClientSize.Height||y+ItemHeight<0)return;
  using(var b=new SolidBrush(selected?Color.FromArgb(52,86,150):BackColor))g.FillRectangle(b,0,y,width,ItemHeight);
  using(var p=new Pen(Color.FromArgb(48,52,63)))g.DrawLine(p,0,y+ItemHeight-1,width,y+ItemHeight-1);
  var color=Enabled?ForeColor:Color.FromArgb(130,135,145);
  var centre=SWF.TextFormatFlags.VerticalCenter|SWF.TextFormatFlags.NoPrefix;
  SWF.TextRenderer.DrawText(g,number.ToString("00"),Font,new Rectangle(2,y+3,26,ItemHeight-6),color,centre);
  var thumb=row.Thumb;if(thumb!=null)g.DrawImage(thumb,28,y+2,72,44);
  int right=extra>0?44:4;
  SWF.TextRenderer.DrawText(g,row.Caption,Font,new Rectangle(108,y+2,Math.Max(1,width-108-right),ItemHeight-4),color,centre|SWF.TextFormatFlags.EndEllipsis|SWF.TextFormatFlags.WordBreak);
  if(extra>0){g.FillRectangle(Brushes.Gold,width-42,y+13,36,22);SWF.TextRenderer.DrawText(g,"+"+extra,Font,new Rectangle(width-42,y+13,36,22),Color.Black,centre|SWF.TextFormatFlags.HorizontalCenter);}
 }
 protected override void OnPaint(SWF.PaintEventArgs e){
  var g=e.Graphics;g.Clear(BackColor);if(updating)return;
  int width=ClientSize.Width-(HasBar?12:0);
  var rest=dragging?Others():Items;
  for(int k=0;k<rest.Count;k++){
   var o=rest[k];float offset;shown.TryGetValue(o,out offset);int slot=dragging&&k>=gap?k+1:k;
   Draw(g,o,(dragging&&k>=gap?k+chosen.Count:k)+1,(int)Math.Round(slot*ItemHeight+offset-scroll),width,chosen.Contains(o),0);
  }
  if(dragging){
   using(var p=new Pen(Color.Gold,2)){p.DashStyle=System.Drawing.Drawing2D.DashStyle.Dash;g.DrawRectangle(p,2,(int)(gap*ItemHeight-scroll)+2,width-5,ItemHeight-5);}
   int y=(int)Math.Max(0,Math.Min(ClientSize.Height-ItemHeight,mouse.Y-grab));
   Draw(g,lead,gap+1,y,width,true,chosen.Count-1);
   using(var p=new Pen(Color.White))g.DrawRectangle(p,0,y,width-1,ItemHeight-1);
  }
  if(HasBar)using(var b=new SolidBrush(Color.FromArgb(105,112,128)))g.FillRectangle(b,Thumb());
 }
 public void ClearRows(){Cancel();Items.Clear();chosen.Clear();shown.Clear();anchor=caret=0;Invalidate();}
 protected override void Dispose(bool disposing){if(disposing){frame.Dispose();Items.Clear();}base.Dispose(disposing);}
}
public sealed class CompactNumber : System.Windows.Forms.NumericUpDown {
 protected override void UpdateEditText() {
  base.UpdateEditText();
  if(DecimalPlaces>0){
   string formatted=Value.ToString("0.#########",System.Globalization.CultureInfo.CurrentCulture);
   if(Text!=formatted){ChangingText=true;Text=formatted;}
  }
 }
}
public sealed class LayoutItem : IDisposable {
 public string Id, Label, LinkedId; public bool IsRegion; public Rectangle Area, Original; public Image Thumb;
 public LayoutItem(string id,string label,bool region,int x,int y,int w,int h,string path,string linked){
  Id=id;Label=label;IsRegion=region;Area=Original=new Rectangle(x,y,w,h);LinkedId=linked;
  if(!String.IsNullOrEmpty(path))try{using(var src=Image.FromFile(path)){double scale=Math.Min(1.0,Math.Min(140.0/src.Width,90.0/src.Height));Thumb=new Bitmap(src,Math.Max(1,(int)Math.Round(src.Width*scale)),Math.Max(1,(int)Math.Round(src.Height*scale)));}}catch{}
 }
 public override string ToString(){return Label;}
 public void Dispose(){if(Thumb!=null){Thumb.Dispose();Thumb=null;}}
}
public sealed class LayoutEditor : System.Windows.Forms.Form {
 readonly Rectangle desktop; readonly Bitmap snapshot; readonly LayoutItem[] items;
 readonly System.Windows.Forms.Panel toolbar; readonly System.Windows.Forms.ComboBox selector;
 readonly System.Windows.Forms.PictureBox reference; readonly System.Windows.Forms.Label info;
 LayoutItem selected, active, linked; Point start; Rectangle original, linkedOriginal;
 int edges; bool movingToolbar; Point toolbarStart, toolbarOrigin; bool changing; bool markersVisible=true;
 public LayoutEditor(LayoutItem[] entries){
  items=entries;desktop=System.Windows.Forms.SystemInformation.VirtualScreen;
  snapshot=new Bitmap(desktop.Width,desktop.Height,PixelFormat.Format24bppRgb);
  using(var g=Graphics.FromImage(snapshot))g.CopyFromScreen(desktop.Location,Point.Empty,desktop.Size);
  AutoScaleMode=System.Windows.Forms.AutoScaleMode.None;FormBorderStyle=System.Windows.Forms.FormBorderStyle.None;StartPosition=System.Windows.Forms.FormStartPosition.Manual;
  Bounds=desktop;TopMost=true;ShowInTaskbar=false;KeyPreview=true;DoubleBuffered=true;
  toolbar=new System.Windows.Forms.Panel{BackColor=Color.FromArgb(31,34,43),Size=new Size(490,118),Location=new Point(Math.Max(4,System.Windows.Forms.Screen.PrimaryScreen.Bounds.Left-desktop.Left+12),Math.Max(4,System.Windows.Forms.Screen.PrimaryScreen.Bounds.Top-desktop.Top+12))};
  var head=new System.Windows.Forms.Label{Text="EDIT LAYOUT - select, drag or resize; drag this bar",ForeColor=Color.White,Location=new Point(8,4),Size=new Size(472,20),Cursor=System.Windows.Forms.Cursors.SizeAll};toolbar.Controls.Add(head);
  head.MouseDown+=(o,e)=>{if(e.Button==System.Windows.Forms.MouseButtons.Left){movingToolbar=true;toolbarStart=System.Windows.Forms.Cursor.Position;toolbarOrigin=toolbar.Location;head.Capture=true;}};
  head.MouseMove+=(o,e)=>{if(movingToolbar){var q=System.Windows.Forms.Cursor.Position;toolbar.Location=new Point(Math.Max(0,Math.Min(ClientSize.Width-toolbar.Width,toolbarOrigin.X+q.X-toolbarStart.X)),Math.Max(0,Math.Min(ClientSize.Height-toolbar.Height,toolbarOrigin.Y+q.Y-toolbarStart.Y)));}};
  head.MouseUp+=(o,e)=>{movingToolbar=false;head.Capture=false;};
  selector=new System.Windows.Forms.ComboBox{DropDownStyle=System.Windows.Forms.ComboBoxStyle.DropDownList,Location=new Point(8,28),Size=new Size(252,26)};toolbar.Controls.Add(selector);
  var eye=new System.Windows.Forms.Button{Text="",Location=new Point(266,28),Size=new Size(42,26),ForeColor=Color.White,FlatStyle=System.Windows.Forms.FlatStyle.Flat,AccessibleName="Hide layout markers"};toolbar.Controls.Add(eye);
  eye.Paint+=(o,e)=>{var g=e.Graphics;g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;using(var pen=new Pen(Color.White,1.6f)){g.DrawEllipse(pen,10,6,21,12);g.DrawEllipse(pen,18,9,5,5);if(!markersVisible)g.DrawLine(pen,10,19,31,5);}};
  eye.Click+=(o,e)=>{markersVisible=!markersVisible;active=null;linked=null;Capture=false;Cursor=System.Windows.Forms.Cursors.Default;eye.Invalidate();eye.AccessibleName=markersVisible?"Hide layout markers":"Show layout markers";Invalidate();};
  reference=new System.Windows.Forms.PictureBox{Location=new Point(325,27),Size=new Size(153,81),SizeMode=System.Windows.Forms.PictureBoxSizeMode.Zoom,BackColor=Color.FromArgb(17,20,27)};toolbar.Controls.Add(reference);
  info=new System.Windows.Forms.Label{Location=new Point(8,55),Size=new Size(310,24),ForeColor=Color.Gainsboro};toolbar.Controls.Add(info);
  var save=new System.Windows.Forms.Button{Text="Save layout",Location=new Point(8,82),Size=new Size(146,28),BackColor=Color.SeaGreen,ForeColor=Color.White,FlatStyle=System.Windows.Forms.FlatStyle.Flat};toolbar.Controls.Add(save);
  var cancel=new System.Windows.Forms.Button{Text="Cancel",Location=new Point(162,82),Size=new Size(146,28),ForeColor=Color.White,FlatStyle=System.Windows.Forms.FlatStyle.Flat};toolbar.Controls.Add(cancel);
  save.Click+=(o,e)=>{DialogResult=System.Windows.Forms.DialogResult.OK;Close();};cancel.Click+=(o,e)=>{DialogResult=System.Windows.Forms.DialogResult.Cancel;Close();};
  Controls.Add(toolbar);foreach(var item in items)selector.Items.Add(item);
  selector.SelectedIndexChanged+=(o,e)=>{if(!changing)SelectItem(selector.SelectedItem as LayoutItem);};if(items.Length>0)selector.SelectedIndex=0;
 }
 Rectangle Local(Rectangle r){r.Offset(-desktop.Left,-desktop.Top);return r;}
 Point ScreenPoint(Point p){return new Point(p.X+desktop.Left,p.Y+desktop.Top);}
 void SelectItem(LayoutItem item){selected=item;changing=true;selector.SelectedItem=item;changing=false;reference.Image=item==null?null:item.Thumb;UpdateInfo();Invalidate();}
 void UpdateInfo(){if(selected==null){info.Text="Select a marker";return;}var r=selected.Area;info.Text=selected.IsRegion?String.Format("X {0} Y {1} | {2} x {3} px",r.X,r.Y,r.Width,r.Height):String.Format("Click X {0} Y {1}",r.X+r.Width/2,r.Y+r.Height/2);}
 static Point Center(Rectangle r){return new Point(r.X+r.Width/2,r.Y+r.Height/2);}
 static int Clamp(int x,int lo,int hi){return Math.Max(lo,Math.Min(x,hi));}
 int EdgeAt(Rectangle r,Point p){int m=8;if(p.X<r.Left-m||p.X>r.Right+m||p.Y<r.Top-m||p.Y>r.Bottom+m)return 0;int edge=0;
  if(Math.Abs(p.X-r.Left)<=m)edge|=1;else if(Math.Abs(p.X-r.Right)<=m)edge|=2;
  if(Math.Abs(p.Y-r.Top)<=m)edge|=4;else if(Math.Abs(p.Y-r.Bottom)<=m)edge|=8;return edge;
 }
 LayoutItem Hit(Point p,out int edge){edge=0;if(!markersVisible)return null;if(selected!=null&&selected.IsRegion){edge=EdgeAt(selected.Area,p);if(edge!=0)return selected;}
  for(int i=items.Length-1;i>=0;i--){var a=items[i];if(!a.IsRegion&&a.Area.Contains(p))return a;}
  for(int i=items.Length-1;i>=0;i--){var a=items[i];if(a.IsRegion){edge=EdgeAt(a.Area,p);if(edge!=0||a.Area.Contains(p))return a;}}edge=0;return null;
 }
 protected override void OnPaint(System.Windows.Forms.PaintEventArgs e){base.OnPaint(e);var g=e.Graphics;g.DrawImageUnscaled(snapshot,0,0);if(!markersVisible)return;g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
  foreach(var item in items)if(item.IsRegion)DrawItem(g,item);foreach(var item in items)if(!item.IsRegion)DrawItem(g,item);if(selected!=null)DrawItem(g,selected);
 }
 void DrawItem(Graphics g,LayoutItem item){var r=Local(item.Area);var color=item.IsRegion?Color.LimeGreen:Color.Red;bool chosen=item==selected;
  using(var pen=new Pen(chosen?Color.White:color,chosen?3:2))using(var accent=new Pen(color,2))using(var bg=new SolidBrush(Color.FromArgb(215,18,20,26)))using(var text=new SolidBrush(Color.White)){
   if(item.IsRegion){g.DrawRectangle(pen,r);g.DrawRectangle(accent,r);if(chosen){foreach(int x in new int[]{r.Left,r.Left+r.Width/2,r.Right})foreach(int y in new int[]{r.Top,r.Top+r.Height/2,r.Bottom})if(x!=r.Left+r.Width/2||y!=r.Top+r.Height/2){g.FillRectangle(Brushes.White,x-4,y-4,8,8);g.DrawRectangle(accent,x-4,y-4,8,8);}}}
   else {g.DrawEllipse(pen,r);g.DrawEllipse(accent,r);var c=Center(r);g.DrawLine(pen,c.X-5,c.Y,c.X+5,c.Y);g.DrawLine(pen,c.X,c.Y-5,c.X,c.Y+5);}
   string label=item.Label;var sz=g.MeasureString(label,Font);int lx=Math.Max(0,Math.Min(ClientSize.Width-(int)sz.Width-8,r.Left)),ly=Math.Max(0,r.Top-20);g.FillRectangle(bg,lx,ly,sz.Width+8,20);g.DrawString(label,Font,text,lx+4,ly+2);
   // The reference in the movable toolbar follows the selected region; it is not part of the captured screen.
  }
 }
 protected override void OnMouseDown(System.Windows.Forms.MouseEventArgs e){base.OnMouseDown(e);if(e.Button!=System.Windows.Forms.MouseButtons.Left)return;Point p=ScreenPoint(e.Location);int edge;var item=Hit(p,out edge);if(item==null)return;SelectItem(item);active=item;start=p;original=item.Area;edges=edge;linked=null;
  if(item.IsRegion&&!String.IsNullOrEmpty(item.LinkedId)){foreach(var other in items)if(other.Id==item.LinkedId){linked=other;linkedOriginal=other.Area;break;}}Capture=true;
 }
 protected override void OnMouseMove(System.Windows.Forms.MouseEventArgs e){base.OnMouseMove(e);Point p=ScreenPoint(e.Location);if(active==null){int edge;var hit=Hit(p,out edge);Cursor=hit==null?System.Windows.Forms.Cursors.Default:edge==0?System.Windows.Forms.Cursors.SizeAll:(edge==1||edge==2)?System.Windows.Forms.Cursors.SizeWE:(edge==4||edge==8)?System.Windows.Forms.Cursors.SizeNS:(edge==5||edge==10)?System.Windows.Forms.Cursors.SizeNWSE:System.Windows.Forms.Cursors.SizeNESW;return;}
  int dx=p.X-start.X,dy=p.Y-start.Y;Rectangle q=original;
  if(!active.IsRegion){var c=Center(original);int x=Clamp(c.X+dx,desktop.Left,desktop.Right-1),y=Clamp(c.Y+dy,desktop.Top,desktop.Bottom-1);q.X=x-q.Width/2;q.Y=y-q.Height/2;}
  else if(edges==0){q.X=Clamp(q.X+dx,desktop.Left,Math.Max(desktop.Left,desktop.Right-q.Width));q.Y=Clamp(q.Y+dy,desktop.Top,Math.Max(desktop.Top,desktop.Bottom-q.Height));}
  else{int l=q.Left,t=q.Top,r=q.Right,b=q.Bottom;if((edges&1)!=0)l=Clamp(l+dx,desktop.Left,r-8);if((edges&2)!=0)r=Clamp(r+dx,l+8,desktop.Right);if((edges&4)!=0)t=Clamp(t+dy,desktop.Top,b-8);if((edges&8)!=0)b=Clamp(b+dy,t+8,desktop.Bottom);q=Rectangle.FromLTRB(l,t,r,b);}
  active.Area=q;if(linked!=null){var c=Center(linkedOriginal);int x=Clamp(q.X+(int)Math.Round((c.X-original.X)*q.Width/(double)Math.Max(1,original.Width)),desktop.Left,desktop.Right-1),y=Clamp(q.Y+(int)Math.Round((c.Y-original.Y)*q.Height/(double)Math.Max(1,original.Height)),desktop.Top,desktop.Bottom-1);linked.Area=new Rectangle(x-linkedOriginal.Width/2,y-linkedOriginal.Height/2,linkedOriginal.Width,linkedOriginal.Height);}
  UpdateInfo();Invalidate();
 }
 protected override void OnMouseUp(System.Windows.Forms.MouseEventArgs e){active=null;linked=null;Capture=false;base.OnMouseUp(e);}
 protected override void OnKeyDown(System.Windows.Forms.KeyEventArgs e){if(e.KeyCode==System.Windows.Forms.Keys.Escape){DialogResult=System.Windows.Forms.DialogResult.Cancel;Close();e.Handled=true;}base.OnKeyDown(e);}
 public void SavePointThumb(string id,string path){foreach(var item in items)if(item.Id==id&&!item.IsRegion){var c=Center(item.Area);var r=Rectangle.Intersect(desktop,new Rectangle(c.X-48,c.Y-32,96,64));if(r.Width<=0||r.Height<=0)return;r=Local(r);using(var b=snapshot.Clone(r,PixelFormat.Format24bppRgb))b.Save(path,ImageFormat.Png);return;}}
 protected override void Dispose(bool disposing){if(disposing){reference.Image=null;foreach(var item in items)item.Dispose();snapshot.Dispose();}base.Dispose(disposing);}
}
public sealed class FloatingControls : System.Windows.Forms.Form {
 protected override bool ShowWithoutActivation {get{return true;}}
 protected override System.Windows.Forms.CreateParams CreateParams {get{var p=base.CreateParams;p.ExStyle|=0x08000000|0x00000080;return p;}}
}
public static class Img {
 static Bitmap Grab(int x,int y,int w,int h){ var b=new Bitmap(w,h,PixelFormat.Format24bppRgb); using(var g=Graphics.FromImage(b)) g.CopyFromScreen(x,y,0,0,new Size(w,h)); return b; }
 public static void Save(string p,int x,int y,int w,int h){ using(var b=Grab(x,y,w,h)) b.Save(p,ImageFormat.Png); }
 public static double[] Compare(string p,int x,int y,int w,int h){
  using(var source=new Bitmap(p)) using(var a=new Bitmap(w,h,PixelFormat.Format24bppRgb)) using(var b=Grab(x,y,w,h)){
   using(var g=Graphics.FromImage(a)){
    g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.HighQualityBilinear;
    g.PixelOffsetMode=System.Drawing.Drawing2D.PixelOffsetMode.Half;
    if(source.Width==w&&source.Height==h)g.DrawImageUnscaled(source,0,0);
    else g.DrawImage(source,new Rectangle(0,0,w,h),0,0,source.Width,source.Height,GraphicsUnit.Pixel);
   }
   var r=new Rectangle(0,0,w,h);
   var da=a.LockBits(r,ImageLockMode.ReadOnly,PixelFormat.Format24bppRgb);
   try {var db=b.LockBits(r,ImageLockMode.ReadOnly,PixelFormat.Format24bppRgb);
    try {long sum=0,n=0,bright=0,darker=0;double before=0,after=0;
     for(int j=0;j<h;j+=2){long pa=da.Scan0.ToInt64()+(long)j*da.Stride,pb=db.Scan0.ToInt64()+(long)j*db.Stride;
      for(int i=0;i<w*3-2;i+=6){int aB=Marshal.ReadByte(new IntPtr(pa+i)),aG=Marshal.ReadByte(new IntPtr(pa+i+1)),aR=Marshal.ReadByte(new IntPtr(pa+i+2));
       int bB=Marshal.ReadByte(new IntPtr(pb+i)),bG=Marshal.ReadByte(new IntPtr(pb+i+1)),bR=Marshal.ReadByte(new IntPtr(pb+i+2));
       sum+=Math.Abs(aB-bB)+Math.Abs(aG-bG)+Math.Abs(aR-bR);n+=3;
       double l1=.2126*aR+.7152*aG+.0722*aB,l2=.2126*bR+.7152*bG+.0722*bB;
       if(l1>=32){bright++;before+=l1;after+=l2;if(l1-l2>=2 && l2<=l1*.98)darker++;}
      }
     }
     return new double[]{n==0?0:100-(double)sum/n/2.55,before==0?0:100*(before-after)/before,bright==0?0:100.0*darker/bright};
    }finally{b.UnlockBits(db);}
   }finally{a.UnlockBits(da);}
  }
 }
}
'@
Add-Type -ErrorAction Stop -ErrorVariable +startupCompileErrors -ReferencedAssemblies System.Drawing,System.Windows.Forms -TypeDefinition @'
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Windows.Forms;
public sealed class NavButton : Button {
 bool on;
 public NavButton(){FlatStyle=FlatStyle.Flat;FlatAppearance.BorderSize=0;TextAlign=ContentAlignment.MiddleLeft;Padding=new Padding(12,0,0,0);Cursor=Cursors.Hand;Mark(false);}
 public void Mark(bool value){on=value;BackColor=on?Ui.Raised:Ui.Surface;ForeColor=on?Ui.Fore:Ui.Muted;Invalidate();}
 protected override void OnPaint(PaintEventArgs e){base.OnPaint(e);if(on)using(var b=new SolidBrush(Ui.Accent))e.Graphics.FillRectangle(b,0,6,3,Height-12);}
}
public static class Ui {
 public static readonly Color Back=Color.FromArgb(24,26,31), Surface=Color.FromArgb(33,36,43), Raised=Color.FromArgb(48,52,63),
  Fore=Color.FromArgb(233,235,239), Muted=Color.FromArgb(156,163,176), Accent=Color.FromArgb(86,150,255),
  Go=Color.FromArgb(40,140,96), Halt=Color.FromArgb(166,66,76);
 [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h,int attr,ref int value,int size);
 static void Title(IntPtr h){try{int on=1;DwmSetWindowAttribute(h,20,ref on,4);}catch{}}
 public static void Window(Form f){
  f.BackColor=Back;f.ForeColor=Fore;
  if(f.IsHandleCreated)Title(f.Handle);else f.HandleCreated+=delegate{Title(f.Handle);};
  Apply(f);
 }
 static void Style(Button b){
  int old=b.BackColor.ToArgb();
  Color fill=old==Color.FromArgb(46,139,87).ToArgb()?Go:old==Color.FromArgb(134,67,74).ToArgb()?Halt:Raised;
  b.FlatStyle=FlatStyle.Flat;b.FlatAppearance.BorderSize=0;b.Cursor=Cursors.Hand;b.ForeColor=Fore;
  b.BackColor=b.Enabled?fill:Surface;
  b.EnabledChanged+=delegate{b.BackColor=b.Enabled?fill:Surface;};
 }
 public static void Apply(Control root){
  foreach(Control c in root.Controls){
   if(c is NavButton)continue;
   if(c is Button)Style((Button)c);
   else if(c is TabPage){c.BackColor=Back;c.ForeColor=Fore;}
   else if(c is RichTextBox){c.BackColor=Surface;}
   else if(c is TextBoxBase){c.BackColor=Surface;c.ForeColor=Fore;if(c is TextBox)((TextBox)c).BorderStyle=BorderStyle.FixedSingle;}
   else if(c is ComboBox){((ComboBox)c).FlatStyle=FlatStyle.Flat;c.BackColor=Surface;c.ForeColor=Fore;}
   else if(c is ListBox){c.BackColor=Surface;c.ForeColor=Fore;((ListBox)c).BorderStyle=BorderStyle.None;}
   else if(c is NumericUpDown){c.BackColor=Surface;c.ForeColor=Fore;((NumericUpDown)c).BorderStyle=BorderStyle.FixedSingle;continue;}
   Apply(c);
  }
 }
}
'@
Add-Type -ErrorAction Stop -ErrorVariable +startupCompileErrors -ReferencedAssemblies System.Drawing,System.Windows.Forms -TypeDefinition @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Drawing; using System.Drawing.Imaging; using System.IO; using System.Runtime.InteropServices; using System.Windows.Forms;
public sealed class RecEvent { public bool Mouse, Right, Drag; public string Key="", Thumb=""; public int X, Y; public long Down, Up=-1; }
// Runs only between Record and Stop, while the on-screen recording bar is visible.
public sealed class InputRecorder : IDisposable {
 [DllImport("user32.dll")] static extern short GetAsyncKeyState(int k);
 public readonly List<RecEvent> Events=new List<RecEvent>();
 readonly Dictionary<int,string> keys=new Dictionary<int,string>();
 readonly Dictionary<int,RecEvent> held=new Dictionary<int,RecEvent>();
 readonly Timer timer=new Timer(); readonly Stopwatch clock=new Stopwatch();
 readonly string folder; readonly Control ignore; bool armed;
 public InputRecorder(string folder,Control ignore){
  this.folder=folder;this.ignore=ignore;
  keys[1]="";keys[2]="";
  keys[27]="Esc";keys[32]="Space";keys[13]="Enter";keys[9]="Tab";keys[16]="Shift";keys[17]="Ctrl";keys[18]="Alt";
  keys[37]="Left";keys[38]="Up";keys[39]="Right";keys[40]="Down";
  for(int c=65;c<=90;c++)keys[c]=((char)c).ToString();
  for(int c=48;c<=57;c++)keys[c]=((char)c).ToString();
  for(int i=1;i<=12;i++)if(i!=6&&i!=8)keys[111+i]="F"+i;
  timer.Interval=10;timer.Tick+=Poll;
 }
 public void Start(){timer.Start();}
 public void Stop(){timer.Stop();foreach(var e in Events)if(e.Up<0)e.Up=clock.ElapsedMilliseconds;}
 static bool IsDown(int vk){return (GetAsyncKeyState(vk)&0x8000)!=0;}
 void Poll(object sender,EventArgs args){
  if(!armed){foreach(var k in keys.Keys)if(IsDown(k))return;armed=true;clock.Start();return;}
  foreach(var pair in keys){
   int vk=pair.Key;bool down=IsDown(vk);RecEvent ev;bool was=held.TryGetValue(vk,out ev);
   if(down&&!was){
    Point p=Cursor.Position;
    if(Events.Count>=500||(vk<=2&&ignore.Visible&&ignore.Bounds.Contains(p))){held[vk]=null;continue;}
    ev=new RecEvent();ev.Down=clock.ElapsedMilliseconds;
    if(vk<=2){ev.Mouse=true;ev.Right=vk==2;ev.X=p.X;ev.Y=p.Y;ev.Thumb=Grab(p);}else ev.Key=pair.Value;
    held[vk]=ev;Events.Add(ev);
   }else if(!down&&was){
    if(ev!=null){ev.Up=clock.ElapsedMilliseconds;if(ev.Mouse){Point p=Cursor.Position;ev.Drag=Math.Abs(p.X-ev.X)>12||Math.Abs(p.Y-ev.Y)>12;}}
    held.Remove(vk);
   }
  }
 }
 string Grab(Point p){
  try{
   var r=Rectangle.Intersect(SystemInformation.VirtualScreen,new Rectangle(p.X-48,p.Y-32,96,64));
   var path=Path.Combine(folder,Guid.NewGuid().ToString("N")+".png");
   using(var b=new Bitmap(r.Width,r.Height,PixelFormat.Format24bppRgb)){
    using(var g=Graphics.FromImage(b))g.CopyFromScreen(r.X,r.Y,0,0,r.Size);
    b.Save(path,ImageFormat.Png);
   }
   return path;
  }catch{return "";}
 }
 public void Dispose(){timer.Dispose();}
}
'@
[void][W]::SetProcessDPIAware()
[Windows.Forms.Application]::EnableVisualStyles()
$created=$false;$panelMutex=New-Object Threading.Mutex($true,'Local\RobloxControlPanelV22',[ref]$created)
if(!$created){$panelMutex.Dispose();[void][Windows.Forms.MessageBox]::Show('Control Panel is already open.','Roblox Control Panel');return}
$sid=(Get-Process -Id $PID).SessionId
$data=Join-Path $env:LOCALAPPDATA 'RobloxDualLauncher'; $snipPath=Join-Path $data 'snips-v43'; [void][IO.Directory]::CreateDirectory($snipPath)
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
$f.Text='Roblox Tool'; $f.ClientSize='708,672'; $f.BackColor='#1e1f26'; $f.ForeColor='White'
$f.Font=New-Object Drawing.Font('Segoe UI',10); $f.FormBorderStyle='FixedSingle'; $f.MaximizeBox=$false; $f.TopMost=$true
function Add($type,$parent,$text,$x,$y,$w,$h) { $c=New-Object "Windows.Forms.$type"; $c.Text=$text; $c.SetBounds($x,$y,$w,$h); $parent.Controls.Add($c); $c }
function Btn($p,$t,$x,$y,$w,$act) { $b=Add Button $p $t $x $y $w 34; $b.FlatStyle='Flat'; $b.BackColor='#3a3d4d'; $b.Add_Click($act); $b }
function PanelInput([string]$message,[string]$title,[string]$initial='') {
    $owner=[Windows.Forms.Form]::ActiveForm;if(!$owner -or !$owner.Visible){$owner=$f}
    $oldEditor=$script:editorOpen;$script:editorOpen=$true
    $dialog=New-Object Windows.Forms.Form
    try {
        $dialog.Text=$title;$dialog.ClientSize='470,170';$dialog.StartPosition='CenterParent';$dialog.FormBorderStyle='FixedDialog';$dialog.MaximizeBox=$false;$dialog.MinimizeBox=$false;$dialog.ShowInTaskbar=$false;$dialog.TopMost=$owner.TopMost;$dialog.Font=$f.Font
        $null=Add Label $dialog $message 12 12 446 64
        $entry=Add TextBox $dialog $initial 12 78 446 28
        $ok=Add Button $dialog 'OK' 254 122 98 32;$ok.DialogResult=[Windows.Forms.DialogResult]::OK
        $cancel=Add Button $dialog 'Cancel' 360 122 98 32;$cancel.DialogResult=[Windows.Forms.DialogResult]::Cancel
        $dialog.AcceptButton=$ok;$dialog.CancelButton=$cancel;$dialog.ActiveControl=$entry
        $dialog.Add_Shown({$dialog.Activate();$entry.Focus();$entry.SelectAll()})
        [Ui]::Window($dialog)
        if($dialog.ShowDialog($owner) -eq [Windows.Forms.DialogResult]::OK){return [string]$entry.Text};return ''
    }finally{$dialog.Dispose();$script:editorOpen=$oldEditor;if($owner.Visible){$owner.Activate()}}
}
function PanelMessage([string]$message,[string]$title,[Windows.Forms.MessageBoxButtons]$buttons=[Windows.Forms.MessageBoxButtons]::OK){
    $owner=[Windows.Forms.Form]::ActiveForm;if(!$owner -or !$owner.Visible){$owner=$f}
    $oldEditor=$script:editorOpen;$script:editorOpen=$true
    try{if($owner.Visible){return [Windows.Forms.MessageBox]::Show($owner,$message,$title,$buttons)};return [Windows.Forms.MessageBox]::Show($message,$title,$buttons)}finally{$script:editorOpen=$oldEditor}
}
function PanelError([string]$message){$status.Text=$message;[void](PanelMessage $message 'Roblox Tool error')}
function Num($p,$x,$y,$min,$max,$val,$dec=0) { $n=New-Object CompactNumber;$n.SetBounds($x,$y,90,28);$p.Controls.Add($n); $n.DecimalPlaces=$dec; $n.Minimum=$min; $n.Maximum=$max; $n.Value=$val; $n }
$side=Add Panel $f '' 0 0 148 672;$side.BackColor=[Ui]::Surface
$brand=Add Label $side 'Roblox Tool' 14 14 130 26;$brand.Font=New-Object Drawing.Font('Segoe UI Semibold',12)
$ver=Add Label $side 'V43 Preview' 15 40 120 20;$ver.ForeColor=[Ui]::Muted
$pageTitle=Add Label $f 'Play' 164 10 520 32;$pageTitle.Font=New-Object Drawing.Font('Segoe UI Semibold',15)
$pageHost=Add Panel $f '' 156 48 544 570
$tabs=Add TabControl $pageHost '' -4 -5 552 580;$tabs.Font=New-Object Drawing.Font('Segoe UI',9)
$tabs.Appearance='FlatButtons';$tabs.SizeMode='Fixed';$tabs.ItemSize=New-Object Drawing.Size(0,1)
function Page($t) { $p=New-Object Windows.Forms.TabPage $t; $p.BackColor='#1e1f26'; $tabs.TabPages.Add($p); $p }
$p0=Page 'Play'; $p1=Page 'Windows'; $p2=Page 'Macros'; $p5=Page 'Shutdown'; $p6=Page 'Help'; $pu=Page 'Updates'
$pin=Add CheckBox $side 'Always on top' 14 636 130 24;$pin.Checked=$true;$pin.Add_CheckedChanged({$f.TopMost=$pin.Checked})
$status=Add Label $f 'Ready. Open Macros to create or run a saved action list.' 164 624 532 42;$status.ForeColor=[Ui]::Muted
$script:nav=@();$navIndex=0
foreach($page in @($tabs.TabPages)){
  $item=New-Object NavButton;$item.Text=$page.Text;$item.SetBounds(0,(78+42*$navIndex),148,38);$item.Tag=$navIndex
  $item.Add_Click({param($sender,$e) $tabs.SelectedIndex=[int]$sender.Tag});$side.Controls.Add($item);$script:nav+=$item;$navIndex++
}
$script:nav[0].Mark($true)
$tabs.Add_SelectedIndexChanged({for($n=0;$n -lt $script:nav.Count;$n++){$script:nav[$n].Mark($n -eq $tabs.SelectedIndex)};$pageTitle.Text=$tabs.SelectedTab.Text})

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
  if($p -and (PanelMessage "Close selected Roblox game (PID $($p.Id))?" 'Confirm' 'YesNo') -eq 'Yes'){
    if([W]::Candidate($p.H,[uint32]$p.Id)){Stop-Process -Id $p.Id -ErrorAction SilentlyContinue};Refresh1
  } } | Out-Null
$auto=Add CheckBox $p1 'Arrange newly launched games (optional)' 10 236 520 28; $auto.Checked=$false
Add Label $p1 "Layouts: 1 = full screen, 2 = side by side, 3 = one big + two stacked, 4 or more = even grid.`nTurn off in-game fullscreen (F11) or windows can't be moved." 10 270 520 50 | Out-Null
$windowStatus=Add Label $p1 'Scanning for Roblox...' 10 330 520 25
$windowHint=Add Label $p1 '' 10 359 520 50
Btn $p1 'Refresh games' 10 414 160 {Refresh1} | Out-Null

# ---- Unified macro workspace (one editor for clicks, keys and image conditions)
$macroPath=Join-Path $data 'macros-v43.json'
$script:clickerImported=$false
$oldMacroPath=Join-Path $data 'macros-v22.json'
if(!(Test-Path $macroPath)){foreach($old in @((Join-Path $data 'macros-v37.json'),(Join-Path $data 'macros-v36.json'),(Join-Path $data 'macros-v35.json'),(Join-Path $data 'macros-v28.json'),(Join-Path $data 'macros-v25.json'),$oldMacroPath)){if(Test-Path $old){Copy-Item -LiteralPath $old -Destination $macroPath;break}}}
$script:macros=New-Object Collections.ArrayList
$script:editing=$false; $script:editorOpen=$false; $script:macroWritable=$true; $script:macroSaveOk=$false; $script:conditionBranch=0
$script:on=$false; $script:run=$null; $script:held=$null; $script:due=[datetime]::MinValue
$script:phase='Idle'; $script:next=[datetime]::MinValue;$script:paused=$false;$script:pauseMs=0;$script:controlBar=$null;$script:barStatus=$null
$script:targets=@(); $script:targetIndex=0; $script:steps=@(); $script:stepIndex=0
$script:successful=0; $script:skipped=0; $script:target=$null; $script:matchedPoint=$null
$script:fixedTarget=$null; $script:once=$false; $script:clickAgain=$null
function MacroRecord($name,$repeat=1000,$unit=3,$targetAll=$true,$steps=@(),$condition=$null,$otherwise=@()) {
    [pscustomobject]@{Name=[string]$name; Repeat=[double]$repeat; Unit=[int]$unit; All=[bool]$targetAll; Steps=@($steps); Condition=$condition; Otherwise=@($otherwise); CycleLimit=0}
}
function SetMacroStatus([string]$message) { $status.Text=$message; if($macroStatus){$macroStatus.Text=$message};if($script:barStatus){$script:barStatus.Text=$message} }
function SaveMacros {
    $script:macroSaveOk=$false
    if(!$script:macroWritable){ SetMacroStatus 'Macro file could not be read. Original kept; changes are not saved.'; return }
    try {
        $tmp=$macroPath+'.tmp'
        $obj=[pscustomobject]@{Version=2; ClickerImported=$script:clickerImported; Selected=$macroPick.SelectedIndex; Macros=@($script:macros.ToArray())}
        [IO.File]::WriteAllText($tmp,($obj|ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($false)))
        if([IO.File]::Exists($macroPath)){ [IO.File]::Replace($tmp,$macroPath,($macroPath+'.bak')) } else { [IO.File]::Move($tmp,$macroPath) }
        $script:macroSaveOk=$true
    } catch { SetMacroStatus ('Could not save macros: '+$_.Exception.Message) }
}
function CurrentMacro { $i=$macroPick.SelectedIndex; if($i -ge 0 -and $i -lt $script:macros.Count){return $script:macros[$i]} }
function CurrentSteps { $m=CurrentMacro;if($m){@($m.Steps)} }
$script:undo=New-Object Collections.ArrayList
function WriteSteps($steps) { $m=CurrentMacro;if($m){
    if((@($m.Steps) -join "`n") -cne (@($steps) -join "`n")){[void]$script:undo.Add(@{Macro=$m;Steps=@($m.Steps)});if($script:undo.Count -gt 30){$script:undo.RemoveAt(0)}}
    $m.Steps=@($steps);SaveMacros} }
function UndoSteps { $m=CurrentMacro;if(!$m -or $script:on -or $script:editorOpen){return}
    for($u=$script:undo.Count-1;$u -ge 0;$u--){if([object]::ReferenceEquals($script:undo[$u].Macro,$m)){
        $m.Steps=@($script:undo[$u].Steps);$script:undo.RemoveAt($u);SaveMacros;RefreshSteps;SetMacroStatus 'Undid the last action list change.';return}}
    SetMacroStatus 'Nothing to undo for this macro.' }
function TimingUnits($parent,$x,$y){
    UnitBox $parent $x $y @('ms','sec','min','hrs')
}
function TimingMs($number,$unit,[int]$minimum=0){
    $ms=[decimal]$number.Value * @(1,1000,60000,3600000)[$unit.SelectedIndex]
    $ms=[Math]::Round($ms,0,[MidpointRounding]::AwayFromZero)
    if($ms -lt $minimum -or $ms -gt 86400000){throw 'Timing must be within 0 to 24 hours (duration at least 1 ms).'}
    return [int]$ms
}
function DurationText([double]$ms) { if($ms -lt 1000){'{0:0} ms' -f $ms}elseif($ms -lt 60000){'{0:0.##} s' -f ($ms/1000)}elseif($ms -lt 3600000){'{0:0.##} min' -f ($ms/60000)}else{'{0:0.##} h' -f ($ms/3600000)} }
function EncodeAction($obj){[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($obj|ConvertTo-Json -Depth 12 -Compress)))}
function ParseStep([string]$line) {
    if($line.StartsWith('Thumb ')){
        $parts=$line -split ' ',3;$thumb=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($parts[1]));$a=ParseStep $parts[2];$a|Add-Member NoteProperty Thumb $thumb -Force;return $a
    }
    if($line.StartsWith('Rec ')){
        $rec=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($line.Substring(4)))|ConvertFrom-Json -ErrorAction Stop
        $events=@($rec.Events);if(!$events.Count -or $events.Count -gt 500){throw 'Invalid recording.'}
        $end=0;$shot=$null
        foreach($ev in $events){
            if([long]$ev.D -lt 0 -or [long]$ev.U -lt [long]$ev.D -or [long]$ev.U -gt 86400000){throw 'Invalid recording time.'}
            if(!$ev.M){[void](KeyOf $ev.K)}elseif(!$shot -and $ev.T){$shot=$ev}
            if($ev.U -gt $end){$end=$ev.U}
        }
        return [pscustomobject]@{Kind='recording';Name=[string]$rec.Name;Events=$events;Count=1;Gap=10;Ms=[int]$end;Location='recording';Thumb=$(if($shot){[string]$shot.T}else{''});X=$(if($shot){[int]$shot.X}else{0});Y=$(if($shot){[int]$shot.Y}else{0})}
    }
    if($line.StartsWith('Group ')){
        $g=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($line.Substring(6)))|ConvertFrom-Json -ErrorAction Stop
        if(!$g.Guard -or !$g.Children.Count -or $g.Children.Count -gt 500){throw 'Invalid conditional group.'}
        return [pscustomobject]@{Kind='group';Guard=$g.Guard;Children=@($g.Children);Count=1;Gap=0;Ms=0;DefaultMs=$(if($g.DefaultMs){[int]$g.DefaultMs}else{1000});DefaultGap=$(if($null -ne $g.DefaultGap){[int]$g.DefaultGap}else{1000});DefaultCount=$(if($g.DefaultCount){[int]$g.DefaultCount}else{1})}
    }
    if($line.StartsWith('Repeat ')){
        $parts=$line -split ' ',3;$n=[int]$parts[1];if($n -lt 1 -or $n -gt 100000){throw 'Repeat count must be 1 to 100000.'}
        $a=ParseStep $parts[2];if($a.Kind -eq 'group'){throw 'Conditional groups cannot repeat as a single action.'};$a.Count=$n;return $a
    }
    if($line.StartsWith('Gap ')){
        $parts=$line -split ' ',3;$gap=[int]$parts[1];if($gap -lt 0 -or $gap -gt 86400000){throw 'Invalid wait after action.'}
        $parsed=ParseStep $parts[2];$parsed.Gap=$gap;return $parsed
    }
    if($line.StartsWith('Guard ')){
        $parts=$line -split ' ',3
        $guard=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($parts[1]))|ConvertFrom-Json
        $parsed=ParseStep $parts[2];$parsed|Add-Member NoteProperty Guard $guard;return $parsed
    }
    $v=$line.Trim() -split '\s+'; if(!$v[0]){throw 'Empty step.'}
    $ci=[Globalization.CultureInfo]::InvariantCulture; $word=$v[0].ToLowerInvariant(); $ms=100; $loc='center'; $x=0.5; $y=0.5
    if($word -eq 'wait'){ if($v.Count -ne 2){throw 'Invalid wait.'}; $ms=[double]::Parse($v[1],$ci); $kind='wait' }
    elseif($word -match '^(click|doubleclick|rightclick|holdclick)(point|frame|match|screen)?$'){
        $kind=$Matches[1]; $suffix=$Matches[2]; $index=1
        if($suffix -in @('point','frame','screen')){
            if($v.Count -lt 3){throw 'Missing click point.'}; $loc=$suffix; $x=[double]::Parse($v[1],$ci); $y=[double]::Parse($v[2],$ci); $index=3
            if($suffix -ne 'screen' -and ($x -lt 0 -or $x -gt 1 -or $y -lt 0 -or $y -gt 1)){throw 'Click point is outside the window.'}
        } elseif($suffix -eq 'match'){$loc='match'}
        if($kind -eq 'holdclick'){if($v.Count -ne ($index+1)){throw 'Invalid mouse hold.'}; $ms=[double]::Parse($v[$index],$ci)}elseif($v.Count -eq ($index+1)){$ms=[double]::Parse($v[$index],$ci)}elseif($v.Count -eq $index){$ms=50}else{throw 'Invalid click step.'}
    } else {
        $kind='key'; $key=$v[0]; [void](KeyOf $key)
        if($v.Count -gt 2){throw 'Invalid key step.'}; if($v.Count -eq 2){$ms=[double]::Parse($v[1],$ci)}
    }
    if([double]::IsNaN($ms) -or [double]::IsInfinity($ms) -or $ms -lt 1 -or $ms -gt 86400000){throw 'Duration must be between 1 ms and 24 hours.'}
    [pscustomobject]@{Kind=$kind; Key=$key; Ms=[int]$ms; Count=1; Gap=10; Location=$loc; X=$x; Y=$y}
}
# Only V43-owned screenshots are eligible for removal. Older versions keep their own folder.
function AddSnipReference($keep,[string]$path){
    if(!$path){return}
    if([IO.Path]::IsPathRooted($path)){[void]$keep.Add([IO.Path]::GetFullPath($path))}
}
function AddStepSnipReferences($keep,[string]$line,[int]$depth=0){
    if($depth -gt 1){throw 'Unsupported nested group; skip cleanup.'}
    $a=ParseStep $line
    if($a.Thumb){AddSnipReference $keep ([string]$a.Thumb)}
    if($a.Guard){AddSnipReference $keep ([string]$a.Guard.Png)}
    if($a.Kind -eq 'recording'){foreach($ev in $a.Events){AddSnipReference $keep ([string]$ev.T)}}
    if($a.Kind -eq 'group'){foreach($child in $a.Children){AddStepSnipReferences $keep $child ($depth+1)}}
}
function RemoveUnusedSnips {
    if(!$script:macroWritable -or !$script:macroSaveOk -or $script:on -or $script:editorOpen){return}
    try{
        $folder=Get-Item -LiteralPath $snipPath -ErrorAction Stop
        if($folder.Attributes -band [IO.FileAttributes]::ReparsePoint){return}
        $keep=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach($source in @($macroPath,($macroPath+'.bak'))){
            if(!(Test-Path -LiteralPath $source -PathType Leaf)){if($source -eq $macroPath){throw 'Missing current macro file.'};continue}
            $doc=Get-Content -LiteralPath $source -Raw -Encoding UTF8|ConvertFrom-Json -ErrorAction Stop
            if($doc.Version -notin @(1,2) -or !$doc.PSObject.Properties['Macros']){throw 'Unsupported macro file; skip cleanup.'}
            foreach($m in @($doc.Macros)){
                if(!$m -or !$m.PSObject.Properties['Steps']){throw 'Invalid macro; skip cleanup.'}
                if($m.Condition){AddSnipReference $keep ([string]$m.Condition.Png)}
                foreach($line in @($m.Steps)+@($m.Otherwise)){if($line){AddStepSnipReferences $keep ([string]$line)}}
            }
        }
        $cutoff=[DateTime]::UtcNow.AddHours(-24)
        foreach($file in Get-ChildItem -LiteralPath $snipPath -File -Filter '*.png' -ErrorAction Stop){
            if($file.Name -notmatch '^[0-9a-fA-F]{32}\.png$' -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $file.LastWriteTimeUtc -ge $cutoff -or $keep.Contains($file.FullName)){continue}
            Remove-Item -LiteralPath $file.FullName -ErrorAction SilentlyContinue
        }
    }catch{# If references cannot be verified, leave screenshots untouched.
    }
}
function DescribeStep([string]$line,$parsed=$null){
    try{$a=if($parsed){$parsed}else{ParseStep $line}
        if($a.Kind -eq 'group'){return "Detect image $($a.Guard.Threshold)% | $($a.Children.Count) conditional actions"}
        if($a.Kind -eq 'wait'){return "Wait $($a.Ms) ms"}
        if($a.Kind -eq 'recording'){return "$($a.Name) | $($a.Events.Count) inputs | $([Math]::Round($a.Ms/1000,1)) s | $($a.Count)x | wait $($a.Gap) ms"}
        $name=if($a.Kind -eq 'key'){"Key $($a.Key)"}elseif($a.Guard){"Image $($a.Guard.Threshold)% $($a.Kind)"}elseif($a.Location -eq 'screen'){"$($a.Kind) at $($a.X), $($a.Y)"}else{'Old point - edit to reposition'}
        "$name | $($a.Count)x | $($a.Ms) ms | wait $($a.Gap) ms"
    }catch{'Invalid action - edit to repair'}
}
function FillActionList($control,$lines){
    $control.BeginUpdate();$control.ClearRows();foreach($line in @($lines)){
        $png='';$mark=$false;$mx=0;$my=0;$a=$null;try{$a=ParseStep $line;if($a.Guard){$png=[string]$a.Guard.Png}elseif($a.Thumb){$png=[string]$a.Thumb;if($a.Location -in @('screen','recording')){$mark=$true;$mx=[int]$a.X;$my=[int]$a.Y}}}catch{}
        [void]$control.Items.Add([MacroRow]::new([string]$line,(DescribeStep $line $a),$png,$mark,$mx,$my))
    }
    $control.EndUpdate()
}
function ListLines($control){foreach($row in $control.Items){[string]$row.Line}}
function NewActionList($parent,$x,$y,$w,$h){$l=New-Object MacroList;$l.SetBounds($x,$y,$w,$h);$l.Font=$f.Font;$parent.Controls.Add($l);return $l}
function RefreshSteps {FillActionList $stepList @(CurrentSteps);RebuildClickMarkers}
function UpdateMacroEditor {
    $script:editing=$true
    try{
        $m=CurrentMacro;$has=$null -ne $m
        foreach($c in @($renameMacro,$copyMacro,$deleteMacro,$repeatNum,$repeatUnit,$stepList,$addStep,$editStep,$copyStep,$removeStep,$cycleLimit,$infiniteCycles,$exportMacro,$runOnce,$runMacro,$layoutBtn)){$c.Enabled=$has -and !$script:on}
        if(!$has){$stepList.ClearRows();ClearClickMarkers;return}
        $repeatNum.Value=[decimal][Math]::Max(0,[Math]::Min(86400000,[double]$m.Repeat));$repeatUnit.SelectedIndex=[Math]::Max(0,[Math]::Min(3,[int]$m.Unit));$infiniteCycles.Checked=([int]$m.CycleLimit -eq 0);$cycleLimit.Value=[Math]::Max(1,[int]$m.CycleLimit);$cycleLimit.Enabled=!$script:on -and !$infiniteCycles.Checked;RefreshSteps
    }finally{$script:editing=$false}
}
function ReloadMacroList([int]$selection){ $script:editing=$true; try{$macroPick.Items.Clear(); foreach($m in $script:macros){[void]$macroPick.Items.Add($m.Name)}; if($script:macros.Count){$macroPick.SelectedIndex=[Math]::Max(0,[Math]::Min($selection,$script:macros.Count-1))}}finally{$script:editing=$false}; UpdateMacroEditor }
function EditSetting { if($script:editing -or $script:on){return}; $m=CurrentMacro; if($m){$m.Repeat=[double]$repeatNum.Value; $m.Unit=$repeatUnit.SelectedIndex;$m.CycleLimit=if($infiniteCycles.Checked){0}else{[int]$cycleLimit.Value};$cycleLimit.Enabled=!$infiniteCycles.Checked; SaveMacros} }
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
function HideEditorChain($dialog){
    $forms=@();for($w=$dialog;$w -and $w -ne $f;$w=$w.Owner){if($w.Visible){$forms+=@($w);$w.Hide()}};return $forms
}
function RestoreEditorChain($forms){for($i=$forms.Count-1;$i -ge 0;$i--){$forms[$i].Show()};if($forms.Count){$forms[0].Activate()}}
function PickPoint($dialog,$initial=$null){
    $hidden=@(HideEditorChain $dialog);try{return DragClickPoint $initial}finally{RestoreEditorChain $hidden}
}
function CaptureActionImage($dialog){
    $wasEditor=$script:editorOpen;$script:editorOpen=$true;$hidden=@(HideEditorChain $dialog);$f.Hide()
    try{
        Start-Sleep -Milliseconds 150;$z=CaptureRegion $false;Start-Sleep -Milliseconds 150;if(!$z){return}
        $png=Join-Path $snipPath ([guid]::NewGuid().ToString('N')+'.png');[Img]::Save($png,$z.X,$z.Y,$z.W,$z.H)
        [pscustomobject]@{Png=$png;ScreenX=[int]$z.X;ScreenY=[int]$z.Y;W=$z.W;H=$z.H;Threshold=90;NeedsCapture=$false}
    }catch{[void](PanelMessage $_.Exception.Message 'Capture failed')}finally{$script:editorOpen=$wasEditor;$f.Show();$f.TopMost=$pin.Checked;RestoreEditorChain $hidden}
}
function ResolveImageRegion($condition){
    if(!$condition -or $condition.NeedsCapture){return}
    if($condition.PSObject.Properties['ScreenX'] -and $condition.PSObject.Properties['ScreenY']){return $condition}
    # Recover a V27 capture only when its original session is still identifiable.
    try{
        $p=@(Players|Where-Object {$_.Id -eq $condition.WindowPid -and $_.H.ToInt64().ToString() -eq [string]$condition.WindowHandle})|Select-Object -First 1
        if(!$p -or !$condition.WindowStarted -or (Get-Process -Id $p.Id -ErrorAction Stop).StartTime.ToUniversalTime().Ticks.ToString() -ne [string]$condition.WindowStarted){return}
        $r=GetClientFrame $p.H;if(!$r -or $r.W -ne $condition.ClientW -or $r.H -ne $condition.ClientH){return}
        [pscustomobject]@{Png=$condition.Png;ScreenX=($r.X+[int]($r.W*[double]$condition.X));ScreenY=($r.Y+[int]($r.H*[double]$condition.Y));W=$condition.W;H=$condition.H;Threshold=$condition.Threshold;NeedsCapture=$false}
    }catch{return}
}
function MatchCondition($condition){
    $c=ResolveImageRegion $condition;if(!$c){throw 'Old capture: replace image once to save its screen location.'}
    $x=[int]$c.ScreenX;$y=[int]$c.ScreenY;$w=[int]$c.W;$h=[int]$c.H
    $v=[Windows.Forms.SystemInformation]::VirtualScreen
    if($w -le 0 -or $h -le 0 -or !$v.Contains([Drawing.Rectangle]::new($x,$y,$w,$h))){throw 'Captured region is off screen.'}
    if($script:controlBar -and $script:controlBar.Visible -and $script:controlBar.Bounds.IntersectsWith([Drawing.Rectangle]::new($x,$y,$w,$h))){throw 'Image region covered by floating controls. Move the control bar.'}
    $scores=[Img]::Compare([string]$c.Png,$x,$y,$w,$h)
    $similarity=$scores[0];$dimmed=($scores[1] -ge 3 -and $scores[2] -ge 60)
    $pt=ImageClickPoint $c
    [pscustomobject]@{Hit=($similarity -ge [double]$c.Threshold -and !$dimmed);Similarity=$similarity;Dimmed=$dimmed;BrightnessDrop=$scores[1];X=$pt.X;Y=$pt.Y}
}
function ImageClickPoint($guard){
    $c=ResolveImageRegion $guard;if(!$c){return}
    if($c.PSObject.Properties['ClickX'] -and $c.PSObject.Properties['ClickY']){return [pscustomobject]@{X=[int]$c.ClickX;Y=[int]$c.ClickY;Screen=$true}}
    [pscustomobject]@{X=([int]$c.ScreenX+[int]($c.W/2));Y=([int]$c.ScreenY+[int]($c.H/2));Screen=$true}
}

function GetSelectedPlayer { $a=@(Players);$i=$list.SelectedIndex; if($i -ge 0 -and $i -lt $list.Items.Count -and [string]$list.Items[$i] -match 'PID (\d+)'){ $id=[int]$Matches[1];$a|Where-Object {$_.Id -eq $id}|Select-Object -First 1 } }
function EditStepDialog([string]$existing='',[bool]$allowGroup=$true,$owner=$null){
    if(!$owner){$owner=$f}
    $previousEditor=$script:editorOpen
    $d=New-Object Windows.Forms.Form;$d.Text='Macro action';$d.ClientSize='420,650';$d.StartPosition='CenterParent';$d.FormBorderStyle='FixedDialog';$d.MaximizeBox=$false;$d.MinimizeBox=$false;$d.BackColor='#22242d';$d.ForeColor='White';$d.Font=$f.Font
    Add Label $d 'Action' 14 16 110 24|Out-Null
    $kindBox=Add ComboBox $d '' 150 12 255 28;$kindBox.DropDownStyle='DropDownList';[void]$kindBox.Items.AddRange([object[]]@('Image Detect','Point click','Double-click','Right-click','Hold mouse','Tap key','Hold key','Wait'));
    $keyLabel=Add Label $d 'Key' 14 54 110 24
    $keyBox=Add ComboBox $d '' 150 50 255 28;$keyBox.DropDownStyle='DropDownList';[void]$keyBox.Items.AddRange([object[]](@('Esc','Space','Enter','Tab','Shift','Ctrl','Alt','Up','Down','Left','Right')+(65..90|ForEach-Object{[string][char]$_})+(0..9|ForEach-Object{"$_"})+(1..12|ForEach-Object{"F$_"})));$keyBox.SelectedIndex=0
    $durationLabel=Add Label $d 'Click duration' 14 90 135 24;$duration=Num $d 150 86 0 86400000 1000 9;$duration.Width=125;$durationUnit=TimingUnits $d 282 86
    $gapLabel=Add Label $d 'Wait after' 14 126 135 24;$gap=Num $d 150 122 0 86400000 1000 9;$gap.Width=125;$gapUnit=TimingUnits $d 282 122
    $ctx=@{Point=$null;ImagePoint=$null;Guard=$null;Result=$null;Children=@();Thumb=$null}
    $countLabel=Add Label $d 'Repeat count' 14 350 135 24;$countNum=Num $d 150 346 1 100000 1
    $childrenLabel=Add Label $d 'If image matches (optional actions)' 14 382 390 22
    $childList=NewActionList $d 14 406 390 96
    $childAdd=Btn $d '+ Add action' 14 508 148 {$v=EditStepDialog '' $false $d;if($v){$ctx.Children=@(ListLines $childList)+@($v);FillActionList $childList $ctx.Children;$childList.SelectedIndex=$childList.Items.Count-1;& $update}}
    $childEdit=Btn $d 'Edit' 170 508 110 {$i=$childList.SelectedIndex;if($i -ge 0){$lines=@(ListLines $childList);$v=EditStepDialog $lines[$i] $false $d;if($v){$lines[$i]=$v;$ctx.Children=$lines;FillActionList $childList $lines;$childList.SelectedIndex=$i;& $update}}}
    $childRemove=Btn $d 'Remove' 288 508 116 {$i=$childList.SelectedIndex;if($i -ge 0){$lines=@(ListLines $childList);$ctx.Children=@(for($j=0;$j -lt $lines.Count;$j++){if($j -ne $i){$lines[$j]}});FillActionList $childList $ctx.Children;& $update}}
    $childList.Add_DoubleClick({$childEdit.PerformClick()});$childList.Add_Reordered({$ctx.Children=@(ListLines $childList)})
    $pointText=Add Label $d 'No point saved' 14 168 245 32
    $updatePoint={
        $pt=if($kindBox.SelectedIndex -eq 0){$ctx.ImagePoint}else{$ctx.Point}
        $pointText.Text=if($pt){"Click: $($pt.X), $($pt.Y)"}else{'No click point saved'}
        $pick.Text=if($pt){'Move circle'}else{'Place circle'}
        $pick.Enabled=($kindBox.SelectedIndex -ne 0 -or $null -ne $ctx.ImagePoint)
    }
    $pick=Btn $d 'Place circle' 270 162 135 {
        $isImage=$kindBox.SelectedIndex -eq 0;$initial=if($isImage){$ctx.ImagePoint}else{$ctx.Point}
        $q=PickPoint $d $initial;if($q){if($isImage){$ctx.ImagePoint=$q}else{$ctx.Point=$q;$ctx.Thumb=$q.Thumb};& $updatePoint}
    }
    $preview=Add PictureBox $d '' 14 205 115 75;$preview.SizeMode='Zoom'
    $imageLabel=Add Label $d 'No image captured' 140 205 265 25
    $matchLabel=Add Label $d 'Match %' 140 237 100 24;$matchNum=Num $d 245 233 60 100 90
    $showPreview={if($preview.Image){$preview.Image.Dispose();$preview.Image=$null};if($ctx.Guard -and (Test-Path -LiteralPath $ctx.Guard.Png)){$im=[Drawing.Image]::FromFile($ctx.Guard.Png);try{$preview.Image=New-Object Drawing.Bitmap($im)}finally{$im.Dispose()};$imageLabel.Text=if(ResolveImageRegion $ctx.Guard){'Image and screen location saved'}else{'Replace old capture once'}}else{$imageLabel.Text='No image captured'}}
    $captureStep=Btn $d 'Capture / replace image' 140 265 265 {$q=CaptureActionImage $d;if($q){$ctx.Guard=$q;$ctx.ImagePoint=ImageClickPoint $q;& $showPreview;& $updatePoint}}
    $testStep=Btn $d 'Test image' 140 303 265 {
        if(!$ctx.Guard){$err.Text='Capture an image first.';return};$ctx.Guard.Threshold=[int]$matchNum.Value
        $hidden=@(HideEditorChain $d);$f.Hide();try{Start-Sleep -Milliseconds 150;$q=MatchCondition $ctx.Guard;$err.Text=('Score {0:N1}% - {1}' -f $q.Similarity,$(if($q.Dimmed){'DIMMED - SKIP'}elseif($q.Hit){'MATCH'}else{'NO MATCH'}))}catch{$err.Text=$_.Exception.Message}finally{$f.Show();RestoreEditorChain $hidden}
    }
    $err=Add Label $d '' 14 550 390 42;$err.ForeColor='#ffb454'
    $save=Btn $d 'Save action' 14 608 190 {
        try{
            $k=$kindBox.SelectedIndex
            $ms=TimingMs $duration $durationUnit 1;$g=if($k -eq 7){0}else{TimingMs $gap $gapUnit}
            if($k -eq 0){if(!$ctx.Guard){throw 'Capture an image first.'};$guard=ResolveImageRegion $ctx.Guard;if(!$guard){throw 'Replace the old capture once.'};$guard.Threshold=[int]$matchNum.Value;if($ctx.ImagePoint){$guard|Add-Member -NotePropertyMembers @{ClickX=[int]$ctx.ImagePoint.X;ClickY=[int]$ctx.ImagePoint.Y} -Force};$encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($guard|ConvertTo-Json -Compress)));$line="Guard $encoded ClickMatch $ms";if($ctx.Children.Count){$line='Group '+(EncodeAction @{Guard=$guard;Children=@($ctx.Children);DefaultMs=$ms;DefaultGap=$g;DefaultCount=[int]$countNum.Value});[void](ParseStep $line);$ctx.Result=$line;$d.DialogResult='OK';$d.Close();return}}
            elseif($k -ge 1 -and $k -le 4){if(!$ctx.Point){throw 'Place a circle first.'};$word=@('','ClickScreen','DoubleClickScreen','RightClickScreen','HoldClickScreen')[$k];$line="$word $($ctx.Point.X) $($ctx.Point.Y) $ms"}
            elseif($k -in @(5,6)){$line="$($keyBox.Text) $ms"}else{$line="Wait $ms";$g=0}
            $line="Gap $g $line";if($k -ne 7){$line="Repeat $([int]$countNum.Value) $line"};if($k -in @(1,2,3,4) -and $ctx.Thumb){$line='Thumb '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes([string]$ctx.Thumb))+' '+$line};[void](ParseStep $line);$ctx.Result=$line;$d.DialogResult='OK';$d.Close()
        }catch{$err.Text=$_.Exception.Message}
    };$save.BackColor='#2e8b57';$cancel=Btn $d 'Cancel' 214 608 190 {$d.DialogResult='Cancel';$d.Close()};$d.CancelButton=$cancel
    $update={
        $k=$kindBox.SelectedIndex;$keyLabel.Visible=$keyBox.Visible=($k -in @(5,6))
        $pointText.Visible=$pick.Visible=($k -ge 0 -and $k -le 4);& $updatePoint
        foreach($c in @($preview,$imageLabel,$matchLabel,$matchNum,$captureStep,$testStep)){$c.Visible=($k -eq 0)}
        $showChildren=($k -eq 0 -and $allowGroup);foreach($ctrl in @($childrenLabel,$childList,$childAdd,$childEdit,$childRemove)){$ctrl.Visible=$showChildren};if($showChildren){$d.ClientSize=[Drawing.Size]::new(420,650);$err.Top=550;$save.Top=$cancel.Top=608}else{$d.ClientSize=[Drawing.Size]::new(420,490);$err.Top=392;$save.Top=$cancel.Top=446};$countLabel.Visible=$countNum.Visible=($k -ne 7);$durationLabel.Visible=$duration.Visible=$durationUnit.Visible=$true
        $defaultClick=($k -ne 0 -or !$ctx.Children.Count);$duration.Enabled=$durationUnit.Enabled=$gap.Enabled=$gapUnit.Enabled=$countNum.Enabled=$defaultClick;$pick.Enabled=$pick.Enabled -and $defaultClick
        $durationLabel.Text=if($k -eq 7){'Wait duration'}elseif($k -in @(5,6)){'Key duration'}else{'Click duration'}
        $gapLabel.Visible=$gap.Visible=$gapUnit.Visible=($k -ne 7)
    }
    $kindBox.Add_SelectedIndexChanged($update);$kindBox.SelectedIndex=0
    if($existing){try{$a=ParseStep $existing;$duration.Value=$a.Ms;$gap.Value=$a.Gap;$countNum.Value=$a.Count
        $kindBox.SelectedIndex=if($a.Guard){0}else{switch($a.Kind){'key'{if($a.Ms -le 150){5}else{6}}'click'{1}'doubleclick'{2}'rightclick'{3}'holdclick'{4}'wait'{7}}}
        if($a.Kind -eq 'key'){if(!$keyBox.Items.Contains($a.Key)){[void]$keyBox.Items.Add($a.Key)};$keyBox.SelectedItem=$a.Key}
        if($a.Location -eq 'screen'){$ctx.Point=[pscustomobject]@{X=$a.X;Y=$a.Y;Screen=$true};$ctx.Thumb=$a.Thumb;$pointText.Text="Point: $($a.X), $($a.Y)"}
        if($a.Guard){$ctx.Guard=$a.Guard;$ctx.ImagePoint=ImageClickPoint $a.Guard;$matchNum.Value=$a.Guard.Threshold;& $showPreview};if($a.Kind -eq 'group'){$ctx.Children=@($a.Children);$duration.Value=$a.DefaultMs;$gap.Value=$a.DefaultGap;$countNum.Value=$a.DefaultCount;FillActionList $childList $ctx.Children}
    }catch{$err.Text='Old action needs editing.'}}
    & $update;$script:editorOpen=$true;SyncClickMarkers;try{$d.TopMost=$f.TopMost;[Ui]::Window($d);[void]$d.ShowDialog($owner);return $ctx.Result}finally{$script:editorOpen=$previousEditor;if($preview.Image){$preview.Image.Dispose()};$d.Dispose();SyncClickMarkers}
}
# Macro page. One library, one sequence, one set of run controls.
Add Label $p2 'My macros' 10 10 520 23|Out-Null
$macroPick=Add ComboBox $p2 '' 10 36 294 28;$macroPick.DropDownStyle='DropDownList'
$newMacro=Btn $p2 'New' 310 32 70 { $n=(PanelInput 'Name for this macro:' 'New macro' 'New macro');if(!$n.Trim()){return};[void]$script:macros.Add((MacroRecord $n.Trim()));ReloadMacroList ($script:macros.Count-1);SaveMacros }
$copyMacro=Btn $p2 'Copy' 384 32 70 { $m=CurrentMacro;if(!$m){return};$n=(PanelInput 'Name for the copy:' 'Copy macro' ($m.Name+' copy'));if(!$n.Trim()){return};$copy=$m|ConvertTo-Json -Depth 12|ConvertFrom-Json;$copy.Name=$n.Trim();[void]$script:macros.Add($copy);ReloadMacroList ($script:macros.Count-1);SaveMacros }
$renameMacro=Btn $p2 'Rename' 458 32 72 {$m=CurrentMacro;if(!$m){return};$n=(PanelInput 'New name:' 'Rename macro' $m.Name);if($n.Trim()){$i=$macroPick.SelectedIndex;$m.Name=$n.Trim();ReloadMacroList $i;SaveMacros}}
$deleteMacro=Btn $p2 'Delete macro' 10 72 126 {$i=$macroPick.SelectedIndex;if($i -ge 0 -and (PanelMessage 'Delete this saved macro?' 'Confirm' 'YesNo') -eq 'Yes'){$script:macros.RemoveAt($i);ReloadMacroList ($i-1);SaveMacros}}
Add Label $p2 'Wait between passes' 10 118 180 24|Out-Null;$repeatNum=Num $p2 194 114 0 86400000 1000 9;$repeatUnit=UnitBox $p2 290 114 @('seconds','minutes','hours','milliseconds');$repeatUnit.SelectedIndex=3
$exportMacro=Btn $p2 'Export' 142 72 120 {ExportMacroConfig}
$importMacro=Btn $p2 'Import' 268 72 120 {ImportMacroConfig}
$infiniteCycles=Add CheckBox $p2 'Repeat forever' 10 146 150 24;$infiniteCycles.Checked=$true
Add Label $p2 'Stop after' 178 148 90 24|Out-Null;$cycleLimit=Num $p2 270 144 1 1000000 10
Add Label $p2 'Actions  (Ctrl/Shift+click picks several, drag to move, Del removes)' 10 176 520 24|Out-Null
$stepList=NewActionList $p2 10 202 520 240;$stepList.SelectionMode='MultiExtended'
$addStep=Btn $p2 '+ Action' 10 450 90 {$line=EditStepDialog;if($line){$l=@(CurrentSteps);$l+=@($line);WriteSteps $l;RefreshSteps;$stepList.SelectedIndex=$l.Count-1}}
$editStep=Btn $p2 'Edit' 104 450 78 {$picked=@($stepList.SelectedIndices);if($picked.Count -gt 1){SetMacroStatus 'Select just one action to edit.';return};$l=@(CurrentSteps);if($picked.Count){$i=$picked[0];$kind='';try{$kind=(ParseStep $l[$i]).Kind}catch{};if($kind -eq 'recording'){EditRecording $i;return};$line=EditStepDialog $l[$i];if($line){$l[$i]=$line;WriteSteps $l;RefreshSteps;$stepList.SelectedIndex=$i}}}
$copyStep=Btn $p2 'Copy' 186 450 78 {
    $picked=@($stepList.SelectedIndices);if(!$picked.Count){return};$all=@(CurrentSteps);$end=$picked[-1]
    $copies=@(foreach($i in $picked){$all[$i]})
    $result=New-Object Collections.ArrayList;for($j=0;$j -lt $all.Count;$j++){[void]$result.Add($all[$j]);if($j -eq $end){foreach($c in $copies){[void]$result.Add($c)}}}
    WriteSteps @($result.ToArray());RefreshSteps;for($j=1;$j -le $copies.Count;$j++){$stepList.SetSelected($end+$j,$true)}
}
$removeStep=Btn $p2 'Remove' 268 450 94 {
    $picked=@($stepList.SelectedIndices);if(!$picked.Count){return};$all=@(CurrentSteps)
    $kept=@(for($j=0;$j -lt $all.Count;$j++){if($picked -notcontains $j){$all[$j]}})
    WriteSteps $kept;RefreshSteps;if($kept.Count){$stepList.SelectedIndex=[Math]::Min($picked[0],$kept.Count-1)}
    SetMacroStatus "Removed $($picked.Count) action(s). Ctrl+Z brings them back."
}
$recordBtn=Btn $p2 'Record' 372 450 158 {StartRecording}
$script:recorder=$null;$script:recordBar=$null;$script:recordLabel=$null
function ConvertRecording($captured){
    $items=@($captured|Where-Object {!$_.Drag})
    for($i=0;$i -lt $items.Count;$i++){
        $item=$items[$i];$ms=[int][Math]::Max(50,[Math]::Min(86400000,$item.Up-$item.Down));$gap=500
        if($i+1 -lt $items.Count){$following=$items[$i+1];$lead=if($following.Mouse){250}else{0};$gap=[int][Math]::Max(0,[Math]::Min(86400000,$following.Down-$item.Up-$lead))}
        if($item.Mouse){$kind=if($item.Right){'rightclick'}elseif($ms -ge 350){'holdclick'}else{'click'}
            PointLine ([pscustomobject]@{Kind=$kind;Count=1;Gap=$gap;X=$item.X;Y=$item.Y;Ms=$ms}) $item.Thumb
        }else{"Gap $gap $($item.Key) $ms"}
    }
}
function RecordingLine($a){"Repeat $($a.Count) Gap $($a.Gap) Rec $(EncodeAction @{Name=[string]$a.Name;Events=@($a.Events)})"}
function GroupRecording($captured){
    $start=$captured[0].Down
    $events=@(foreach($item in $captured){
        $down=[long]($item.Down-$start)+150
        @{M=[bool]$item.Mouse;R=[bool]$item.Right;K=[string]$item.Key;X=[int]$item.X;Y=[int]$item.Y;D=$down;U=$down+[long][Math]::Max(50,$item.Up-$item.Down);T=[string]$item.Thumb}
    })
    RecordingLine @{Count=1;Gap=500;Name='Recording';Events=$events}
}
function SplitRecording($a){
    $captured=@(foreach($ev in $a.Events){[pscustomobject]@{Mouse=[bool]$ev.M;Right=[bool]$ev.R;Key=$ev.K;X=$ev.X;Y=$ev.Y;Thumb=$ev.T;Down=$ev.D;Up=$ev.U;Drag=$false}})
    $lines=@(ConvertRecording $captured);$lines[-1]=$lines[-1] -replace 'Gap \d+',"Gap $($a.Gap)"
    for($n=0;$n -lt $a.Count;$n++){$lines}
}
# Plays a recording on its own clock, so hold lengths, pauses and keys held together are kept.
function NewTimeline($a){
    $ops=@();$id=0;$end=0
    foreach($ev in $a.Events){
        $ops+=[pscustomobject]@{At=[long]$ev.D;Order=1;Down=$true;Id=$id;Ev=$ev}
        $ops+=[pscustomobject]@{At=[long]$ev.U;Order=0;Down=$false;Id=$id;Ev=$ev};$id++
        if($ev.U -gt $end){$end=$ev.U}
    }
    @{Ops=@($ops|Sort-Object At,Order,Id);Index=0;End=$end;Held=@{};Glide=$null;Aimed=-1;Watch=[Diagnostics.Stopwatch]::StartNew()}
}
function RunTimeline {
    $take=$script:timeline;$now=$take.Watch.Elapsed.TotalMilliseconds
    if($take.Index -ge $take.Ops.Count){
        if($now -lt $take.End){return}
        ReleaseHeld;$script:timeline=$null;$script:markerInputHidden=$false;SyncClickMarkers;$script:phase='Step';$script:due=(Get-Date).AddMilliseconds($script:actionGap);return
    }
    $op=$take.Ops[$take.Index];$ev=$op.Ev
    if($op.Down -and $ev.M -and $take.Aimed -ne $take.Index -and ($op.At-$now) -le 300){
        $from=[Windows.Forms.Cursor]::Position;$take.Aimed=$take.Index
        $take.Glide=@{X=$from.X;Y=$from.Y;DX=[int]$ev.X-$from.X;DY=[int]$ev.Y-$from.Y;Start=$now;Stop=[Math]::Max($now+1,$op.At-40)}
    }
    if($take.Glide){
        $path=$take.Glide;$part=[Math]::Min(1.0,($now-$path.Start)/($path.Stop-$path.Start));$ease=$part*$part*(3-2*$part)
        [W]::MovePointer([int][Math]::Round($path.X+$path.DX*$ease),[int][Math]::Round($path.Y+$path.DY*$ease))
        if($part -ge 1){$take.Glide=$null}
    }
    if($now -lt $op.At){return}
    $take.Glide=$null;$take.Index++
    if(!$op.Down){if($take.Held.ContainsKey($op.Id)){SendRelease $take.Held[$op.Id];$take.Held.Remove($op.Id)};return}
    if($ev.M){
        if($script:controlBar -and $script:controlBar.Visible -and $script:controlBar.Bounds.Contains([int]$ev.X,[int]$ev.Y)){$script:lastIssue='A recorded click was under the floating bar and was skipped.';return}
        [W]::MovePointer([int]$ev.X,[int]$ev.Y)
        $press=if($ev.R){8}else{2};$take.Held[$op.Id]=@{Kind='mouse';Up=$(if($ev.R){16}else{4})}
        [W]::mouse_event([uint32]$press,0,0,0,[UIntPtr]::Zero)
    }else{
        $vk=KeyOf $ev.K;$scan=[W]::MapVirtualKey([uint32]$vk,0);$flags=if($vk -in @(33,34,35,36,37,38,39,40,45,46)){1}else{0}
        $take.Held[$op.Id]=@{Kind='key';VK=$vk;Scan=$scan;Flags=$flags}
        [W]::keybd_event([byte]$vk,[byte]$scan,[uint32]$flags,[UIntPtr]::Zero)
    }
}
function EditRecording([int]$index){
    $all=@(CurrentSteps);$a=ParseStep $all[$index];$oldEditor=$script:editorOpen;$script:editorOpen=$true;SyncClickMarkers
    $box=New-Object Windows.Forms.Form
    try{
        $box.Text='Edit recording';$box.ClientSize='420,268';$box.StartPosition='CenterParent';$box.FormBorderStyle='FixedDialog';$box.MaximizeBox=$false;$box.MinimizeBox=$false;$box.ShowInTaskbar=$false;$box.TopMost=$f.TopMost;$box.Font=$f.Font
        $null=Add Label $box 'Name' 14 18 130 24;$name=Add TextBox $box $a.Name 150 14 256 28;$name.MaxLength=60
        $null=Add Label $box 'Repeat times' 14 56 130 24;$times=Num $box 150 52 1 1000 ([Math]::Min(1000,$a.Count))
        $null=Add Label $box 'Wait after (ms)' 14 94 130 24;$after=Num $box 150 90 0 86400000 $a.Gap
        $null=Add Label $box 'Split it to edit single clicks or keys. Keys held together then play one at a time.' 14 128 392 40
        $split=Btn $box 'Split into separate actions' 14 172 392 {};$split.DialogResult='Yes'
        $ok=Btn $box 'Save' 14 220 190 {};$ok.DialogResult='OK';$ok.BackColor='#2e8b57';$no=Btn $box 'Cancel' 216 220 190 {};$no.DialogResult='Cancel'
        $box.AcceptButton=$ok;$box.CancelButton=$no;[Ui]::Window($box)
        $answer=$box.ShowDialog($f);if($answer -eq 'Cancel'){return}
        $a.Name=if($name.Text.Trim()){$name.Text.Trim()}else{'Recording'};$a.Count=[int]$times.Value;$a.Gap=[int]$after.Value
        $new=if($answer -eq 'Yes'){@(SplitRecording $a)}else{@(RecordingLine $a)}
        $result=@(for($j=0;$j -lt $all.Count;$j++){if($j -eq $index){$new}else{$all[$j]}})
        if($result.Count -gt 5000){throw 'Too many actions. Lower Repeat times before splitting.'}
        WriteSteps $result;RefreshSteps;for($j=0;$j -lt $new.Count;$j++){$stepList.SetSelected($index+$j,$true)}
    }catch{PanelError $_.Exception.Message}finally{$box.Dispose();$script:editorOpen=$oldEditor;SyncClickMarkers}
}
$script:timeline=$null
function StartRecording {
    if($script:on -or $script:editorOpen){return}
    if(!(CurrentMacro)){SetMacroStatus 'Create or choose a macro first.';return}
    $script:editorOpen=$true;SyncClickMarkers
    try{
        if(!$script:recordBar){
            $bar=New-Object FloatingControls;$bar.Text='Recording';$bar.ClientSize='286,70';$bar.FormBorderStyle='FixedToolWindow';$bar.ControlBox=$false;$bar.StartPosition='Manual';$bar.ShowInTaskbar=$false;$bar.TopMost=$true;$bar.Font=$f.Font
            $script:recordLabel=Add Label $bar '' 8 4 270 24
            $stopButton=Btn $bar 'Stop recording (F8)' 8 30 270 {StopRecording};$stopButton.BackColor='#86434a'
            [Ui]::Window($bar);$script:recordBar=$bar
        }
        $script:recordLabel.Text='Recording: 0 actions';$script:recordBar.Location=$f.Location
        $f.Hide();$script:recordBar.Show()
        $script:recorder=[InputRecorder]::new($snipPath,$script:recordBar);$script:recorder.Start()
    }catch{$script:recorder=$null;$script:editorOpen=$false;RestoreDashboard;PanelError ('Could not start recording: '+$_.Exception.Message)}
}
function StopRecording {
    $rec=$script:recorder;if(!$rec){return};$script:recorder=$null;$message=''
    try{
        $rec.Stop();$drags=@($rec.Events|Where-Object {$_.Drag}).Count
        $captured=@($rec.Events|Where-Object {!$_.Drag})
        $new=@(if($captured.Count -gt 1){GroupRecording $captured}elseif($captured.Count){ConvertRecording $captured});foreach($line in $new){[void](ParseStep $line)}
        if($new.Count){WriteSteps (@(CurrentSteps)+$new)}
        $message=if($new.Count){"Recorded $($captured.Count) inputs as one action. Edit renames or splits it."}else{'Nothing was recorded.'}
        if($drags){$message+=" $drags drag(s) skipped."}
    }catch{$message='Recording failed: '+$_.Exception.Message}
    finally{$rec.Dispose();$script:recordBar.Hide();$script:editorOpen=$false;RestoreDashboard;RefreshSteps;SyncClickMarkers;SetMacroStatus $message}
}
$markerTimer=New-Object Windows.Forms.Timer;$markerTimer.Interval=350
$markerTimer.Add_Tick({if($stepList.Dragging){return};$markerTimer.Stop();RebuildClickMarkers})
$stepList.Add_Reordered({if(!$script:on){WriteSteps @(ListLines $stepList);$markerTimer.Stop();$markerTimer.Start()}})
$runOnce=Btn $p2 'Run once' 10 496 160 {StartMacro $true};$runMacro=Btn $p2 'Start repeating (F6)' 176 496 220 {if($script:paused){ResumeMacro}else{StartMacro $false}};$runMacro.BackColor='#2e8b57';$stopMacro=Btn $p2 'Stop (F8)' 402 496 128 {Stop1};$stopMacro.BackColor='#86434a';$stopMacro.Enabled=$false
$macroStatus=Add Label $p2 'Saved automatically. Use Run once to test.' 10 534 520 32;$macroStatus.ForeColor='#9ad1ff'
$macroPick.Add_SelectedIndexChanged({if(!$script:editing -and !$script:on){UpdateMacroEditor;SaveMacros}})
$repeatNum.Add_ValueChanged({EditSetting});$repeatUnit.Add_SelectedIndexChanged({EditSetting})
$infiniteCycles.Add_CheckedChanged({EditSetting});$cycleLimit.Add_ValueChanged({EditSetting})
$stepList.Add_DoubleClick({if($editStep.Enabled){$editStep.PerformClick()}})
$stepList.Add_KeyDown({param($sender,$e)
    $hit=$true
    if($e.KeyCode -eq 'Delete'){$removeStep.PerformClick()}
    elseif($e.KeyCode -eq 'Return'){$editStep.PerformClick()}
    elseif($e.Control -and $e.KeyCode -eq 'D'){$copyStep.PerformClick()}
    elseif($e.Control -and $e.KeyCode -eq 'Z'){UndoSteps}
    elseif($e.Control -and $e.KeyCode -eq 'A'){$stepList.SelectAll()}
    elseif($e.Control -and $e.KeyCode -eq 'Up'){$stepList.MoveBy(-1)}
    elseif($e.Control -and $e.KeyCode -eq 'Down'){$stepList.MoveBy(1)}
    else{$hit=$false}
    if($hit){$e.Handled=$true;$e.SuppressKeyPress=$true}
})
$layoutBtn=Btn $p2 'Edit Layout' 398 72 132 {EditMacroLayout}
$tip=New-Object Windows.Forms.ToolTip
$tip.SetToolTip($recordBtn,'Record your clicks and keys into this macro. F8 stops.')
$tip.SetToolTip($runOnce,'Play the action list one time. Good for testing.')
$tip.SetToolTip($copyStep,'Duplicate the selected action (Ctrl+D)')
$tip.SetToolTip($removeStep,'Remove the selected action (Del). Ctrl+Z brings it back.')
$tip.SetToolTip($layoutBtn,'Move and resize every click and image area at once')
$tip.SetToolTip($exportMacro,'Save this macro as a ZIP you can share')

# ---- Shared macro markers and legacy clicker migration
$script:clickMarkers=New-Object Collections.ArrayList
$script:markerInputHidden=$false
function ClearClickMarkers {
    foreach($marker in $script:clickMarkers){$marker.Dispose()}
    $script:clickMarkers.Clear()
}
function SyncClickMarkers {
    $show=(!$script:on -and $f.Visible -and !$script:editorOpen -and !$script:markerInputHidden -and $tabs.SelectedTab -eq $p2)
    foreach($marker in $script:clickMarkers){if($show){if(!$marker.Visible){$marker.Show()}}else{$marker.Hide()}}
}
function MarkerLines($lines){foreach($line in @($lines)){try{$a=ParseStep $line;if($a.Kind -eq 'group'){MarkerLines $a.Children}else{$line}}catch{$line}}}
function RebuildClickMarkers {
    ClearClickMarkers
    $i=0
    foreach($line in @(MarkerLines @(CurrentSteps))){$i++;try{
        $a=ParseStep $line;$pt=$null
        if($a.Kind -in @('click','doubleclick','rightclick','holdclick')){
            if($a.Guard){$pt=ImageClickPoint $a.Guard}elseif($a.Location -eq 'screen'){$pt=$a}
        }
        if($pt){[void]$script:clickMarkers.Add([ClickMarker]::new($i,[int]$pt.X,[int]$pt.Y))}
    }catch{}}
    SyncClickMarkers
}
$pinConfig=Join-Path $data 'pin-v35.json'
$clickConfig=Join-Path $data 'clicker-v28.json'
function SavePin {try{[IO.File]::WriteAllText($pinConfig,([pscustomobject]@{TopMost=$pin.Checked}|ConvertTo-Json -Compress))}catch{SetMacroStatus $_.Exception.Message}}
function ImportClicker {
    if($script:clickerImported -or !$script:macroWritable){return}
    $source=$clickConfig;if(!(Test-Path $source)){$source=Join-Path $data 'clicker-v25.json'}
    if(!(Test-Path $source)){$script:clickerImported=$true;return}
    try{
        $db=Get-Content -LiteralPath $source -Raw|ConvertFrom-Json -ErrorAction Stop
        $defaultHold=1000;$defaultGap=1000
        if($db.PSObject.Properties['Hold']){$defaultHold=[int]$db.Hold};if($db.PSObject.Properties['Gap']){$defaultGap=[int]$db.Gap}
        $ci=[Globalization.CultureInfo]::InvariantCulture
        $lines=@(foreach($pt in @($db.Points)){if(!$pt){continue}
            $h=$defaultHold;$g=$defaultGap;if($pt.PSObject.Properties['Hold']){$h=[int]$pt.Hold};if($pt.PSObject.Properties['Gap']){$g=[int]$pt.Gap}
            $h=[Math]::Max(1,[Math]::Min(86400000,$h));$g=[Math]::Max(0,[Math]::Min(86400000,$g))
            $word=if($pt.Screen){'ClickScreen'}else{'ClickPoint'}
            $x=([double]$pt.X).ToString('R',$ci);$y=([double]$pt.Y).ToString('R',$ci)
            "Gap $g $word $x $y $h"
        })
        if($lines.Count){$name='Auto Clicker (imported)';$n=2;while(@($script:macros|Where-Object {$_.Name -eq $name}).Count){$name="Auto Clicker (imported $n)";$n++}
            $delay=1000;if($db.PSObject.Properties['Delay']){$delay=[Math]::Max(0,[Math]::Min(86400000,[double]$db.Delay))}
            [void]$script:macros.Add((MacroRecord $name $delay 3 $true $lines))
        }
        $script:clickerImported=$true
    }catch{SetMacroStatus ('Could not import old click points: '+$_.Exception.Message)}
}
function CapturePointThumb([int]$x,[int]$y){
    try{$v=[Windows.Forms.SystemInformation]::VirtualScreen;if(!$v.Contains($x,$y)){return};$r=[Drawing.Rectangle]::Intersect($v,[Drawing.Rectangle]::new($x-48,$y-32,96,64));$png=Join-Path $snipPath ([guid]::NewGuid().ToString('N')+'.png');[Img]::Save($png,$r.X,$r.Y,$r.Width,$r.Height);return $png}catch{return}
}
function DragClickPoint($initial=$null) {
    $wasEditor=$script:editorOpen;$script:editorOpen=$true;$f.Hide();$o=$null;$confirm=$null;$positionTimer=$null
    try{$r=[Windows.Forms.Screen]::FromPoint([Windows.Forms.Cursor]::Position).WorkingArea
        $o=New-Object Windows.Forms.Form;$o.FormBorderStyle='None';$o.StartPosition='Manual';$o.Size='44,44';$o.Location=New-Object Drawing.Point(($r.X+[int]($r.Width/2)-22),($r.Y+[int]($r.Height/2)-22));if($initial -and $initial.Screen){$o.Location=[Drawing.Point]::new(([int]$initial.X-22),([int]$initial.Y-22))};$o.TopMost=$true;$o.ShowInTaskbar=$false;$o.BackColor='Red';$o.Opacity=0.75;$o.KeyPreview=$true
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
        $thumb=CapturePointThumb $x $y
        [pscustomobject]@{X=[int]$x;Y=[int]$y;Screen=$true;Thumb=$thumb}
    }catch{SetMacroStatus $_.Exception.Message}finally{if($positionTimer){$positionTimer.Stop();$positionTimer.Dispose()};if($confirm){$confirm.Dispose()};if($o){$o.Dispose()};$f.Show();$f.TopMost=$pin.Checked;$f.Activate();$script:editorOpen=$wasEditor;SyncClickMarkers}
}
try{
    $pinSource=$pinConfig;if(!(Test-Path $pinSource)){$pinSource=$clickConfig};if(!(Test-Path $pinSource)){$pinSource=Join-Path $data 'clicker-v25.json'}
    if(Test-Path $pinSource){$pinDb=Get-Content -LiteralPath $pinSource -Raw|ConvertFrom-Json;if($pinDb.PSObject.Properties['TopMost']){$pin.Checked=[bool]$pinDb.TopMost}}
}catch{SetMacroStatus 'Could not load pin preference.'}
$pin.Add_CheckedChanged({SavePin})
$tabs.Add_SelectedIndexChanged({SyncClickMarkers})
$f.Add_VisibleChanged({SyncClickMarkers})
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
  if((PanelMessage "Schedule shutdown on $($when.ToString('f'))? Save your work first." 'Confirm' 'YesNo') -ne 'Yes'){return}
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
2. **Play:** tick the accounts you want and click **Play selected**. Confirm in the console window. Your games tile themselves automatically.
3. **Games already running?** Do not start a new batch unless you intend to close the current games. Everything in the panel still works on them.

## Saved games
- Click **Add game**, paste a public game link or Place ID, and name it. Existing account game IDs are imported on first use.
- Choose **All selected accounts play one public game**, pick a favorite, tick accounts and press **Play selected**. Their individual defaults are not overwritten. Switching launches a new batch after confirmation.
- Use **Edit / rename** or **Remove game** to manage favorites. To keep different games per account, choose the first play mode.

## Private server
- Click **Add** in the private server library, type a name, then paste the full Roblox private server link.
- Pick it in the box, choose **All selected accounts join one private server**, then **Play selected**.
- Every account must be allowed to join (the server owner sets that). Links are stored encrypted for your Windows user.

## Windows tab
- Lists every running game with its memory use. **Focus**, **Minimize all** or **Close** them.
- **Auto-arrange** tiles the windows: 1 = full screen, 2 = side by side, 3 = one big + two stacked, 4 or more = grid.
> Turn off in-game fullscreen (**F11**) or the windows cannot be moved.

## Macros
- Choose a macro or click **New**. Use **+ Action** to combine point clicks, image-based clicks, keys and waits.
- Double-click an action to edit timing or use **Move circle** to adjust the saved click location. For an image action, the verification region stays fixed; **Capture / replace image** changes the reference region and resets the click to its center.
- Numbered circles show the click positions and hide during image checks and mouse input. Image actions check color similarity and automatically skip consistently dimmed regions.
- **Run once** tests a pass; **Start repeating** repeats it. **F8** stops. Keep the target visible and clear of the dashboard. A sent click is not proof the application acted on it.
- Old standalone Auto Clicker points import into a saved macro once. Old relative points may need repositioning. The original files remain unchanged.

## Updates
- The Updates tab checks the private GitHub main branch. Stop input and close the launcher console before installing or rolling back. Personal data is stored separately.

## Shutdown
- Pick a time and click **Schedule shutdown**. **Cancel shutdown** undoes it. It still works if you close the panel.

## Hotkeys
- **F6** start / pause / resume the selected macro
- **F8** emergency stop, or stops a recording
- **Record** saves your clicks and keys as one action with their timing. **Edit** renames, repeats or splits it. Drags and mouse paths are not recorded. Never type passwords while recording.
- In the action list: **Enter** edits, **Del** removes, **Ctrl+D** duplicates, **Ctrl+Z** undoes.
- **Ctrl+click** or **Shift+click** picks several actions (**Ctrl+A** all). Drag or **Ctrl+Up/Down** moves them together.

## Troubleshooting
- **Windows tab is empty:** check the process and game-window counts. Open or restore a desktop Roblox game and click Refresh games. The list also refreshes every 2 seconds when inputs are not held.
- **Clicks or keys do nothing:** Roblox must not run as administrator and its window must be visible.
- **Click misses the spot:** edit the action and pick its point again.
- **Image never matches:** test the capture. Use Edit Layout to move or resize detection regions; recapture if the game's appearance changes.
- **Floating controls:** drag the title bar away from click and image regions. Pause restores the dashboard; Resume collapses it.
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
  }catch{$acc.Items.Clear();$script:accountKeys=@();$script:accountGames=@();$status.Text=('Could not read account list: '+$_.Exception.Message)}
}
$script:launcherProcess=$null
$script:managingAccounts=$false
$script:accountStamp=$null
function AccountStamp {
    $db=Join-Path $data 'accounts-edge-v13.json'
    if(Test-Path -LiteralPath $db){$info=Get-Item -LiteralPath $db -ErrorAction Stop;return "$($info.LastWriteTimeUtc.Ticks):$($info.Length)"};return 'missing'
}
function RefreshAccountChanges {
    try{
        $stamp=AccountStamp
        if($stamp -ne $script:accountStamp){LoadAcc;$script:accountStamp=$stamp}
        if($script:managingAccounts -and $script:launcherProcess -and $script:launcherProcess.HasExited){
            $script:managingAccounts=$false;LoadAcc;$script:accountStamp=AccountStamp
            $f.WindowState='Normal';$f.TopMost=$pin.Checked;$f.Activate()
            if($script:launcherProcess.ExitCode -ne 0){$status.Text='Account manager exited with an error. Check its console message or launcher-v20.log in LocalAppData.'}
        }
    }catch{$status.Text=('Could not refresh accounts: '+$_.Exception.Message)}
}
function Launcher($arg) { if(!(Test-Path -LiteralPath $bat)){ $status.Text='Roblox Tool.bat is missing.'; return $false }
  if($script:launcherProcess -and !$script:launcherProcess.HasExited){$status.Text='Close the open launcher console first.';return $false}
  if(!$arg){$arg='/launcher'}; $script:launcherProcess=Start-Process -FilePath $bat -ArgumentList $arg -PassThru -ErrorAction Stop; return $true }
Btn $p0 'Select all / none' 10 158 170 { $check=$acc.CheckedIndices.Count -lt $acc.Items.Count; for($i=0;$i -lt $acc.Items.Count;$i++){ $acc.SetItemChecked($i,$check) } } | Out-Null
Btn $p0 'Reload list' 186 158 170 {LoadAcc;LoadGames;LoadServers} | Out-Null
Btn $p0 'Manage accounts' 362 158 168 {try{if($script:on){Stop1};if(Launcher $null){$script:managingAccounts=$true;$f.WindowState='Minimized';$status.Text='Use the account manager console. The list refreshes automatically.'}}catch{PanelError ('Could not open account manager: '+$_.Exception.Message)}} | Out-Null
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
    if($value -match '^https://(?:www\.)?roblox\.com/games/([1-9][0-9]{0,19})(?:[/?#].*)?$' -and $value -notmatch '[?&]privateServerLinkCode='){return $Matches[1]}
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
        $script:gamesWritable=$true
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
    if(!$script:gamesWritable){PanelError 'Saved games file needs repair; original kept. Check the saved-games-v23.json file in LocalAppData.';return}
    $i=$gamePick.SelectedIndex;if($edit -and $i -lt 0){$status.Text='Choose a game to edit.';return}
    $oldName='';$oldId='';if($edit){$oldName=$script:games[$i].Name;$oldId=$script:games[$i].PlaceId}
    $url=(PanelInput 'Paste a public Roblox game URL or its numeric Place ID. Private invites belong in the private server library.' 'Saved public game' $oldId).Trim()
    if(!$url){return};$id=PublicPlaceId $url;if(!$id){PanelError 'Invalid public game link. Use roblox.com/games/123... or a Place ID.';return}
    for($j=0;$j -lt $script:games.Count;$j++){if($script:games[$j].PlaceId -eq $id -and (!$edit -or $i -ne $j)){$gamePick.SelectedIndex=$j;$status.Text='That game is already saved. Selected it for you.';$playMode.SelectedIndex=1;return}}
    if(!$oldName){$oldName='Game '+$id;if($url -match '/games/[0-9]+/([A-Za-z0-9_-]+)'){$oldName=$Matches[1].Replace('-',' ')}}
    if($oldName.Length -gt 80){$oldName=$oldName.Substring(0,80)}
    $name=(PanelInput 'Give the game a recognizable name.' 'Game name' $oldName).Trim()
    if(!$name){return};if($name.Length -gt 80 -or $name -match '[\x00-\x1f]'){PanelError 'Use a name of 1 to 80 characters.';return}
    $next=@(foreach($existing in $script:games){$existing});$record=[pscustomobject]@{Name=$name;PlaceId=$id}
    if($edit){$next[$i]=$record}else{$next+=@($record);$i=$next.Count-1}
    try{SaveGameLibrary $next;$script:games=$next;ReloadGames $i;$playMode.SelectedIndex=1;$status.Text=('Saved: '+$name)}catch{PanelError ('Could not save game: '+$_.Exception.Message)}
}
$addGame=Btn $p0 'Add game' 10 296 170 {EditSavedGame $false}
$editGame=Btn $p0 'Edit / rename' 186 296 170 {EditSavedGame $true}
$removeGame=Btn $p0 'Remove game' 362 296 168 {
    $i=$gamePick.SelectedIndex;if($i -lt 0){return}
    if((PanelMessage ('Remove '+$script:games[$i].Name+' from favorites? Account defaults will stay unchanged.') 'Remove game' 'YesNo') -ne 'Yes'){return}
    $next=@(for($j=0;$j -lt $script:games.Count;$j++){if($j -ne $i){$script:games[$j]}})
    try{SaveGameLibrary $next;$script:games=$next;ReloadGames $i;$status.Text='Game removed from favorites.'}catch{PanelError ('Could not remove game: '+$_.Exception.Message)}
}
Add Label $p0 'Private server library' 10 354 520 24 | Out-Null
$srv=Add ComboBox $p0 '' 10 380 330 28; $srv.DropDownStyle='DropDownList'
$servers=New-Object Collections.ArrayList
$script:serversWritable=$true
function ReloadSrv([int]$index=0){$srv.Items.Clear();foreach($server in $servers){[void]$srv.Items.Add([string]$server.name)};if($srv.Items.Count){$srv.SelectedIndex=[Math]::Max(0,[Math]::Min($index,$srv.Items.Count-1))}}
function LoadServers {
    try{
        $next=New-Object Collections.ArrayList
        if(Test-Path -LiteralPath $srvf){
            $raw=[IO.File]::ReadAllText($srvf).Trim()
            if($raw -and $raw -ne 'null'){
                $decoded=ConvertFrom-Json -InputObject $raw -ErrorAction Stop
                foreach($server in @($decoded)){if(!$server){continue};if(!$server.name -or !$server.link){throw 'Invalid private server record.'};[void]$next.Add(@{name=[string]$server.name;link=[string]$server.link})}
            }
        }
        $servers.Clear();foreach($server in $next){[void]$servers.Add($server)};$script:serversWritable=$true;ReloadSrv
    }catch{$script:serversWritable=$false;$status.Text=('Could not load private servers; original file kept: '+$_.Exception.Message)}
}
function SaveServers($items){
    if(!$script:serversWritable){throw 'Private server file could not be read. Original file kept.'}
    $tmp=$srvf+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
    try{
        [IO.File]::WriteAllText($tmp,(ConvertTo-Json -InputObject @($items) -Depth 5),[Text.UTF8Encoding]::new($false))
        if([IO.File]::Exists($srvf)){[IO.File]::Replace($tmp,$srvf,($srvf+'.bak'))}else{[IO.File]::Move($tmp,$srvf)}
    }finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function PanelPrivateUrl([string]$value){
    if(!$value){return};$value=$value.Trim();if($value.Length -gt 2048){return}
    if($value -match '^https://(?:www\.)?roblox\.com/share\?(?:code=([A-Za-z0-9_-]{1,256})&type=Server|type=Server&code=([A-Za-z0-9_-]{1,256}))$'){
        $code=if($Matches[1]){$Matches[1]}else{$Matches[2]};return ('https://www.roblox.com/share?code='+$code+'&type=Server')
    }
    if($value -match '^https://(?:www\.)?roblox\.com/games/([1-9][0-9]{0,19})(?:/[A-Za-z0-9_.%~-]*)?/?\?privateServerLinkCode=([A-Za-z0-9_-]{1,256})$'){return ('https://www.roblox.com/games/'+$Matches[1]+'?privateServerLinkCode='+$Matches[2])}
}
Btn $p0 'Add' 346 376 85 {
    try{
        $name=(PanelInput 'Name (e.g. My VIP server):' 'Add private server').Trim();if(!$name){return}
        $link=(PanelInput 'Paste the full Roblox private server invitation:' 'Add private server').Trim();if(!$link){return}
        $url=PanelPrivateUrl $link;if(!$url){throw 'Use an official Roblox private server invitation, not a public game link.'}
        $secret=ConvertTo-SecureString -String $url -AsPlainText -Force -ErrorAction Stop
        try{$encrypted=ConvertFrom-SecureString -SecureString $secret -ErrorAction Stop}finally{$secret.Dispose()}
        $record=@{name=$name;link=$encrypted};$next=@(foreach($server in $servers){$server});$next+=@($record)
        SaveServers $next;[void]$servers.Add($record);ReloadSrv ($servers.Count-1);$playMode.SelectedIndex=2;$status.Text=('Saved private server: '+$name)
    }catch{PanelError ('Could not save private server: '+$_.Exception.Message)}
} | Out-Null
Btn $p0 'Remove' 437 376 93 {
    $i=$srv.SelectedIndex;if($i -lt 0){return}
    if((PanelMessage ('Remove '+$servers[$i].name+'?') 'Remove private server' 'YesNo') -ne 'Yes'){return}
    try{$next=@(for($j=0;$j -lt $servers.Count;$j++){if($j -ne $i){$servers[$j]}});SaveServers $next;$servers.RemoveAt($i);ReloadSrv $i;$status.Text='Private server removed.'}catch{PanelError ('Could not remove private server: '+$_.Exception.Message)}
} | Out-Null
$modeHint=Add Label $p0 'Each checked account uses its own game. Choose another play mode to switch together.' 10 416 520 44
$playMode.Add_SelectedIndexChanged({
    $modeHint.Text=switch($playMode.SelectedIndex){1{'One public game for all checked accounts. This does not change their saved defaults.'} 2{'All checked accounts use the selected invitation. Each account needs permission.'} default{'Each checked account uses its own saved game.'}}
})
$gamePick.Add_SelectionChangeCommitted({$playMode.SelectedIndex=1})
$srv.Add_SelectionChangeCommitted({$playMode.SelectedIndex=2})
$play=Btn $p0 'Play selected' 10 468 520 {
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
function SendRelease($h){
    if($h.Kind -eq 'key'){[W]::keybd_event([byte]$h.VK,[byte]$h.Scan,[uint32]($h.Flags -bor 2),[UIntPtr]::Zero)}
    else{[W]::mouse_event([uint32]$h.Up,0,0,0,[UIntPtr]::Zero)}
}
function ReleaseHeld {
    if($script:timeline){foreach($id in @($script:timeline.Held.Keys)){SendRelease $script:timeline.Held[$id]};$script:timeline.Held.Clear()}
    $h=$script:held; $script:held=$null
    if($h){SendRelease $h}
}
function SetRunningUi([bool]$active){
    $f.TopMost=$pin.Checked;$newMacro.Enabled=!$active;$macroPick.Enabled=!$active;$importMacro.Enabled=!$active
    $recordBtn.Enabled=!$active;$stopMacro.Enabled=$active;$play.Enabled=!$active;UpdateMacroEditor;$runMacro.Text=if($script:paused){'Resume (F6)'}else{'Start repeating (F6)'};if($script:paused){$runMacro.Enabled=$true}
}
function ShowControlBar{
    if(!$script:controlBar){
        $bar=New-Object FloatingControls;$bar.Text='Roblox Tool';$bar.ClientSize='286,70';$bar.FormBorderStyle='FixedToolWindow';$bar.StartPosition='Manual';$bar.ShowInTaskbar=$false;$bar.TopMost=$true;$bar.MaximizeBox=$false;$bar.MinimizeBox=$false
        $bar.BackColor='#22242d';$bar.ForeColor='White';$bar.Font=$f.Font
        $script:barStatus=Add Label $bar 'Running' 8 4 270 24
        [void](Btn $bar 'Pause' 8 30 132 {PauseMacro});[void](Btn $bar 'Stop (F8)' 146 30 132 {Stop1})
        $bar.Add_FormClosing({param($sender,$e) if($script:on){$e.Cancel=$true;PauseMacro}});[Ui]::Window($bar);$script:controlBar=$bar
    }
    # Anchor at the current dashboard top-left on every start/resume; clamp only if off-screen.
    $bounds=if($f.WindowState -eq 'Normal'){$f.Bounds}else{$f.RestoreBounds}
    $r=[Windows.Forms.Screen]::FromRectangle($bounds).WorkingArea
    $bar=$script:controlBar
    $x=[Math]::Max($r.Left,[Math]::Min($bounds.Left,$r.Right-$bar.Width))
    $y=[Math]::Max($r.Top,[Math]::Min($bounds.Top,$r.Bottom-$bar.Height))
    $bar.Location=[Drawing.Point]::new([int]$x,[int]$y)
    $f.Hide();$bar.Show();$bar.TopMost=$true
}
function RestoreDashboard{
    if($script:controlBar){$script:controlBar.Hide()};if(!$f.IsDisposed){$f.Show();$f.WindowState='Normal';$f.TopMost=$pin.Checked;$f.Activate()}
}
function PauseMacro{
    if(!$script:on -or $script:paused){return}
    $script:pauseMs=[Math]::Max(0,($script:due-(Get-Date)).TotalMilliseconds)
    # Never leave input held while the dashboard is open. An interrupted hold counts as completed.
    if($script:held){$after=$script:held.After;ReleaseHeld;$script:phase=$after;$script:pauseMs=$script:actionGap}
    if($script:timeline){ReleaseHeld;$script:timeline.Watch.Stop();$script:timeline.Glide=$null;$script:timeline.Aimed=-1;$script:pauseMs=100}
    $script:paused=$true;$script:markerInputHidden=$false;RestoreDashboard;SetRunningUi $true;SyncClickMarkers;SetMacroStatus 'Paused. Resume continues from the current action.'
}
function ResumeMacro{
    if(!$script:on -or !$script:paused){return}
    try{$script:paused=$false;SetRunningUi $true;ShowControlBar
    if($script:phase -in @('Glide','MouseReady') -and $script:pendingMouse){$script:phase='MouseReady';$script:pendingMouse.VerifyOnResume=$true;[W]::MovePointer([int]$script:pendingMouse.Point.X,[int]$script:pendingMouse.Point.Y);$script:pauseMs=[Math]::Max(100,$script:pauseMs)}
    if($script:timeline){$script:timeline.Watch.Start()}
    $script:due=(Get-Date).AddMilliseconds($script:pauseMs);$script:next=$script:due;SetMacroStatus 'Running (resumed)'}catch{Stop1 ('Resume failed: '+$_.Exception.Message)}
}
function Stop1([string]$msg='Macro stopped.'){
    try{ReleaseHeld}finally{$script:on=$false;$script:paused=$false;$script:run=$null;$script:phase='Idle';$script:next=[datetime]::MinValue;$script:target=$null;$script:clickAgain=$null;$script:pendingMouse=$null;$script:timeline=$null;$script:markerInputHidden=$false;RestoreDashboard;SetRunningUi $false;SyncClickMarkers;SetMacroStatus $msg}
}
function PointLine($a,[string]$thumb=''){
    $word=switch($a.Kind){'click'{'ClickScreen'}'doubleclick'{'DoubleClickScreen'}'rightclick'{'RightClickScreen'}'holdclick'{'HoldClickScreen'}default{throw 'Invalid point action.'}}
    $line="Repeat $($a.Count) Gap $($a.Gap) $word $([int]$a.X) $([int]$a.Y) $($a.Ms)"
    if($thumb){$line='Thumb '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($thumb))+' '+$line};return $line
}
function GuardLine($a,$guard,$children){
    if($a.Kind -eq 'group'){return ('Group '+(EncodeAction @{Guard=$guard;Children=@($children);DefaultMs=$a.DefaultMs;DefaultGap=$a.DefaultGap;DefaultCount=$a.DefaultCount}))}
    $word=switch($a.Kind){'click'{'ClickMatch'}'doubleclick'{'DoubleClickMatch'}'rightclick'{'RightClickMatch'}'holdclick'{'HoldClickMatch'}'key'{$a.Key}'wait'{'Wait'}default{throw 'Invalid guarded action.'}}
    return "Repeat $($a.Count) Gap $($a.Gap) Guard $(EncodeAction $guard) $word $($a.Ms)"
}
function PortableLine([string]$line,[bool]$import,[int]$depth=0){
    if($depth -gt 1){throw 'Nested groups are not supported.'}
    $a=ParseStep $line
    if($depth -gt 0 -and $a.Kind -eq 'group'){throw 'Nested groups are not supported.'}
    if($a.Guard){
        $g=$a.Guard
        if($import){
            if(!$g.PSObject.Properties['ImageBytes']){throw 'Missing image data.'}
            $bytes=[Convert]::FromBase64String([string]$g.ImageBytes);if($bytes.Length -gt 10485760 -or $bytes.Length -lt 8 -or $bytes[0] -ne 137 -or $bytes[1] -ne 80 -or $bytes[2] -ne 78 -or $bytes[3] -ne 71){throw 'Invalid PNG image.'}
            $target=Join-Path $snipPath ([guid]::NewGuid().ToString('N')+'.png');[IO.File]::WriteAllBytes($target,$bytes);$g.Png=$target;$g.PSObject.Properties.Remove('ImageBytes')
        }else{
            if(!(Test-Path -LiteralPath $g.Png -PathType Leaf)){throw 'A captured image is missing.'};$bytes=[IO.File]::ReadAllBytes([string]$g.Png);if($bytes.Length -gt 10485760){throw 'Captured image too large.'};$g|Add-Member NoteProperty ImageBytes ([Convert]::ToBase64String($bytes)) -Force;$g.Png=''
        }
        if($a.Kind -eq 'group'){$children=@(foreach($child in $a.Children){PortableLine $child $import ($depth+1)});return (GuardLine $a $g $children)}
        $word=switch($a.Kind){'click'{'ClickMatch'}'doubleclick'{'DoubleClickMatch'}'rightclick'{'RightClickMatch'}'holdclick'{'HoldClickMatch'}'key'{$a.Key}'wait'{'Wait'}default{throw 'Invalid guarded action.'}}
        return "Repeat $($a.Count) Gap $($a.Gap) Guard $(EncodeAction $g) $word $($a.Ms)"
    }
    if($a.Kind -eq 'recording'){
        foreach($ev in $a.Events){
            $source=[string]$ev.T;$ev.T=''
            if($import){
                if($source.StartsWith('embedded:')){$bytes=[Convert]::FromBase64String($source.Substring(9));if($bytes.Length -gt 1048576 -or $bytes.Length -lt 8 -or $bytes[0] -ne 137 -or $bytes[1] -ne 80 -or $bytes[2] -ne 78 -or $bytes[3] -ne 71){throw 'Invalid thumbnail.'};$ev.T=Join-Path $snipPath ([guid]::NewGuid().ToString('N')+'.png');[IO.File]::WriteAllBytes($ev.T,$bytes)}
            }elseif($source -and (Test-Path -LiteralPath $source -PathType Leaf)){$bytes=[IO.File]::ReadAllBytes($source);if($bytes.Length -le 1048576){$ev.T='embedded:'+[Convert]::ToBase64String($bytes)}}
        }
        return (RecordingLine $a)
    }
    if($a.Thumb -and $a.Location -eq 'screen'){
        $thumb='';if($import){
            if($a.Thumb.StartsWith('embedded:')){$bytes=[Convert]::FromBase64String($a.Thumb.Substring(9));if($bytes.Length -gt 1048576 -or $bytes.Length -lt 8 -or $bytes[0] -ne 137 -or $bytes[1] -ne 80 -or $bytes[2] -ne 78 -or $bytes[3] -ne 71){throw 'Invalid thumbnail.'};$thumb=Join-Path $snipPath ([guid]::NewGuid().ToString('N')+'.png');[IO.File]::WriteAllBytes($thumb,$bytes)}
        }elseif(Test-Path -LiteralPath $a.Thumb -PathType Leaf){$bytes=[IO.File]::ReadAllBytes([string]$a.Thumb);if($bytes.Length -le 1048576){$thumb='embedded:'+ [Convert]::ToBase64String($bytes)}}
        return (PointLine $a $thumb)
    }
    return $line
}
function ScaleCoordinate([double]$value,[double]$oldOrigin,[double]$oldSize,[double]$newOrigin,[double]$newSize){
    return [int][Math]::Round($newOrigin+($value-$oldOrigin)*$newSize/$oldSize)
}
function ScaleLayoutLine([string]$line,$old,$screen){
    $a=ParseStep $line
    if($a.Kind -eq 'recording'){
        foreach($ev in $a.Events){if($ev.M){
            $x=ScaleCoordinate $ev.X $old.X $old.W $screen.X $screen.Width;$y=ScaleCoordinate $ev.Y $old.Y $old.H $screen.Y $screen.Height
            $ev.X=[Math]::Max($screen.Left,[Math]::Min($screen.Right-1,$x));$ev.Y=[Math]::Max($screen.Top,[Math]::Min($screen.Bottom-1,$y))
        }}
        return (RecordingLine $a)
    }
    if($a.Guard){
        $g=ResolveImageRegion $a.Guard;if(!$g){return $line};$pt=ImageClickPoint $g
        $x=ScaleCoordinate $g.ScreenX $old.X $old.W $screen.X $screen.Width;$y=ScaleCoordinate $g.ScreenY $old.Y $old.H $screen.Y $screen.Height
        $w=[Math]::Max(8,[Math]::Min($screen.Width,[int][Math]::Round($g.W*$screen.Width/[double]$old.W)));$h=[Math]::Max(8,[Math]::Min($screen.Height,[int][Math]::Round($g.H*$screen.Height/[double]$old.H)))
        $g.ScreenX=[Math]::Max($screen.Left,[Math]::Min($screen.Right-$w,$x));$g.ScreenY=[Math]::Max($screen.Top,[Math]::Min($screen.Bottom-$h,$y));$g.W=$w;$g.H=$h
        $cx=ScaleCoordinate $pt.X $old.X $old.W $screen.X $screen.Width;$cy=ScaleCoordinate $pt.Y $old.Y $old.H $screen.Y $screen.Height
        $g|Add-Member -NotePropertyMembers @{ClickX=[Math]::Max($screen.Left,[Math]::Min($screen.Right-1,$cx));ClickY=[Math]::Max($screen.Top,[Math]::Min($screen.Bottom-1,$cy))} -Force
        $children=@();if($a.Kind -eq 'group'){$children=@(foreach($child in $a.Children){ScaleLayoutLine $child $old $screen})};return (GuardLine $a $g $children)
    }
    if($a.Location -eq 'screen'){$x=ScaleCoordinate $a.X $old.X $old.W $screen.X $screen.Width;$y=ScaleCoordinate $a.Y $old.Y $old.H $screen.Y $screen.Height;$a.X=[Math]::Max($screen.Left,[Math]::Min($screen.Right-1,$x));$a.Y=[Math]::Max($screen.Top,[Math]::Min($screen.Bottom-1,$y));return (PointLine $a $a.Thumb)}
    return $line
}
function CollectLayoutItems($lines,[string]$prefix=''){
    $i=0;foreach($line in @($lines)){$i++;$id=if($prefix){"$prefix.$i"}else{"$i"};$a=ParseStep $line
        if($a.Guard){$g=ResolveImageRegion $a.Guard;if($g){
            $linked=if($a.Kind -eq 'group'){''}else{"$id-click"}
            [LayoutItem]::new("$id-region","$id. Image",$true,[int]$g.ScreenX,[int]$g.ScreenY,[int]$g.W,[int]$g.H,[string]$g.Png,$linked)
            if($a.Kind -ne 'group'){$pt=ImageClickPoint $g;[LayoutItem]::new("$id-click","$id. Click",$false,([int]$pt.X-22),([int]$pt.Y-22),44,44,[string]$g.Png,'')}
        };if($a.Kind -eq 'group'){CollectLayoutItems $a.Children $id}}
        elseif($a.Location -eq 'screen'){[LayoutItem]::new("$id-click","$id. Click",$false,([int]$a.X-22),([int]$a.Y-22),44,44,[string]$a.Thumb,'')}
    }
}
function ApplyLayoutLines($lines,$items,$dialog,[string]$prefix=''){
    $i=0;foreach($line in @($lines)){$i++;$id=if($prefix){"$prefix.$i"}else{"$i"};$a=ParseStep $line
        if($a.Guard){$g=ResolveImageRegion $a.Guard;if(!$g){$line;continue};$oldPoint=ImageClickPoint $g;$region=$items["$id-region"];$circle=$items["$id-click"]
            if($region){$r=$region.Area;$orig=$region.Original;$g.ScreenX=$r.X;$g.ScreenY=$r.Y;$g.W=$r.Width;$g.H=$r.Height
                if($circle){$c=$circle.Area;$cx=$c.X+[int]($c.Width/2);$cy=$c.Y+[int]($c.Height/2)}else{$cx=$r.X+[int][Math]::Round(($oldPoint.X-$orig.X)*$r.Width/[double]$orig.Width);$cy=$r.Y+[int][Math]::Round(($oldPoint.Y-$orig.Y)*$r.Height/[double]$orig.Height)}
                $g|Add-Member -NotePropertyMembers @{ClickX=$cx;ClickY=$cy} -Force
            }
            $children=@();if($a.Kind -eq 'group'){$children=@(ApplyLayoutLines $a.Children $items $dialog $id)};GuardLine $a $g $children
        }elseif($a.Location -eq 'screen' -and $items["$id-click"]){$circle=$items["$id-click"];$r=$circle.Area;$a.X=$r.X+[int]($r.Width/2);$a.Y=$r.Y+[int]($r.Height/2);$thumb=$a.Thumb
            if(!$thumb -or $r -ne $circle.Original){$newThumb=Join-Path $snipPath ([guid]::NewGuid().ToString('N')+'.png');$dialog.SavePointThumb($circle.Id,$newThumb);if(Test-Path -LiteralPath $newThumb){$thumb=$newThumb}}
            PointLine $a $thumb
        }else{$line}
    }
}
function EditMacroLayout{
    if($script:on){return};$m=CurrentMacro;if(!$m){return};$dialog=$null;$entries=@();$script:editorOpen=$true;SyncClickMarkers
    try{
        $entries=@(CollectLayoutItems @($m.Steps));if(!$entries.Count){SetMacroStatus 'No saved click points or image regions to adjust.';return}
        $f.Hide();Start-Sleep -Milliseconds 200;$dialog=[LayoutEditor]::new([LayoutItem[]]$entries)
        if($dialog.ShowDialog() -eq 'OK'){
            $map=@{};foreach($item in $entries){$map[$item.Id]=$item};$updated=@(ApplyLayoutLines @($m.Steps) $map $dialog);foreach($line in $updated){[void](ParseStep $line)}
            WriteSteps $updated;RefreshSteps;SetMacroStatus 'Layout saved. Test the resized image regions before running.'
        }
    }catch{RestoreDashboard;PanelError $_.Exception.Message}finally{if($dialog){$dialog.Dispose()}else{foreach($item in $entries){$item.Dispose()}};$script:editorOpen=$false;RestoreDashboard;SyncClickMarkers}
}
function ExportMacroConfig{
    $m=CurrentMacro;if(!$m){return};$dialog=New-Object Windows.Forms.SaveFileDialog;$dialog.Filter='Macro configuration (*.zip)|*.zip';$dialog.FileName='macro.zip';$script:editorOpen=$true;SyncClickMarkers
    try{if($dialog.ShowDialog($f) -ne 'OK'){return};Add-Type -AssemblyName System.IO.Compression,System.IO.Compression.FileSystem
        $lines=@(foreach($line in @($m.Steps)){PortableLine $line $false});$screen=[Windows.Forms.SystemInformation]::VirtualScreen;$manifest=@{Version=1;Screen=@{X=$screen.X;Y=$screen.Y;W=$screen.Width;H=$screen.Height};Name=$m.Name;Repeat=$m.Repeat;Unit=$m.Unit;CycleLimit=$m.CycleLimit;Steps=$lines}|ConvertTo-Json -Depth 12
        if([Text.Encoding]::UTF8.GetByteCount($manifest) -gt 52428800){throw 'Macro package exceeds 50 MB.'}
        $tmp=$dialog.FileName+'.'+[guid]::NewGuid().ToString('N')+'.tmp';try{$zip=[IO.Compression.ZipFile]::Open($tmp,[IO.Compression.ZipArchiveMode]::Create);try{$entry=$zip.CreateEntry('macro.json');$writer=[IO.StreamWriter]::new($entry.Open());try{$writer.Write($manifest)}finally{$writer.Dispose()}}finally{$zip.Dispose()};if(Test-Path -LiteralPath $dialog.FileName){[IO.File]::Replace($tmp,$dialog.FileName,$null)}else{[IO.File]::Move($tmp,$dialog.FileName)}}finally{if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp -Force}}
        SetMacroStatus 'Macro exported.'
    }catch{PanelError $_.Exception.Message}finally{$dialog.Dispose();$script:editorOpen=$false;SyncClickMarkers}
}
function ImportMacroConfig{
    $dialog=New-Object Windows.Forms.OpenFileDialog;$dialog.Filter='Macro configuration (*.zip)|*.zip';$script:editorOpen=$true;SyncClickMarkers
    try{if($dialog.ShowDialog($f) -ne 'OK'){return};Add-Type -AssemblyName System.IO.Compression,System.IO.Compression.FileSystem
        $zip=[IO.Compression.ZipFile]::OpenRead($dialog.FileName);try{$entry=$zip.GetEntry('macro.json');if(!$entry -or $entry.Length -gt 52428800){throw 'Invalid or oversized macro package.'};$reader=[IO.StreamReader]::new($entry.Open());try{$m=$reader.ReadToEnd()|ConvertFrom-Json -ErrorAction Stop}finally{$reader.Dispose()}}finally{$zip.Dispose()}
        if($m.Version -ne 1 -or !$m.Name -or @($m.Steps).Count -gt 5000 -or $m.Unit -notin @(0,1,2,3) -or [double]$m.Repeat -lt 0 -or [double]$m.Repeat*@(1000,60000,3600000,1)[[int]$m.Unit] -gt 86400000 -or [int]$m.CycleLimit -lt 0 -or [int]$m.CycleLimit -gt 1000000){throw 'Invalid macro configuration.'}
        $screen=[Windows.Forms.SystemInformation]::VirtualScreen;$lines=@(foreach($line in @($m.Steps)){$local=PortableLine $line $true;if($m.Screen -and [double]$m.Screen.W -gt 0 -and [double]$m.Screen.H -gt 0){ScaleLayoutLine $local $m.Screen $screen}else{$local}});$record=MacroRecord ([string]$m.Name+' (imported)') $m.Repeat $m.Unit $true $lines;$record.CycleLimit=[int]$m.CycleLimit
        [void]$script:macros.Add($record);ReloadMacroList ($script:macros.Count-1);SaveMacros;SetMacroStatus 'Macro imported. Check screen positions before running.'
    }catch{PanelError $_.Exception.Message}finally{$dialog.Dispose();$script:editorOpen=$false;SyncClickMarkers}
}
function ValidateMacro($m){
    if(!$m -or !$m.Steps.Count){throw 'Add at least one action.'}
    foreach($line in @($m.Steps)){$a=ParseStep $line;if($a.Kind -eq 'group'){foreach($child in $a.Children){if((ParseStep $child).Kind -eq 'group'){throw 'Nested groups are not supported.'}}}}
}
function OldTimerRunning {
    $m=$null;$taken=$false
    try{$m=[Threading.Mutex]::OpenExisting('Local\RobloxLauncherMenuToggle-v18');try{$taken=$m.WaitOne(0)}catch [Threading.AbandonedMutexException]{$taken=$true};return !$taken}
    catch [Threading.WaitHandleCannotBeOpenedException]{return $false}
    catch{return $true}
    finally{if($m){if($taken){$m.ReleaseMutex()};$m.Dispose()}}
}
function StartMacro([bool]$once){
    if($script:on){return};try{
        $m=CurrentMacro

        ValidateMacro $m;$repeatMs=[double]$m.Repeat*@(1000,60000,3600000,1)[[int]$m.Unit];if($repeatMs -lt 0 -or $repeatMs -gt 86400000){throw 'Delay after pass must be within 0 to 24 hours.'};if(OldTimerRunning){throw 'Stop the older Esc timer first.'}
        $script:run=$m|ConvertTo-Json -Depth 12|ConvertFrom-Json;$script:cycleDone=0;$script:once=$once;$script:next=Get-Date;$script:due=$script:next;$script:phase='Cycle';$script:on=$true
        SetRunningUi $true;SyncClickMarkers;ShowControlBar;SetMacroStatus ('Running: '+$m.Name+' | F8 stops')
    }catch{if($script:on){Stop1 ('Start failed: '+$_.Exception.Message)}else{SetMacroStatus $_.Exception.Message}}
}
function Toggle {if($script:editorOpen){return};if($script:on){if($script:paused){ResumeMacro}else{PauseMacro}}else{if($tabs.SelectedTab -ne $p2){SetMacroStatus 'Open Macros and select the macro first.';return};StartMacro $false}}
function Key($vk){$k=[bool]([W]::GetAsyncKeyState($vk) -band 0x8000);$was=$script:down[$vk];$script:down[$vk]=$k;($k -and !$was)}
function MouseDownAt($pt,[bool]$right,[int]$hold,[string]$after,$guard=$null){
    $script:markerInputHidden=$true;SyncClickMarkers
    if($script:controlBar -and $script:controlBar.Visible -and $script:controlBar.Bounds.Contains([int]$pt.X,[int]$pt.Y)){throw 'Click point covered by floating controls. Move the control bar.'}
    $script:pendingMouse=@{Point=$pt;Right=$right;Hold=$hold;After=$after;Guard=$guard;VerifyOnResume=$false}
    $from=[Windows.Forms.Cursor]::Position;$dx=[int]$pt.X-$from.X;$dy=[int]$pt.Y-$from.Y;$dist=[Math]::Sqrt($dx*$dx+$dy*$dy)
    if($dist -lt 8){[W]::MovePointer([int]$pt.X,[int]$pt.Y);$script:phase='MouseReady';$script:due=(Get-Date).AddMilliseconds(100);return}
    $script:glide=@{X=$from.X;Y=$from.Y;DX=$dx;DY=$dy;Ms=[Math]::Min(280,80+$dist*0.2);Watch=[Diagnostics.Stopwatch]::StartNew()}
    $script:phase='Glide';$script:due=Get-Date
}
function PressPendingMouse {
    $pending=$script:pendingMouse;$script:pendingMouse=$null
    if(!$pending){throw 'Missing pending click.'}
    if($script:controlBar -and $script:controlBar.Visible -and $script:controlBar.Bounds.Contains([int]$pending.Point.X,[int]$pending.Point.Y)){throw 'Click point covered by floating controls. Move the control bar.'}
    if($pending.VerifyOnResume -and $pending.Guard){$match=MatchCondition $pending.Guard;if(!$match.Hit){throw 'Image changed while paused; click skipped.'}}
    $pos=[Windows.Forms.Cursor]::Position
    if($pos.X -ne [int]$pending.Point.X -or $pos.Y -ne [int]$pending.Point.Y){throw 'Pointer moved before click; action skipped.'}
    $right=$pending.Right;$hold=$pending.Hold;$after=$pending.After
    $down=if($right){8}else{2};$up=if($right){16}else{4}
    $script:held=@{Kind='mouse';Up=$up;After=$after};[W]::mouse_event([uint32]$down,0,0,0,[UIntPtr]::Zero);$script:phase='Release';$script:due=(Get-Date).AddMilliseconds($hold)
}
function RunTick{
    if(!$script:on -or $script:paused -or (Get-Date) -lt $script:due){return}
    switch($script:phase){
        'Cycle' {$script:steps=New-Object Collections.ArrayList;foreach($line in @($script:run.Steps)){[void]$script:steps.Add($line)};$script:stepIndex=0;$script:repeatLeft=0;$script:repeatIndex=-1;$script:successful=0;$script:skipped=0;$script:lastIssue='';$script:phase='Step';$script:due=Get-Date;$limit=if($script:once){1}elseif($script:run.CycleLimit){$script:run.CycleLimit}else{'infinite'};SetMacroStatus "Cycle $($script:cycleDone+1) / $limit";return}
        'Step' {
            if($script:stepIndex -ge $script:steps.Count){
                $script:cycleDone++;$limit=if($script:once){1}else{[int]$script:run.CycleLimit};$total=if($limit){$limit}else{'infinite'}
                $msg="Cycle $script:cycleDone / $total : $script:successful executed, $script:skipped skipped. $script:lastIssue"
                if($limit -and $script:cycleDone -ge $limit){Stop1 $msg;return}
                $ms=[double]$script:run.Repeat*@(1000,60000,3600000,1)[[int]$script:run.Unit];$script:next=(Get-Date).AddMilliseconds($ms);$script:due=$script:next;$script:phase='Cycle';SetMacroStatus $msg;return
            }
            $line=$script:steps[$script:stepIndex];$attemptIndex=$script:stepIndex;if($script:barStatus){$total=if($script:once){1}elseif($script:run.CycleLimit){$script:run.CycleLimit}else{'infinite'};$script:barStatus.Text="Cycle $($script:cycleDone+1)/$total | Action $($script:stepIndex+1)/$($script:steps.Count)"}
            if(!$script:markerInputHidden){try{$pending=ParseStep $line;if($pending.Guard){$script:markerInputHidden=$true;SyncClickMarkers;$script:due=(Get-Date).AddMilliseconds(50);return}}catch{}}
            try{
                $a=ParseStep $line;$script:actionGap=$a.Gap;$pt=$null
                if($script:repeatIndex -ne $script:stepIndex){$script:repeatIndex=$script:stepIndex;$script:repeatLeft=$a.Count}
                $script:repeatLeft--;if($script:repeatLeft -le 0){$script:stepIndex++;$script:repeatIndex=-1}
                if($a.Guard){$pt=MatchCondition $a.Guard;if(!$pt.Hit){if($script:repeatIndex -eq $script:stepIndex){$script:stepIndex++;$script:repeatIndex=-1};$script:skipped++;if($pt.Dimmed){$script:lastIssue='Dimmed image skipped.'};$script:markerInputHidden=$false;SyncClickMarkers;$script:due=Get-Date;return}}
                if($a.Kind -eq 'group'){foreach($child in @($a.Children)) {if((ParseStep $child).Kind -eq 'group'){throw 'Nested groups are not supported.'}};$script:steps.InsertRange($script:stepIndex,[object[]]@($a.Children));$script:markerInputHidden=$false;SyncClickMarkers;$script:due=Get-Date;return}
                if($a.Kind -eq 'wait'){$script:markerInputHidden=$false;SyncClickMarkers;$script:successful++;$script:due=(Get-Date).AddMilliseconds($a.Ms);return}
                if($a.Kind -eq 'recording'){$script:timeline=NewTimeline $a;$script:markerInputHidden=$true;SyncClickMarkers;$script:phase='Timeline';$script:due=Get-Date;$script:successful++;return}
                if($a.Kind -eq 'key'){
                    $vk=KeyOf $a.Key;if($vk -lt 1 -or $vk -gt 254){throw 'Unsupported key.'};$scan=[W]::MapVirtualKey([uint32]$vk,0);$flags=if($vk -in @(33,34,35,36,37,38,39,40,45,46)){1}else{0}
                    $script:held=@{Kind='key';VK=$vk;Scan=$scan;Flags=$flags;After='Step'};[W]::keybd_event([byte]$vk,[byte]$scan,[uint32]$flags,[UIntPtr]::Zero);$script:phase='Release';$script:due=(Get-Date).AddMilliseconds($a.Ms);$script:successful++;return
                }
                if(!$a.Guard){if($a.Location -ne 'screen'){throw 'Old point: edit and place circle once.'};$pt=[pscustomobject]@{X=[int]$a.X;Y=[int]$a.Y}}
                $v=[Windows.Forms.SystemInformation]::VirtualScreen;if(!$v.Contains([int]$pt.X,[int]$pt.Y)){throw 'Point is off screen.'}
                $after='Step';if($a.Kind -eq 'doubleclick'){$script:clickAgain=$pt;$script:secondHold=$a.Ms;$after='SecondClick'}
                MouseDownAt $pt ($a.Kind -eq 'rightclick') $a.Ms $after $a.Guard;$script:successful++
            }catch{if($script:stepIndex -eq $attemptIndex){$script:stepIndex++;$script:repeatIndex=-1};ReleaseHeld;$script:markerInputHidden=$false;SyncClickMarkers;$script:skipped++;$script:lastIssue=$_.Exception.Message;$script:phase='Step';$script:due=Get-Date};return
        }
        'Timeline' {try{RunTimeline}catch{ReleaseHeld;$script:timeline=$null;$script:skipped++;$script:lastIssue=$_.Exception.Message;$script:phase='Step';$script:due=Get-Date;$script:markerInputHidden=$false;SyncClickMarkers};return}
        'Glide' {
            $path=$script:glide;$part=[Math]::Min(1.0,$path.Watch.Elapsed.TotalMilliseconds/$path.Ms);$ease=$part*$part*(3-2*$part)
            [W]::MovePointer([int][Math]::Round($path.X+$path.DX*$ease),[int][Math]::Round($path.Y+$path.DY*$ease))
            if($part -ge 1){$script:phase='MouseReady';$script:due=(Get-Date).AddMilliseconds(100)}else{$script:due=Get-Date};return
        }
        'MouseReady' {try{PressPendingMouse}catch{ReleaseHeld;$script:successful=[Math]::Max(0,$script:successful-1);$script:skipped++;$script:lastIssue=$_.Exception.Message;$script:phase='Step';$script:due=Get-Date;$script:markerInputHidden=$false;SyncClickMarkers};return}
        'Release' {$after=$script:held.After;ReleaseHeld;$script:markerInputHidden=$false;SyncClickMarkers;$script:phase=$after;$script:due=(Get-Date).AddMilliseconds($script:actionGap);return}
        'SecondClick' {try{MouseDownAt $script:clickAgain $false $script:secondHold 'Step'}catch{ReleaseHeld;$script:markerInputHidden=$false;SyncClickMarkers;$script:phase='Step';$script:due=Get-Date;$script:lastIssue=$_.Exception.Message};return}
    }
}
# ---- Restore macro library or import the previous three tabs without replacing panel.json.
function LoadMacroLibrary {
    $selection=0
    if(Test-Path -LiteralPath $macroPath){
        try{
            $db=Get-Content -LiteralPath $macroPath -Raw -Encoding UTF8|ConvertFrom-Json
            if($db.Version -notin @(1,2) -or !$db.PSObject.Properties['Macros']){throw 'Unsupported macro file.'}
            foreach($m in @($db.Macros)){if(!$m -or !$m.Name){throw 'Invalid macro record.'};$record=MacroRecord $m.Name $m.Repeat $m.Unit $m.All @($m.Steps) $m.Condition @($m.Otherwise);if($m.PSObject.Properties['CycleLimit']){$record.CycleLimit=[Math]::Max(0,[Math]::Min(1000000,[int]$m.CycleLimit))};[void]$script:macros.Add($record)}
            $selection=[int]$db.Selected;if($db.PSObject.Properties['ClickerImported']){$script:clickerImported=[bool]$db.ClickerImported}
        }catch{$script:macros.Clear();$script:macroWritable=$false;SetMacroStatus 'Could not read macro configuration. Original file left unchanged.'}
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
    # Preserve V27 files. Convert only recoverable legacy image positions and remove macro-wide gate.
    foreach($m in $script:macros){
        $converted=@(foreach($line in @($m.Steps)){
            try{
                $a=ParseStep $line;if($a.Kind -eq 'group' -or $a.Guard){$line;continue};$guard=$null;if($a.Location -eq 'match'){$guard=$m.Condition}
                if($guard){$new=ResolveImageRegion $guard;if($new){$guard=$new};$encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($guard|ConvertTo-Json -Compress)));$word=switch($a.Kind){'click'{'ClickMatch'}'doubleclick'{'DoubleClickMatch'}'rightclick'{'RightClickMatch'}'holdclick'{'HoldClickMatch'}'key'{$a.Key}'wait'{'Wait'}};"Gap $($a.Gap) Guard $encoded $word $($a.Ms)"}else{$line}
            }catch{$line}
        });$m.Steps=$converted;$m.Condition=$null;$m.Otherwise=@()
    }
    ImportClicker;ReloadMacroList $selection;if($script:macroWritable){SaveMacros}
}
$t=New-Object Windows.Forms.Timer;$t.Interval=10
$t.Add_Tick({try{
    if($script:recorder){$script:recordLabel.Text="Recording: $($script:recorder.Events.Count) actions"}
    if(Key 119){if($script:recorder){StopRecording}elseif($script:on){Stop1 'Emergency stop (F8).'};return}
    if(Key 117){if(!$script:editorOpen){Toggle}}
    if(!$script:on -and !$script:editorOpen -and !$script:held -and !$stepList.Dragging -and ((Get-Date)-$script:slow).TotalSeconds -ge 2){
        $script:slow=Get-Date;Refresh1;$k=(@(Players)|ForEach-Object {$_.Id}) -join ','
        $script:seen=$k # Detection only; arrangement requires explicit user action.
        RefreshShutdown
        if($script:on -and $script:phase -eq 'Cycle' -and $script:next -gt (Get-Date)){$macroStatus.Text=('Running: '+$script:run.Name+' | Next pass: '+$script:next.ToString('h:mm:ss tt'));$status.Text=$macroStatus.Text}
    }
    RunTick
}catch{if($script:on){Stop1 ('Macro error: '+$_.Exception.Message)}else{SetMacroStatus ('Panel error: '+$_.Exception.Message)}}})
LoadServers
$f.Add_Shown({$f.TopMost=$pin.Checked});$f.Add_FormClosing({$t.Stop();try{ReleaseHeld}finally{$script:on=$false};if($script:controlBar){$script:controlBar.Dispose();$script:controlBar=$null;$script:barStatus=$null};ClearClickMarkers;SaveMacros;SavePin})
LoadAcc;$script:accountStamp=AccountStamp;LoadGames;Refresh1;HelpBuild;LoadMacroLibrary;RefreshShutdown;$t.Start()
$accountTimer=New-Object Windows.Forms.Timer;$accountTimer.Interval=1500;$accountTimer.Add_Tick({if(!$script:on -and !$script:editorOpen){RefreshAccountChanges}});$accountTimer.Start()
$f.Add_FormClosed({$accountTimer.Stop();$accountTimer.Dispose()})

# ---- V26 Git updater: only the known origin, clean main, fast-forward updates.
$script:repo=Split-Path -Parent $env:RCP
$script:gitPath=$null; $script:updateJob=$null; $script:restartTool=$false
$script:updateStarted=[datetime]::MinValue; $script:remoteCommit=$null
$script:backupRef='refs/roblox-tool/previous'
$script:updateOrigin='https://github.com/irincovictor-cmd/Roblox-tool.git'
$upVersion=Add Label $pu 'Installed version: V43 Preview' 12 15 510 32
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
    if(!(Test-Path -LiteralPath (Join-Path $script:repo '.git'))){$upState.Text='Installed or ZIP copy. To update, run the newer Setup or replace the folder with the newer ZIP.';$upCheck.Enabled=$false;return}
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
        $versionNote=if($rollback){' Older versions use their own saved macro library; V43 edits stay in macros-v43.json.'}else{''}
        if([Windows.Forms.MessageBox]::Show($f,($verb+' and restart the control panel? Existing Roblox games will not be closed.'+$versionNote),'Confirm version change','YesNo','Question') -ne 'Yes'){return}
        SaveMacros
        if(!$script:macroSaveOk){throw 'Macro save failed. Version change cancelled.'}
        SavePin
        CheckToolRepo
        if((GitTool @('rev-parse','HEAD')) -ne $local){throw 'Repository changed during confirmation. Check again.'}
        if($rollback){[void](GitTool @('reset','--keep',$target))}
        else{[void](GitTool @('update-ref',$script:backupRef,$local));[void](GitTool @('merge','--ff-only',$target))}
        $script:restartTool=$true;$f.Close()
    }catch{$upState.Text=$_.Exception.Message}
}
$updateTimer=New-Object Windows.Forms.Timer;$updateTimer.Interval=500
$updateTimer.Add_Tick({PollToolUpdate});$updateTimer.Start()
$f.Add_Shown({if(Test-Path -LiteralPath (Join-Path $script:repo '.git')){CheckToolUpdate}else{$upState.Text='Installed or ZIP copy. To update, run the newer Setup or replace the folder with the newer ZIP.';$upCheck.Enabled=$false;$upInstall.Enabled=$false;$upRollback.Enabled=$false}})
$f.Add_FormClosed({$updateTimer.Stop();$updateTimer.Dispose();if($script:updateJob){Remove-Job -Job $script:updateJob -Force -ErrorAction SilentlyContinue;$script:updateJob=$null}})

[Ui]::Window($f)
try{[Windows.Forms.Application]::Run($f)}finally{$t.Stop();ReleaseHeld;$t.Dispose();[MacroRow]::ClearCache();RemoveUnusedSnips}
if($script:restartTool){Start-Process -FilePath $env:RCP}


} catch { $startupMessage=$_.Exception.Message; if($startupCompileErrors){$startupMessage += [Environment]::NewLine + (($startupCompileErrors | ForEach-Object { $_.ToString() }) -join [Environment]::NewLine)}; [void][Windows.Forms.MessageBox]::Show($startupMessage,'Control Panel error') }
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
        Write-Host 'Preparing required dependency automatically...' -ForegroundColor Cyan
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
            if (-not (Test-Path -LiteralPath $acceptFile -PathType Leaf)) {
                if ((Read-Host 'Do you accept the Microsoft Sysinternals license? Type YES to accept') -ne 'YES') { Write-Host 'Setup canceled. Nothing was installed.'; exit 0 }
            }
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
                    if (Configure-Account $a $true $true) { $previous=@($script:accounts); $script:accounts += $a; try { Save-Accounts } catch { $script:accounts=$previous; throw }; Note 'Account saved.' 'Green' }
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
