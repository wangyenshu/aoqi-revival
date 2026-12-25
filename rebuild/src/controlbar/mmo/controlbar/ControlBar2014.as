// REBUILT: the 2014 control bar, on its picture (Hud2014.BAR): the VIP badge, the 😉 faces, the
// chat line with its ◀ (chat record) and send buttons and the ▲ tab, then 动作 地图 人物 精灵
// 战术 好友 小屋 商城 and the 行动力 capsule. What each button opens is the live game's service
// for it (the live control bar, controlbar/controlbar.swf of 2026, opens the same ones); the
// buttons' places are the picture's. 动作's 2014 panel is lost, with nothing that lists the 2014
// actions: it says so.
package mmo.controlbar
{
   import flash.display.Bitmap;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.TimerEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.ui.Keyboard;
   import flash.utils.Timer;
   import flash.utils.getDefinitionByName;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.buddy.IBuddyListService;
   import mmo.interfaces.energy.IEnergyService;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.house.HouseType;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.map.IMapService;
   import mmo.interfaces.petpackage.IPetPackage;
   import mmo.interfaces.rmbshoppingmall.IRmbShoppingMallPanel;
   import mmo.interfaces.scenetalk.ISceneTalkService;
   import mmo.interfaces.usercard.IUserCardService;
   import mmo.interfaces.vip.IVipService;
   import mmo.interfaces.viphandbook.IVipHandbookService;
   import mmo.interfaces.house.IHouseFurnitureService;
   import mmo.loader.layer.LayerManager;

   public class ControlBar2014 extends Sprite
   {
      private var buttons:Object = {};
      private var input:TextField;
      private var energyText:TextField;
      private var vipGrey:Bitmap;
      private var chatLog:ChatLogPanel;
      private var faces:FacePanel;
      private var qiqi:Sprite = new Sprite();
      private var timer:Timer;

      // RECONSTRUCTED: the mascot in the VIP badge's pot (tools/make_vip_mascot.py: cut from the
      // official site's pictures of 2012, where it stands in the same pot at the bar's left end;
      // the one 2014 picture shows the pot without it). MASCOT_AT: its place in the 2014 picture,
      // with the blue opening of its 2012 pot on the 2014 pot's.
      [Embed(source="/art/vip-mascot-2012.png")]
      private static const Mascot:Class;
      private static const MASCOT_AT:Point = new Point(-4, 460);

      public function ControlBar2014()
      {
         super();
         this.mouseEnabled = false; // the pictures do not take clicks (a Sprite would over their whole box): only the buttons do, the rest goes to the scene
         // The bar's picture in its opaque pieces (its strip, the energy tube, the two tabs): a
         // picture takes the clicks over its whole box, and the box of the whole bar would cover
         // the scene's bottom (where players walk and the exits are).
         for each(var piece:Rectangle in [new Rectangle(0, 517, 958, 49), new Rectangle(899, 433, 56, 84), new Rectangle(192, 501, 60, 16), new Rectangle(411, 506, 78, 11)])
         {
            addChild(Hud2014.part(piece));
         }
         this.vipGrey = new Bitmap(Hud2014.piece(new Rectangle(0, 512, 86, 54)));
         this.vipGrey.x = 0 + Hud2014.PICTURE_TO_STAGE.x;
         this.vipGrey.y = 512 + Hud2014.PICTURE_TO_STAGE.y;
         this.vipGrey.filters = [new ColorMatrixFilter([0.3, 0.59, 0.11, 0, 0, 0.3, 0.59, 0.11, 0, 0, 0.3, 0.59, 0.11, 0, 0, 0, 0, 0, 1, 0])];
         this.vipGrey.visible = false;
         addChild(this.vipGrey);
         // the mascot takes no clicks (a container with neither mouseEnabled nor mouseChildren):
         // the scene under its box, and the badge's button under its petals, get them
         var mascot:Sprite = new Sprite();
         mascot.addChild(new Mascot() as Bitmap);
         mascot.x = MASCOT_AT.x + Hud2014.PICTURE_TO_STAGE.x;
         mascot.y = MASCOT_AT.y + Hud2014.PICTURE_TO_STAGE.y;
         mascot.mouseEnabled = false;
         mascot.mouseChildren = false;
         addChild(mascot);
         this.chatLog = new ChatLogPanel();
         this.chatLog.x = 90;
         this.chatLog.y = 330;
         this.makeInput();
         this.makeEnergy();
         this.addButton("vip", new Rectangle(2, 514, 82, 50), function():void
         {
            // A VIP's badge opened the VIP handbook (VIP特权); a 2014 badge sent a player without
            // VIP to the site's page for paying (VipService.gotoBecomeVip): the single-player
            // revival takes no payment, its page's 工具箱 makes the player a VIP for testing.
            var vipNow:IVipService = Calls.now(IVipService) as IVipService;
            var isVip:Boolean = false;
            try
            {
               isVip = vipNow != null && vipNow.isVip();
            }
            catch(e:Error)
            {
            }
            if(isVip)
            {
               Calls.svc(IVipHandbookService, function(h:IVipHandbookService):void
               {
                  h.show();
               }, "VipHandbookService");
            }
            else
            {
               HudTip.note("VIP要在奥奇官网用钱开通；单机复刻版不收钱，测试时在页面的工具箱里开通。", buttons["vip"] as HudButton);
            }
         }, "VIP");
         this.addButton("faces", new Rectangle(98, 523, 30, 27), this.toggleFaces, "表情", "ellipse");
         this.addButton("quick", new Rectangle(291, 524, 24, 25), this.toggleChatLog, "聊天记录", "ellipse");
         this.addButton("send", new Rectangle(316, 522, 34, 28), this.send, "发送");
         this.addButton("tab", new Rectangle(193, 502, 57, 18), this.toggleChatLog, "聊天记录");
         this.addButton("btnAction", new Rectangle(355, 520, 58, 45), this.showActions, "动作");
         this.addButton("btnMap", new Rectangle(414, 505, 76, 60), function():void
         {
            Calls.svc(IMapService, function(s:IMapService):void
            {
               s.show();
            }, "地图");
         }, "地图");
         this.addButton("btnUsercard", new Rectangle(493, 519, 69, 46), function():void
         {
            Calls.svc(IUserCardService, function(s:IUserCardService):void
            {
               s.showUserCardByUsername(UserInfo.userName);
            }, "人物");
         }, "人物");
         this.addButton("petpackage", new Rectangle(563, 519, 67, 46), function():void
         {
            Calls.svc(IPetPackage, function(s:IPetPackage):void
            {
               s.show();
            }, "精灵");
         }, "精灵");
         this.addButton("btnFormation", new Rectangle(631, 519, 59, 46), function():void
         {
            Calls.svc(IFormationService, function(s:IFormationService):void
            {
               // The first 战术 panel (formation/mainpanel_res, of the 2014 manifest): the live
               // "flexible" one asks for a later panel service (IFormationPanelServiceV2).
               s.showMainPanel(true, true, null, 0);
            }, "战术");
         }, "战术");
         this.addButton("btnFriend", new Rectangle(691, 519, 61, 46), function():void
         {
            Calls.svc(IBuddyListService, function(s:IBuddyListService):void
            {
               s.showPanel();
            }, "好友");
         }, "好友");
         this.addButton("btnHouse", new Rectangle(753, 519, 67, 46), function():void
         {
            // The house scene asks the house furniture service with getService (no download):
            // it is loaded first.
            Calls.svc(IHouseFurnitureService, function(f:IHouseFurnitureService):void
            {
               Calls.svc(IHouseService, function(s:IHouseService):void
               {
                  s.loadHouse(UserInfo.userName, HouseType.NORMAL);
               }, "小屋");
            }, "小屋");
         }, "小屋");
         this.addButton("btnShop", new Rectangle(821, 519, 75, 46), function():void
         {
            Calls.svc(IRmbShoppingMallPanel, function(s:IRmbShoppingMallPanel):void
            {
               s.showRmbShoppingMallPanel();
            }, "商城");
         }, "商城");
         this.addButton("energy", new Rectangle(900, 435, 53, 130), function():void
         {
            Calls.svc(IEnergyService, function(s:IEnergyService):void
            {
               s.showEnergyPanel();
            }, "行动力");
         }, "行动力");
         // The 奇奇 container: the later 奇奇 service (robot/roboticonservice) puts its online-time
         // badge there (RobotOnlineTime), which came out at the top left corner; kept off (the
         // player's choice).
         this.qiqi.visible = false;
         addChild(this.qiqi);
         this.timer = new Timer(3000);
         this.timer.addEventListener(TimerEvent.TIMER, this.refresh);
         this.timer.start();
         this.refresh();
         Hud2014.clickThrough(this);
      }

      public function get qiqiContainer() : Sprite
      {
         return this.qiqi;
      }

      private function addButton(name:String, r:Rectangle, fn:Function, tip:String, shape:String = "rect") : void
      {
         var b:HudButton = new HudButton(r, fn, tip, shape);
         // named as the live bar's buttons; the newbie quest's pointer finds 战术 by its name
         // (btnFormation: mmo.revival.newbie2012.Pointer2012)
         b.name = name;
         this.buttons[name] = b;
         addChild(b);
      }

      /** Lights a button as the live bar's lightIcon does (the live names: btnMap, petpackage …). */
      public function light(name:String, on:Boolean) : void
      {
         var b:HudButton = this.buttons[name] as HudButton;
         if(b != null)
         {
            b.filters = on ? [new GlowFilter(0xFFFF66, 1, 10, 10, 3, 2)] : [];
         }
      }

      private function makeInput() : void
      {
         this.input = new TextField();
         this.input.type = TextFieldType.INPUT;
         this.input.defaultTextFormat = new TextFormat("宋体", 12, 0x333333);
         this.input.maxChars = 40;
         this.input.x = 134 + Hud2014.PICTURE_TO_STAGE.x;
         this.input.y = 529 + Hud2014.PICTURE_TO_STAGE.y;
         this.input.width = 152;
         this.input.height = 18;
         this.input.addEventListener(KeyboardEvent.KEY_DOWN, function(e:KeyboardEvent):void
         {
            if(e.keyCode == Keyboard.ENTER)
            {
               send();
            }
         });
         addChild(this.input);
      }

      public function setInput(s:String) : void
      {
         this.input.text = s;
      }

      private function send() : void
      {
         var said:String = this.input.text.replace(/^\s+|\s+$/g, "");
         if(said == "")
         {
            return;
         }
         this.input.text = "";
         Calls.svc(ISceneTalkService, function(s:ISceneTalkService):void
         {
            // "0" + the words: a public message to the room (SceneTalkManager.sendMessage).
            s.say("0" + said);
         }, "说话");
      }

      private var energyPatch:Sprite;

      private function makeEnergy() : void
      {
         // Over the picture's own "99/99", once the energy service tells the player's numbers
         // (until then the picture's number stays).
         this.energyPatch = new Sprite();
         this.energyPatch.graphics.beginFill(0x1C5FB5);
         this.energyPatch.graphics.drawRoundRect(0, 0, 44, 15, 8, 8);
         this.energyPatch.graphics.endFill();
         this.energyPatch.x = 905 + Hud2014.PICTURE_TO_STAGE.x;
         this.energyPatch.y = 512 + Hud2014.PICTURE_TO_STAGE.y;
         this.energyPatch.mouseEnabled = false;
         this.energyPatch.visible = false;
         addChild(this.energyPatch);
         this.energyText = new TextField();
         var f:TextFormat = new TextFormat("Arial", 11, 0xE8E6FF, true);
         f.align = TextFormatAlign.CENTER;
         this.energyText.defaultTextFormat = f;
         this.energyText.selectable = false;
         this.energyText.mouseEnabled = false;
         this.energyText.width = 48;
         this.energyText.height = 16;
         this.energyText.x = 903 + Hud2014.PICTURE_TO_STAGE.x;
         this.energyText.y = 511 + Hud2014.PICTURE_TO_STAGE.y;
         this.energyText.filters = [new GlowFilter(0x000032, 1, 3, 3, 8, 1)];
         this.energyText.visible = false;
         addChild(this.energyText);
      }

      private function refresh(e:Event = null) : void
      {
         var en:IEnergyService = Calls.now(IEnergyService) as IEnergyService;
         if(en != null)
         {
            try
            {
               var max:int = en.getMaxEnergy();
               if(max > 0)
               {
                  this.energyText.text = en.getCurrentEnergy() + "/" + max;
                  this.energyText.visible = true;
                  this.energyPatch.visible = true;
               }
            }
            catch(err:Error)
            {
            }
         }
         var vip:IVipService = Calls.now(IVipService) as IVipService;
         if(vip != null)
         {
            try
            {
               // A player who is not a VIP sees the badge grey (RECONSTRUCTED: the picture is a
               // VIP 1's).
               this.vipGrey.visible = !vip.isVip();
            }
            catch(err2:Error)
            {
            }
         }
      }

      private function toggleChatLog() : void
      {
         if(this.chatLog.parent != null)
         {
            this.chatLog.hide();
         }
         else
         {
            LayerManager.getBaseControl().addChild(this.chatLog);
         }
      }

      public function showChatLog() : void
      {
         LayerManager.getBaseControl().addChild(this.chatLog);
      }

      public function hideChatLog() : void
      {
         this.chatLog.hide();
      }

      private function toggleFaces() : void
      {
         if(this.faces == null)
         {
            this.faces = new FacePanel();
            this.faces.x = 92;
            this.faces.y = 512 - this.faces.height;
         }
         if(this.faces.parent != null)
         {
            this.faces.hide();
         }
         else
         {
            LayerManager.getBaseControl().addChild(this.faces);
         }
      }

      private function showActions() : void
      {
         // The 2014 动作 panel is lost. The clothes of 2012–2014 (skin/a0000xx …) carry, beside standing
         // and walking, one more row of frames (the actions <direction>sn, 5 frames: the figure blinks
         // and moves its arms) and the riding and flying rows; no sitting or dancing ones. The button
         // plays that one for a few seconds, through the scene's action helper as the 2014 actions
         // went (the room sees it: SocketClient.sendAction). RECONSTRUCTED: one action, no panel.
         try
         {
            var sm:Object = getDefinitionByName("mmo.play.scene.SceneManager");
            var pm:Object = getDefinitionByName("mmo.play.player.PlayerManager");
            var scene:Object = sm.getInstance().loadedSceneInfo.scene;
            var me:Object = pm.getInstance().myPlayer;
            var now:String = String(me.currentAction() || "ldzn");
            var dir:String = now.length >= 2 ? now.substr(0, 2) : "ld";
            if(dir == "ll" || dir == "rr")
            {
               dir = dir == "ll" ? "ld" : "rd";
            }
            scene.actionHelper.doAction(dir + "sn", me, null, 3000, true);
         }
         catch(err:Error)
         {
            HudTip.note("动作面板的2014年文件已经失传。", this.buttons["btnAction"] as HudButton);
         }
      }
   }
}
