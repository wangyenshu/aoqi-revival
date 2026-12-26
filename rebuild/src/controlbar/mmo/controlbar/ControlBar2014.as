// REBUILT: the 2014 control bar, on its picture (Hud2014.BAR): the VIP badge, the 😉 faces, the
// chat line with its ◀ (chat record) and send buttons and the ▲ tab, then 动作 地图 人物 精灵
// 战术 好友 小屋 商城 and the 行动力 capsule. What each button opens is the live game's service
// for it (the live control bar, controlbar/controlbar.swf of 2026, opens the same ones); the
// buttons' places are the picture's. 动作's 2014 panel is lost, with nothing that lists the 2014
// actions: it says so.
package mmo.controlbar
{
   import flash.display.Bitmap;
   import flash.display.GradientType;
   import flash.events.MouseEvent;
   import flash.geom.Matrix;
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

      // The 奇奇 in the VIP badge's pot: the 2014 奇奇 service (robot/roboticonservice2014) puts its
      // pictures in the 奇奇 container, which stands at this place of the 2014 picture (the 2012
      // pictures of the site show it in the same pot at the bar's left end).
      private static const QIQI_AT:Point = new Point(0, 463);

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
         this.chatLog = new ChatLogPanel();
         this.chatLog.x = 90;
         this.chatLog.y = 330;
         this.makeInput();
         this.makeEnergy();
         this.addButton("vip", new Rectangle(2, 514, 82, 50), function():void
         {
            // A VIP's badge opened the VIP handbook (VIP特权); a 2014 badge sent a player without
            // VIP to the site's page for paying (VipService.gotoBecomeVip), which is gone: the
            // handbook, with the privileges that page offered, opens for every player.
            Calls.svc(IVipHandbookService, function(h:IVipHandbookService):void
            {
               h.show();
            }, "VipHandbookService");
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
         this.addEquip();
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
         // The 奇奇 container (IControlBarService.getQiQiContainer): the 奇奇 takes the clicks on
         // its picture only, the rest of its box goes to the badge's button and the scene.
         this.qiqi.x = QIQI_AT.x + Hud2014.PICTURE_TO_STAGE.x;
         this.qiqi.y = QIQI_AT.y + Hud2014.PICTURE_TO_STAGE.y;
         this.qiqi.mouseEnabled = false;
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

      /**
       * The 装备 badge on the 战术 button (RECONSTRUCTED from the later 精灵手册's page 精灵捕捉: "战斗前，
       * 点击装备", a helmet over the 战 button): it opens the 战斗道具 panel, where a 精灵球 is armed
       * (mmo.revival.BattleItems2014, in play.swf).
       */
      private function addEquip() : void
      {
         var b:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(30, 30, Math.PI / 2, -15, -15);
         b.graphics.lineStyle(2, 0xFFFFFF);
         b.graphics.beginGradientFill(GradientType.LINEAR, [0xBFE6FF, 0x2F6EB5], [1, 1], [0, 255], m);
         b.graphics.drawCircle(0, 0, 15);
         b.graphics.endFill();
         // a helmet: its dome and visor
         b.graphics.lineStyle(1.5, 0x22406E);
         b.graphics.beginFill(0xE8EEF6);
         b.graphics.moveTo(-9, 5);
         b.graphics.curveTo(-9, -10, 0, -10);
         b.graphics.curveTo(9, -10, 9, 5);
         b.graphics.lineTo(-9, 5);
         b.graphics.endFill();
         b.graphics.beginFill(0x3A8FE0);
         b.graphics.drawRect(-6, -3, 12, 4);
         b.graphics.endFill();
         var tag:TextField = new TextField();
         tag.defaultTextFormat = new TextFormat("宋体", 11, 0xFFFFFF, true, null, null, null, null, TextFormatAlign.CENTER);
         tag.width = 34;
         tag.height = 16;
         tag.text = "装备";
         tag.selectable = false;
         tag.mouseEnabled = false;
         tag.filters = [new GlowFilter(0x8A3A00, 1, 3, 3, 8)];
         tag.x = -17;
         tag.y = 6;
         b.addChild(tag);
         b.x = 646 + Hud2014.PICTURE_TO_STAGE.x;
         b.y = 506 + Hud2014.PICTURE_TO_STAGE.y;
         b.buttonMode = true;
         b.mouseChildren = false;
         b.name = "btnBattleItem";
         b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            try
            {
               Object(getDefinitionByName("mmo.revival.BattleItems2014")).show();
            }
            catch(err:Error)
            {
            }
         });
         addChild(b);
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
