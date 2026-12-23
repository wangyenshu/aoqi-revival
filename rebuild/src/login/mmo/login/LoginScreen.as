// REBUILT: the start screen of the 2014 login. Its own pictures (login/login_res.swf?140911) are
// lost (the live copy is of 2023) and no picture of the 2014 screen has been found. It stands on
// the 2014 client's own picture, the full-screen picture of loader.swf?20140930 (taken from it at
// build time: rebuild/build/build-swf.sh), with a panel in the gold frame of that loading screen:
// the account name and password, and 进入游戏, which logs in to the page's game.
// RECONSTRUCTED: the panel's layout.
package mmo.login
{
   import flash.display.GradientType;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.display.Sprite;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.ui.Keyboard;
   import mmo.SSLEvent;
   import mmo.common.user.UserInfo;
   import mmo.ServerClient;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;

   public class LoginScreen extends Sprite
   {
      /** The game server the 2014 client's server list named; the page routes it to its game. */
      public static const HOST:String = "127.0.0.1";
      public static const PORT:int = 9339;
      public static const ZONE:String = "aoqi";

      private var nameField:TextField;
      private var passField:TextField;
      private var status:TextField;
      private var button:Sprite;
      private var busy:Boolean;

      public function LoginScreen()
      {
         super();
         this.drawBackground();
         this.drawPanel();
      }

      private static function format(size:int, color:uint, bold:Boolean = false, align:String = "left") : TextFormat
      {
         var f:TextFormat = new TextFormat("SimSun,宋体,Microsoft YaHei,sans-serif", size, color, bold);
         f.align = align;
         return f;
      }

      private static function label(text:String, size:int, color:uint, x:Number, y:Number, w:Number, bold:Boolean = false, align:String = "left") : TextField
      {
         var t:TextField = new TextField();
         t.defaultTextFormat = format(size, color, bold, align);
         t.selectable = false;
         t.mouseEnabled = false;
         t.width = w;
         t.height = size + 10;
         t.x = x;
         t.y = y;
         t.text = text;
         return t;
      }

      [Embed(source="/loaderbg.png", compression="true", quality="88")]
      private static const Backdrop:Class;

      private function drawBackground() : void
      {
         this.addChild(new Backdrop());
      }

      private function drawPanel() : void
      {
         var panel:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(340, 220, Math.PI / 2);
         // The gold frame and the dark red ground of the 2014 loading screen's picture frame.
         panel.graphics.beginGradientFill(GradientType.LINEAR, [0xfff3b0, 0xf2b929, 0xd68a12], [1, 1, 1], [0, 128, 255], m);
         panel.graphics.drawRoundRect(0, 0, 340, 220, 26, 26);
         panel.graphics.endFill();
         panel.graphics.beginFill(0x6b3f3f, 0.94);
         panel.graphics.drawRoundRect(8, 8, 324, 204, 20, 20);
         panel.graphics.endFill();
         panel.x = 310;
         panel.y = 300;
         panel.filters = [new DropShadowFilter(4, 90, 0x000000, 0.45, 10, 10)];
         this.addChild(panel);
         panel.addChild(label("登录奥奇传说", 20, 0xffe680, 0, 18, 340, true, TextFormatAlign.CENTER));
         panel.addChild(label("奥奇名字", 14, 0xffffff, 34, 66, 80));
         panel.addChild(label("密    码", 14, 0xffffff, 34, 104, 80));
         this.nameField = this.input(112, 62, false);
         this.passField = this.input(112, 100, true);
         panel.addChild(this.nameField);
         panel.addChild(this.passField);
         this.nameField.text = "奥奇";
         this.button = new Sprite();
         var bm:Matrix = new Matrix();
         bm.createGradientBox(150, 38, Math.PI / 2);
         this.button.graphics.lineStyle(2, 0xfff3b0);
         this.button.graphics.beginGradientFill(GradientType.LINEAR, [0xffc64a, 0xf08a10], [1, 1], [0, 255], bm);
         this.button.graphics.drawRoundRect(0, 0, 150, 38, 19, 19);
         this.button.graphics.endFill();
         var caption:TextField = label("进入游戏", 18, 0xffffff, 0, 7, 150, true, TextFormatAlign.CENTER);
         caption.filters = [new GlowFilter(0x8a4a00, 1, 3, 3, 4)];
         this.button.addChild(caption);
         this.button.x = 95;
         this.button.y = 142;
         this.button.buttonMode = true;
         this.button.useHandCursor = true;
         this.button.mouseChildren = false;
         this.button.addEventListener(MouseEvent.CLICK, this.onEnter);
         panel.addChild(this.button);
         this.status = label("", 12, 0xfff2a8, 0, 186, 340, false, TextFormatAlign.CENTER);
         panel.addChild(this.status);
      }

      /** As the 2014 login did after its server list: play.swf, whose DocPlay boots the game. */
      private function startGame() : void
      {
         var self:LoginScreen = this;
         var loader:CustomLoader = new CustomLoader();
         loader.addEventListener(CustomLoaderEvent.onLoadCompleted, function(e:CustomLoaderEvent):void
         {
            loader.close();
            if(self.parent != null)
            {
               self.parent.removeChild(self);
            }
            Object(e.content).init();
         });
         loader.load(["play"], LoadingSpriteType.fullScreen, false, "正在进入奥奇传说……");
      }

      private function input(x:Number, y:Number, password:Boolean) : TextField
      {
         var t:TextField = new TextField();
         t.type = TextFieldType.INPUT;
         t.defaultTextFormat = format(14, 0x1d3550);
         t.background = true;
         t.backgroundColor = 0xffffff;
         t.border = true;
         t.borderColor = 0x8fb6e0;
         t.displayAsPassword = password;
         t.maxChars = 16;
         t.width = 200;
         t.height = 24;
         t.x = x;
         t.y = y;
         t.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey);
         return t;
      }

      private function onKey(e:KeyboardEvent) : void
      {
         if(e.keyCode == Keyboard.ENTER)
         {
            this.onEnter(null);
         }
      }

      private function onEnter(e:MouseEvent) : void
      {
         if(this.busy)
         {
            return;
         }
         var name:String = this.nameField.text.replace(/^\s+|\s+$/g, "");
         if(name.length == 0)
         {
            this.status.text = "请输入奥奇名字。";
            return;
         }
         this.busy = true;
         this.status.text = "正在连接服务器……";
         var client:ServerClient = ServerClient.instance;
         client.addEventListener(SSLEvent.onLogin, this.onLogin);
         client.login(HOST, PORT, ZONE, name, this.passField.text);
      }

      private function onLogin(e:SSLEvent) : void
      {
         ServerClient.instance.removeEventListener(SSLEvent.onLogin, this.onLogin);
         this.busy = false;
         if(e.params.success)
         {
            this.status.text = "登录成功：" + e.params.name + "，正在进入奥奇传说……";
            // What the game shows of the player and the server (the world map's line name …).
            UserInfo.userName = String(e.params.name);
            UserInfo.nickName = String(e.params.name);
            if(e.params.id != null)
            {
               UserInfo.userId = int(e.params.id);
            }
            UserInfo.zoneWholeName = "单机";
            UserInfo.zoneIndex = "1";
            UserInfo.serverIP = HOST;
            UserInfo.port = PORT;
            try
            {
               if(ExternalInterface.available)
               {
                  ExternalInterface.call("aoqiRevivalLoggedIn", e.params.name);
               }
            }
            catch(err:Error)
            {
            }
            this.startGame();
         }
         else
         {
            this.status.text = String(e.params.error || "登录失败");
         }
      }
   }
}
