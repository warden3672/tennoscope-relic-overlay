using System.Diagnostics;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Text.RegularExpressions;
namespace RelicOverlay;
internal static class Program {
 [STAThread] static void Main(){ApplicationConfiguration.Initialize();Application.Run(new Rewards());}
}
internal sealed class Rewards:Form {
 static Bitmap IconImage(string name){using var s=typeof(Rewards).Assembly.GetManifestResourceStream(name)!;using var image=new Bitmap(s);return new Bitmap(image);}
 static readonly Bitmap PlatIcon=IconImage("platinum.png"), DucIcon=IconImage("ducats.png");
 string logState="Waiting for EE.log", stage="Starting", lastEvent="None", detail="";
 Form? statusForm; TextBox? statusText;
 readonly System.Windows.Forms.Timer timer=new(){Interval=400};
 readonly NotifyIcon tray=new(){Icon=SystemIcons.Application,Text="Relic values",Visible=true};
 readonly HttpClient http=new(){Timeout=TimeSpan.FromSeconds(12)};
 readonly Dictionary<string,int> catalog=new(StringComparer.OrdinalIgnoreCase);
 readonly Dictionary<string,(int? Value,DateTime Time)> prices=new(StringComparer.OrdinalIgnoreCase);
 readonly string log=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"Warframe","EE.log");
 bool loading;DateTime retryCatalog=DateTime.MinValue;
 long offset;string carry="";bool open,busy;int generation;string[] cards=[];Rectangle game;DateTime last=DateTime.MinValue;
 public Rewards(){
  Text="Relic values";FormBorderStyle=FormBorderStyle.None;ShowInTaskbar=false;TopMost=true;
  BackColor=Color.Magenta;TransparencyKey=Color.Magenta;DoubleBuffered=true;StartPosition=FormStartPosition.Manual;Bounds=new Rectangle(-2000,-2000,1,1);
  var menu=new ContextMenuStrip();menu.Items.Add("Status",null,(_,_)=>ShowStatus());menu.Items.Add("Exit",null,(_,_)=>Close());tray.ContextMenuStrip=menu;tray.DoubleClick+=(_,_)=>ShowStatus();
  http.DefaultRequestHeaders.UserAgent.ParseAdd("RelicOverlay/0.1");timer.Tick+=Tick;
 }
 void ShowStatus(){
  if(statusForm==null||statusForm.IsDisposed){statusForm=new Form{Text="Relic values status",ClientSize=new Size(420,230),StartPosition=FormStartPosition.CenterScreen};
   statusText=new TextBox{Multiline=true,ReadOnly=true,Dock=DockStyle.Fill,ScrollBars=ScrollBars.Vertical};statusForm.Controls.Add(statusText);}
  RefreshStatus();statusForm.Show();statusForm.Activate();
 }
 void RefreshStatus(){if(statusText!=null&&!statusText.IsDisposed)statusText.Text="Relic values is running\r\n\r\n"+stage+"\r\n"+logState+"\r\nLast event: "+lastEvent+"\r\nCatalog entries: "+catalog.Count+"\r\n"+detail+"\r\n\r\nLog: "+log;}
 protected override bool ShowWithoutActivation=>true;
 protected override CreateParams CreateParams{get{var p=base.CreateParams;p.ExStyle|=0x20|0x08000000|0x80;return p;}}
 protected override void OnShown(EventArgs e){base.OnShown(e);try{using var f=new FileStream(log,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete);offset=f.Length;}catch(IOException){} Hide();timer.Start();BeginInvoke(new Action(ShowStatus));}
 void CloseScreen(){open=false;generation++;cards=[];Hide();stage="Waiting for reward screen";}
 void ReadLog(){try{
  using var f=new FileStream(log,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete);logState="Reading EE.log";
  if(f.Length<offset){offset=0;carry="";CloseScreen();}f.Position=offset;
  using var r=new StreamReader(f,System.Text.Encoding.UTF8,false,4096,true);string data=carry+r.ReadToEnd();offset=f.Position;int end=data.LastIndexOf('\n');
  if(end<0){carry=data.Length>65536?"":data;return;}carry=data[(end+1)..];
  foreach(var line in data[..end].Split('\n')){
   if(line.Contains("OpenVoidProjectionRewardScreen")||line.Contains("ProjectionRewardChoice.lua: Got rewards")||line.Contains("ProjectionsCountdown.lua: Initialize timer")){lastEvent="Reward screen detected";if(!open){open=true;generation++;cards=[];last=DateTime.MinValue;}}
   if(line.Contains("ProjectionRewardChoice.lua: Relic reward screen shut down"))CloseScreen();
  }
 }catch(IOException){logState="EE.log not found or unavailable";}catch(UnauthorizedAccessException){logState="EE.log access denied";}}
 async void WarmCatalog(){if(loading||catalog.Count>0||DateTime.UtcNow<retryCatalog)return;loading=true;try{await LoadCatalog();if(catalog.Count==0)throw new IOException("Catalog was empty");}catch(Exception ex)when(ex is HttpRequestException or IOException or JsonException or OperationCanceledException or InvalidOperationException){detail="Catalog: "+ex.Message;retryCatalog=DateTime.UtcNow.AddSeconds(15);}finally{loading=false;RefreshStatus();}}
 async void Tick(object? sender,EventArgs e){ReadLog();WarmCatalog();if(!open){stage="Waiting for reward screen";RefreshStatus();return;}if(!GameBounds(out game)){stage="Waiting for Warframe window";Hide();RefreshStatus();return;}
  if(busy||DateTime.UtcNow-last<TimeSpan.FromSeconds(2))return;busy=true;last=DateTime.UtcNow;int current=generation;var bounds=game;
  try{
   stage="Loading catalog / reading rewards";detail="";RefreshStatus();
   if(loading||catalog.Count==0||!open||current!=generation)return;
   var found=await Task.Run(()=>ReadCards(bounds,catalog.Keys.ToArray()));if(!open||current!=generation)return;
   if(found.Length<2){stage="Reward screen detected; OCR did not match";detail="Last OCR: "+lastOcr;cards=[];Hide();RefreshStatus();return;}stage="Showing reward values";detail=string.Join(", ",found);RefreshStatus();cards=found;Bounds=bounds;if(!Visible)Show();Invalidate();
   await Task.WhenAll(found.Distinct(StringComparer.OrdinalIgnoreCase).Select(GetPrice));if(open&&current==generation)Invalidate();
  }catch(Exception ex)when(ex is IOException or HttpRequestException or JsonException or InvalidOperationException or System.ComponentModel.Win32Exception or OperationCanceledException or ArgumentException){stage="Retrying after error";detail=ex.Message;RefreshStatus();}finally{busy=false;}
 }
 static string Str(JsonElement e,string k)=>e.ValueKind==JsonValueKind.Object&&e.TryGetProperty(k,out var v)&&v.ValueKind==JsonValueKind.String?v.GetString()??"":"";
 static int Num(JsonElement e,string k,int fallback=0)=>e.ValueKind==JsonValueKind.Object&&e.TryGetProperty(k,out var v)&&v.ValueKind==JsonValueKind.Number&&v.TryGetInt32(out int n)?n:fallback;
 async Task LoadCatalog(){using var stream=await http.GetStreamAsync("https://api.warframestat.us/items");using var doc=await JsonDocument.ParseAsync(stream);
  if(doc.RootElement.ValueKind!=JsonValueKind.Array)return;
  foreach(var item in doc.RootElement.EnumerateArray()){
   string name=Str(item,"name");if(name.Contains(" Prime")||name=="Forma Blueprint")catalog[name]=Num(item,"ducats");
   if(!name.Contains(" Prime")||!item.TryGetProperty("components",out var parts)||parts.ValueKind!=JsonValueKind.Array)continue;
   foreach(var part in parts.EnumerateArray()){string p=Str(part,"name");if(p.Length==0||!part.TryGetProperty("ducats",out var d)||d.ValueKind!=JsonValueKind.Number||!d.TryGetInt32(out int value))continue;
    catalog[p.Contains(" Prime")?p:name+" "+p]=value;}
  }
 }
 async Task GetPrice(string name){if(prices.TryGetValue(name,out var old)&&DateTime.UtcNow-old.Time<TimeSpan.FromMinutes(15))return;
  string slug=Regex.Replace(name.ToLowerInvariant(),"[^a-z0-9]+","_").Trim('_');
  try{using var res=await http.GetAsync("https://api.warframe.market/v2/orders/item/"+slug+"/top");if(!res.IsSuccessStatusCode)return;
   using var doc=JsonDocument.Parse(await res.Content.ReadAsStringAsync());
   if(!doc.RootElement.TryGetProperty("data",out var data)||!data.TryGetProperty("sell",out var sell)||sell.ValueKind!=JsonValueKind.Array)return;
   int? best=null;foreach(var o in sell.EnumerateArray()){
    if(!o.TryGetProperty("visible",out var v)||v.ValueKind!=JsonValueKind.True||!o.TryGetProperty("user",out var u)||Str(u,"status")!="ingame")continue;
    int count=Math.Max(1,Num(o,"perTrade",1)),p=Math.Max(1,(Num(o,"platinum")+count/2)/count);best=best is null?p:Math.Min(best.Value,p);
   }prices[name]=(best,DateTime.UtcNow);
  }catch(Exception ex)when(ex is HttpRequestException or JsonException or OperationCanceledException){}
 }
 static volatile string lastOcr="";
 static string[] ReadCards(Rectangle bounds,string[] names){using var image=new Bitmap(bounds.Width,bounds.Height);
  using(var g=Graphics.FromImage(image))g.CopyFromScreen(bounds.Location,Point.Empty,bounds.Size);
  foreach(int count in new[]{4,3,2}){float h=bounds.Height,pitch=242f/1080*h,width=240f/1080*h,left=bounds.Width/2f+1f/1080*h-(pitch*(count-1)+width)/2;
   var found=new List<string>();for(int i=0;i<count;i++){
    var rect=new Rectangle((int)(left+pitch*i),(int)(408f/1080*h),(int)width,(int)(58f/1080*h));if(!new Rectangle(Point.Empty,image.Size).Contains(rect))break;
    string raw=Ocr(image,rect);lastOcr=raw.Length>80?raw[..80]:raw;var match=Match(raw,names);if(match is null)break;found.Add(match);
   }if(found.Count==count)return found.ToArray();if(count==4&&found.Count>0)return [];
  }return [];
 }
 static string Ocr(Bitmap image,Rectangle rect){string exe=Path.Combine(AppContext.BaseDirectory,"tesseract","tesseract.exe");
  string file=Path.Combine(Path.GetTempPath(),"relic-"+Guid.NewGuid().ToString("N")+".png");
  try{using var crop=new Bitmap(rect.Width*3,rect.Height*3);
   using(var g=Graphics.FromImage(crop)){g.InterpolationMode=InterpolationMode.HighQualityBicubic;g.DrawImage(image,new Rectangle(0,0,crop.Width,crop.Height),rect,GraphicsUnit.Pixel);}
   var area=new Rectangle(0,0,crop.Width,crop.Height);
   var bits=crop.LockBits(area,System.Drawing.Imaging.ImageLockMode.ReadWrite,System.Drawing.Imaging.PixelFormat.Format32bppArgb);
   try{
    int stride=bits.Stride;byte[] pixels=new byte[stride*crop.Height];Marshal.Copy(bits.Scan0,pixels,0,pixels.Length);
    var hist=new int[256];for(int y=0;y<crop.Height;y++)for(int x=0;x<crop.Width;x++){int i=y*stride+x*4;hist[(pixels[i+2]*299+pixels[i+1]*587+pixels[i]*114)/1000]++;}
    int lo=0,hi=255,n=crop.Width*crop.Height,acc=0;while(lo<255&&acc+hist[lo]<n*.02)acc+=hist[lo++];acc=0;
    while(hi>lo&&acc+hist[hi]<n*.01)acc+=hist[hi--];int threshold=lo+(hi-lo)*74/100;
    for(int y=0;y<crop.Height;y++)for(int x=0;x<crop.Width;x++){int i=y*stride+x*4;int l=(pixels[i+2]*299+pixels[i+1]*587+pixels[i]*114)/1000;byte v=(byte)(l>=threshold?0:255);pixels[i]=pixels[i+1]=pixels[i+2]=v;}
    Marshal.Copy(pixels,0,bits.Scan0,pixels.Length);
   }finally{crop.UnlockBits(bits);}
   crop.Save(file,System.Drawing.Imaging.ImageFormat.Png);var start=new ProcessStartInfo(exe){UseShellExecute=false,CreateNoWindow=true,RedirectStandardOutput=true,RedirectStandardError=true};
   foreach(var a in new[]{file,"stdout","-l","eng","--psm","11"})start.ArgumentList.Add(a);start.Environment["OMP_THREAD_LIMIT"]="1";
   using var p=Process.Start(start);if(p is null)return "";var output=p.StandardOutput.ReadToEndAsync();var error=p.StandardError.ReadToEndAsync();
   if(!p.WaitForExit(5000)){p.Kill();return "";}return output.GetAwaiter().GetResult();
  }finally{if(File.Exists(file))File.Delete(file);}
 }
 static string Norm(string s)=>Regex.Replace(s.ToLowerInvariant(),"[^a-z0-9]","");
 static int Distance(string a,string b){int[] d=Enumerable.Range(0,b.Length+1).ToArray();for(int i=1;i<=a.Length;i++){int prev=d[0];d[0]=i;for(int j=1;j<=b.Length;j++){int old=d[j];d[j]=Math.Min(Math.Min(d[j]+1,d[j-1]+1),prev+(a[i-1]==b[j-1]?0:1));prev=old;}}return d[b.Length];}
 static string? Match(string text,string[] names){string raw=Norm(text);if(raw.Length<4)return null;
  var ranked=names.Select(n=>(Name:n,D:Distance(raw,Norm(n)),Len:Norm(n).Length)).OrderBy(v=>v.D).Take(2).ToArray();
  if(ranked.Length==0||ranked[0].D>Math.Max(1,ranked[0].Len*.15)||(ranked.Length>1&&ranked[1].D-ranked[0].D<2))return null;return ranked[0].Name;
 }
 protected override void OnPaint(PaintEventArgs e){base.OnPaint(e);if(cards.Length<2)return;
  float h=ClientSize.Height,pitch=242f/1080*h,width=240f/1080*h,left=ClientSize.Width/2f+1f/1080*h-(pitch*(cards.Length-1)+width)/2;
  using var font=new Font("Segoe UI",Math.Max(10,h*.018f),FontStyle.Bold,GraphicsUnit.Pixel);
  using var format=new StringFormat{Alignment=StringAlignment.Center,LineAlignment=StringAlignment.Center};using var shadow=new SolidBrush(Color.FromArgb(230,12,17,24));
  for(int i=0;i<cards.Length;i++){string name=cards[i],p=prices.TryGetValue(name,out var price)&&price.Value.HasValue?price.Value.Value+"p":"—p";
   string d=catalog.TryGetValue(name,out int ducats)?ducats+"d":"—d";float x=left+i*pitch,y=h*390f/1080;
   Draw(p,x+width*.26f,y,Color.White,PlatIcon);Draw(d,x+width*.75f,y,Color.FromArgb(232,188,105),DucIcon);}
  void Draw(string text,float x,float y,Color color,Bitmap icon){using var brush=new SolidBrush(color);float size=Math.Max(10,h*.019f),tw=e.Graphics.MeasureString(text,font).Width;float left=x-(size+3+tw)/2;e.Graphics.DrawImage(icon,left,y-size/2,size,size);float tx=left+size+3+tw/2;e.Graphics.DrawString(text,font,shadow,new PointF(tx+1,y+2),format);e.Graphics.DrawString(text,font,brush,new PointF(tx,y),format);}
 }
 [StructLayout(LayoutKind.Sequential)] struct Rect{public int Left,Top,Right,Bottom;}
 [StructLayout(LayoutKind.Sequential)] struct Pt{public int X,Y;}
 [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr hwnd,out Rect r);
 [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr hwnd,ref Pt p);
 static bool GameBounds(out Rectangle bounds){bounds=Rectangle.Empty;foreach(var process in Process.GetProcessesByName("Warframe.x64"))using(process){
  var hwnd=process.MainWindowHandle;if(hwnd==IntPtr.Zero||!GetClientRect(hwnd,out var r))continue;var p=new Pt();if(!ClientToScreen(hwnd,ref p))continue;
  bounds=new Rectangle(p.X,p.Y,r.Right-r.Left,r.Bottom-r.Top);return bounds.Width>=400&&bounds.Height>=300;
 }return false;}
 protected override void Dispose(bool disposing){if(disposing){timer.Dispose();tray.Dispose();http.Dispose();}base.Dispose(disposing);}
}
