// REBUILT: the start screen of the 2014 login. Its own pictures (login/login_res.swf?140911) are
// lost (the live copy is of 2023) and no picture of the 2014 screen has been found. It stands on
// the 2014 client's own picture, the full-screen picture of loader.swf?20140930 (taken from it at
// build time: rebuild/build/build-swf.sh), with a panel in the gold frame of that loading screen.
//
// The 2014 login showed the accounts last played on this computer, three of them (the live login's
// AvatarMotion keeps three), and a new account was made (激活) by choosing a boy or a girl and a
// name (the activation panel: two people, clothID 0 the boy and 1 the girl, and a random name). Here
// the 角色 are the players kept in this browser (at most three): click one to play, 删除 to remove it,
// 创建角色 to make one: the 新手 in the red clothes and a name (no 男孩/女孩 choice: the player's
// request, as they remember the 2014 activation). The page's
// ?autologin=<name> logs in at once (the automated tests).
// RECONSTRUCTED: the panel's layout and drawings, and the random names.
package mmo.login
{
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.ui.Keyboard;
   import mmo.SSLEvent;
   import mmo.ServerClient;
   import mmo.common.user.UserInfo;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.geom.Rectangle;

   public class LoginScreen extends Sprite
   {
      /** The game server the 2014 client's server list named; the page routes it to its game. */
      public static const HOST:String = "127.0.0.1";
      public static const PORT:int = 9339;
      public static const ZONE:String = "aoqi";
      public static const MAX_PROFILES:int = 3;

      private static const W:int = 620;
      private static const H:int = 260;

      private static const NAME_A:Array = ["快乐", "勇敢", "闪电", "星星", "彩虹", "火焰", "冰雪", "月光", "阳光", "雷霆", "旋风", "无敌", "超级", "飞天", "神奇", "小小"];
      private static const NAME_B:Array = ["小诺", "骑士", "飞龙", "精灵", "勇士", "小子", "公主", "宝宝", "猎手", "法师", "队长", "侠客", "小熊", "王子", "天使", "战神"];

      private var panel:Sprite;
      private var body:Sprite;
      private var status:TextField;
      private var busy:Boolean;
      private var nameField:TextField;
      private var gender:int = 0;
      private var genderMarks:Array = [];

      public function LoginScreen()
      {
         super();
         this.addChild(new Backdrop());
         this.drawPanel();
         var auto:String = page("aoqiRevivalAutoLogin") as String;
         if(auto != null && auto != "")
         {
            this.login(auto, "g=0");
            return;
         }
         this.showProfiles();
      }

      [Embed(source="/loaderbg.png", compression="true", quality="88")]
      private static const Backdrop:Class;

      private static function page(fn:String, ... args) : *
      {
         try
         {
            if(ExternalInterface.available)
            {
               return ExternalInterface.call.apply(null, [fn].concat(args));
            }
         }
         catch(e:Error)
         {
         }
         return null;
      }

      private static function profiles() : Array
      {
         var list:Array = page("aoqiRevivalProfiles") as Array;
         return list != null ? list : [];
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

      private function drawPanel() : void
      {
         this.panel = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(W, H, Math.PI / 2);
         // The gold frame and the dark red ground of the 2014 loading screen's picture frame.
         this.panel.graphics.beginGradientFill(GradientType.LINEAR, [0xfff3b0, 0xf2b929, 0xd68a12], [1, 1, 1], [0, 128, 255], m);
         this.panel.graphics.drawRoundRect(0, 0, W, H, 26, 26);
         this.panel.graphics.endFill();
         this.panel.graphics.beginFill(0x6b3f3f, 0.94);
         this.panel.graphics.drawRoundRect(8, 8, W - 16, H - 16, 20, 20);
         this.panel.graphics.endFill();
         this.panel.x = (960 - W) / 2;
         this.panel.y = 286;
         this.panel.filters = [new DropShadowFilter(4, 90, 0x000000, 0.45, 10, 10)];
         this.addChild(this.panel);
         this.body = new Sprite();
         this.panel.addChild(this.body);
         this.status = label("", 12, 0xfff2a8, 0, H - 30, W, false, TextFormatAlign.CENTER);
         this.panel.addChild(this.status);
      }

      private function clear(title:String) : void
      {
         while(this.body.numChildren > 0)
         {
            this.body.removeChildAt(0);
         }
         this.body.addChild(label(title, 20, 0xffe680, 0, 16, W, true, TextFormatAlign.CENTER));
         this.status.text = "";
      }

      private static function button(text:String, w:int, h:int, size:int = 16) : Sprite
      {
         var b:Sprite = new Sprite();
         var bm:Matrix = new Matrix();
         bm.createGradientBox(w, h, Math.PI / 2);
         b.graphics.lineStyle(2, 0xfff3b0);
         b.graphics.beginGradientFill(GradientType.LINEAR, [0xffc64a, 0xf08a10], [1, 1], [0, 255], bm);
         b.graphics.drawRoundRect(0, 0, w, h, h, h);
         b.graphics.endFill();
         var caption:TextField = label(text, size, 0xffffff, 0, (h - size - 8) / 2, w, true, TextFormatAlign.CENTER);
         caption.filters = [new GlowFilter(0x8a4a00, 1, 3, 3, 4)];
         b.addChild(caption);
         b.buttonMode = true;
         b.useHandCursor = true;
         b.mouseChildren = false;
         return b;
      }

      /** A 新手 in the red (boy) or pink (girl) hooded clothes, drawn. */
      private static function figure(gender:int, scale:Number = 1) : Shape
      {
         var s:Shape = new Shape();
         var g:* = s.graphics;
         var cloth:uint = gender == 1 ? 0xf27fb3 : 0xe23b30;
         var dark:uint = gender == 1 ? 0xc9568c : 0xa8261e;
         g.lineStyle(2, 0x3a2418);
         g.beginFill(0x2b4f9c);
         g.drawRoundRect(-17, 34, 15, 26, 6, 6);
         g.drawRoundRect(2, 34, 15, 26, 6, 6);
         g.endFill();
         g.beginFill(0xf6c64c);
         g.drawEllipse(-21, 56, 20, 10);
         g.drawEllipse(1, 56, 20, 10);
         g.endFill();
         g.beginFill(cloth);
         g.drawRoundRect(-22, 0, 44, 40, 16, 16);
         g.endFill();
         g.beginFill(0xffffff);
         g.drawRect(-3, 4, 6, 32);
         g.endFill();
         g.beginFill(dark);
         g.drawCircle(0, -22, 27);
         g.endFill();
         g.beginFill(0xffe2c4);
         g.drawEllipse(-19, -36, 38, 34);
         g.endFill();
         g.beginFill(gender == 1 ? 0x6b3a1e : 0x5a3a20);
         g.drawEllipse(-19, -38, 38, 14);
         g.endFill();
         g.lineStyle(0, 0, 0);
         g.beginFill(0x3a2418);
         g.drawEllipse(-10, -26, 5, 8);
         g.drawEllipse(5, -26, 5, 8);
         g.endFill();
         if(gender == 1)
         {
            g.beginFill(0xff9fc6);
            g.drawCircle(-12, -15, 3);
            g.drawCircle(12, -15, 3);
            g.endFill();
         }
         s.scaleX = s.scaleY = scale;
         return s;
      }

      /**
       * The player as the game draws them, in the clothes they wear (the avatar service's full
       * figure, IAvatarService.getFullAvatar: the clothes' pictures of skin/), put in the box
       * (w × h, its bottom centre at x, y) in place of the drawn 新手 once it is there; the drawn
       * one stays if the service cannot draw (before the libraries load, or a missing picture).
       */
      private static function dressed(holder:Sprite, avatar:String, gender:int, x:Number, y:Number, w:Number, h:Number, scale:Number) : void
      {
         var stand:Shape = figure(gender, scale);
         stand.x = x;
         stand.y = y - 60 * scale;
         holder.addChild(stand);
         if(!avatar)
         {
            return;
         }
         try
         {
            ServiceContainer.tryGetService(IAvatarService, function(svc:IAvatarService, p:Object):void
            {
               try
               {
                  var info:AvatarInfo = new AvatarInfo();
                  info.setAvatarInfoWithString(avatar);
                  var fig:DisplayObject = svc.getFullAvatar(w, h, info);
                  if(fig == null)
                  {
                     return;
                  }
                  // its pictures come in one by one and its size is its own: fit it into the
                  // box, standing on the box's bottom, while they come (for a few seconds)
                  var frames:int = 0;
                  var fit:Function = function(ev:Event = null):void
                  {
                     var b:Rectangle = fig.getBounds(fig);
                     if(b.width > 4 && b.height > 4)
                     {
                        var k:Number = Math.min(w / b.width, h / b.height);
                        fig.scaleX = fig.scaleY = k;
                        fig.x = x - (b.x + b.width / 2) * k;
                        fig.y = y - (b.y + b.height) * k;
                        fig.visible = true;
                        if(stand.parent == holder)
                        {
                           holder.removeChild(stand);
                        }
                     }
                     if(++frames > 150)
                     {
                        fig.removeEventListener(Event.ENTER_FRAME, fit);
                     }
                  };
                  fig.visible = false;
                  holder.addChild(fig);
                  fig.addEventListener(Event.ENTER_FRAME, fit);
               }
               catch(e2:Error)
               {
                  trace("[login] the figure of " + avatar + ": " + e2.message);
               }
            });
         }
         catch(e:Error)
         {
            trace("[login] the avatar service: " + e.message);
         }
      }

      private static function starterAvatar(gender:int) : String
      {
         var list:Array = page("aoqiRevivalStarterAvatars") as Array;
         return list != null && list.length > gender ? String(list[gender]) : "";
      }

      private function showProfiles() : void
      {
         this.clear("选择角色");
         var list:Array = profiles();
         for(var i:int = 0; i < MAX_PROFILES; i++)
         {
            var slot:Sprite = new Sprite();
            slot.graphics.lineStyle(2, 0xf2c45a);
            slot.graphics.beginFill(0x4a2626, 0.9);
            slot.graphics.drawRoundRect(0, 0, 170, 168, 16, 16);
            slot.graphics.endFill();
            slot.x = 35 + i * 190;
            slot.y = 52;
            this.body.addChild(slot);
            if(i < list.length)
            {
               this.fillProfile(slot, list[i]);
            }
            else
            {
               this.fillEmpty(slot);
            }
         }
      }

      private function fillProfile(slot:Sprite, p:Object) : void
      {
         var name:String = String(p.name);
         var fig:Sprite = new Sprite();
         fig.mouseEnabled = false;
         fig.mouseChildren = false;
         slot.addChild(fig);
         dressed(fig, String(p.avatar || ""), int(p.gender), 85, 132, 96, 106, 1);
         slot.addChild(label(name, 14, 0xffffff, 0, 134, 170, true, TextFormatAlign.CENTER));
         slot.buttonMode = true;
         slot.useHandCursor = true;
         var self:LoginScreen = this;
         slot.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.login(name, "");
         });
         var del:Sprite = button("删除", 46, 22, 12);
         del.x = 118;
         del.y = 6;
         del.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            e.stopPropagation();
            self.confirmDelete(name);
         });
         slot.addChild(del);
      }

      private function fillEmpty(slot:Sprite) : void
      {
         var plus:TextField = label("＋", 48, 0xf2c45a, 0, 34, 170, true, TextFormatAlign.CENTER);
         plus.height = 70;
         slot.addChild(plus);
         slot.addChild(label("创建角色", 16, 0xffffff, 0, 112, 170, true, TextFormatAlign.CENTER));
         slot.buttonMode = true;
         slot.useHandCursor = true;
         slot.mouseChildren = false;
         var self:LoginScreen = this;
         slot.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.showCreate();
         });
      }

      private function confirmDelete(name:String) : void
      {
         this.clear("删除角色");
         this.body.addChild(label("确定要删除角色“" + name + "”吗？它的精灵、物品和任务都会一起删除，不能恢复。", 14, 0xffffff, 40, 80, W - 80, false, TextFormatAlign.CENTER));
         var self:LoginScreen = this;
         var yes:Sprite = button("删除", 120, 36);
         yes.x = W / 2 - 140;
         yes.y = 150;
         yes.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            page("aoqiRevivalDeleteProfile", name);
            self.showProfiles();
         });
         var no:Sprite = button("返回", 120, 36);
         no.x = W / 2 + 20;
         no.y = 150;
         no.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.showProfiles();
         });
         this.body.addChild(yes);
         this.body.addChild(no);
      }

      private function showCreate() : void
      {
         if(profiles().length >= MAX_PROFILES)
         {
            this.showProfiles();
            this.status.text = "最多只能有" + MAX_PROFILES + "个角色，请先删除一个。";
            return;
         }
         this.clear("创建角色");
         this.genderMarks = [];
         var self:LoginScreen = this;
         // the 新手 in the red clothes, as the 2014 activation showed (the player's request: one
         // character, no 男孩/女孩 choice); a new player is a boy (clothID 0)
         this.gender = 0;
         var pick:Sprite = new Sprite();
         pick.graphics.beginFill(0x4a2626, 0.9);
         pick.graphics.drawRoundRect(0, 0, 170, 170, 16, 16);
         pick.graphics.endFill();
         var fig:Sprite = new Sprite();
         pick.addChild(fig);
         dressed(fig, starterAvatar(0), 0, 85, 160, 120, 150, 1.1);
         pick.x = 90;
         pick.y = 50;
         pick.mouseChildren = false;
         this.body.addChild(pick);
         this.body.addChild(label("奥奇名字", 14, 0xffffff, 350, 70, 100));
         this.nameField = new TextField();
         this.nameField.type = TextFieldType.INPUT;
         this.nameField.defaultTextFormat = format(14, 0x1d3550);
         this.nameField.background = true;
         this.nameField.backgroundColor = 0xffffff;
         this.nameField.border = true;
         this.nameField.borderColor = 0x8fb6e0;
         this.nameField.maxChars = 16;
         this.nameField.width = 160;
         this.nameField.height = 24;
         this.nameField.x = 350;
         this.nameField.y = 96;
         this.nameField.text = randomName();
         this.nameField.addEventListener(KeyboardEvent.KEY_DOWN, function(e:KeyboardEvent):void
         {
            if(e.keyCode == Keyboard.ENTER)
            {
               self.create();
            }
         });
         this.body.addChild(this.nameField);
         var dice:Sprite = button("随机", 60, 26, 13);
         dice.x = 516;
         dice.y = 95;
         dice.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.nameField.text = randomName();
         });
         this.body.addChild(dice);
         var ok:Sprite = button("确定", 110, 36);
         ok.x = 350;
         ok.y = 156;
         ok.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.create();
         });
         this.body.addChild(ok);
         var back:Sprite = button("返回", 90, 36);
         back.x = 476;
         back.y = 156;
         back.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.showProfiles();
         });
         this.body.addChild(back);
      }

      private function choose(g:int) : void
      {
         this.gender = g;
         for(var i:int = 0; i < this.genderMarks.length; i++)
         {
            Shape(this.genderMarks[i]).visible = i == g;
         }
      }

      private static function randomName() : String
      {
         return NAME_A[int(Math.random() * NAME_A.length)] + NAME_B[int(Math.random() * NAME_B.length)];
      }

      private function create() : void
      {
         var name:String = this.nameField.text.replace(/^\s+|\s+$/g, "");
         if(name.length == 0)
         {
            this.status.text = "请输入奥奇名字。";
            return;
         }
         for each(var p:Object in profiles())
         {
            if(String(p.name) == name)
            {
               this.status.text = "已经有叫“" + name + "”的角色了。";
               return;
            }
         }
         this.login(name, "g=" + this.gender);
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

      private function login(name:String, pass:String) : void
      {
         if(this.busy)
         {
            return;
         }
         this.busy = true;
         this.status.text = "正在连接服务器……";
         var client:ServerClient = ServerClient.instance;
         client.addEventListener(SSLEvent.onLogin, this.onLogin);
         client.login(HOST, PORT, ZONE, name, pass);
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
            page("aoqiRevivalLoggedIn", e.params.name);
            this.startGame();
         }
         else
         {
            this.status.text = String(e.params.error || "登录失败");
         }
      }
   }
}
