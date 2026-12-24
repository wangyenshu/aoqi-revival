// REBUILT: the 2014 个人信息 card (IUserCardService). The 2014 module and its pictures are lost, and
// no picture of the 2014 card was found (the CDN's card is the 2026 one, with the tabs of later
// years: 勋章, 称号 …). RECONSTRUCTED, in the look of the 2014 interface that survives (the 精灵背包
// of the 2014 奥奇指引 book: a blue panel, a parchment card, a dark blue field): the player's figure
// on the card with the name under it, and the player's numbers the server keeps (UserDisplay 17_0:
// 奥奇号, 战斗力, 精灵, the highest level, days played) with the money; buttons to the player's 精灵,
// 小屋 and 换装. Another player's card shows what the room knows of them (their name and figure).
package mmo.usercard2014
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.petpackage.IPetPackage;
   import mmo.interfaces.usercard.IUserCardService;
   import mmo.loader.layer.LayerManager;

   public class UserCardService extends EventDispatcher implements IUserCardService
   {
      private static const W:int = 540;
      private static const H:int = 330;
      private var panel:Sprite;
      private var field:Sprite;

      public function UserCardService()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showUserCardByUsername(param1:String = "", param2:String = "0#1#2#5#9#11") : void
      {
         var self:Boolean = param1 == "" || param1 == UserInfo.userName;
         this.show(self ? UserInfo.userName : param1, self);
      }

      public function showUserCardByNickname(param1:String, param2:String = "0#1#2#5#9#11") : void
      {
         this.show(param1, param1 == UserInfo.nickName || param1 == UserInfo.userName);
      }

      public function showSelfUserCardWithExt(param1:String) : void
      {
         this.show(UserInfo.userName, true);
      }

      public function showArenaDefendFormationPanel(param1:String, param2:int = 1, param3:int = -1) : void
      {
      }

      public function closeUserCard() : void
      {
         if(this.panel != null && this.panel.parent != null)
         {
            this.panel.parent.removeChild(this.panel);
         }
      }

      private function show(name:String, self:Boolean) : void
      {
         if(this.panel != null && this.panel.parent != null)
         {
            this.closeUserCard();
            return;
         }
         this.panel = new Sprite();
         var g:* = this.panel.graphics;
         UI.box(g, 0, 0, W, H, 34, 0x8FE0FF, 0x0B8DE1, 0x0573B2, 4);
         g.lineStyle(2, 0xDAFAFF, 0.8);
         g.drawRoundRect(5, 5, W - 10, H - 10, 28, 28);
         g.lineStyle();
         // the title tab
         var tab:Sprite = new Sprite();
         UI.box(tab.graphics, 0, 0, 150, 34, 18, 0xFFE98A, 0xF2B32A, 0x9A5A0A, 3);
         var title:TextField = UI.centered("个人信息", 18, 0x7A3A00, 150, true, 0xFFFFFF);
         title.y = 6;
         tab.addChild(title);
         tab.x = 24;
         tab.y = -14;
         this.panel.addChild(tab);
         // the card with the figure
         var card:Sprite = new Sprite();
         UI.box(card.graphics, 0, 0, 190, 270, 16, 0xD89A13, 0xC19532, 0x8A5A0A, 2);
         UI.box(card.graphics, 6, 6, 178, 258, 12, 0xFFF1CC, 0xFBEABC, -1);
         card.graphics.lineStyle(1, 0xEED9A0, 0.7);
         card.graphics.drawCircle(95, 120, 70);
         card.graphics.drawCircle(95, 120, 50);
         card.graphics.lineStyle();
         try
         {
            var avatar:IAvatarService = ServiceContainer.getService(IAvatarService) as IAvatarService;
            var fig:DisplayObject = self ? avatar.getFullAvatar(150, 200) : null;
            if(fig != null)
            {
               // its origin is at its feet, in the middle
               fig.x = 95;
               fig.y = 212;
               card.addChild(fig);
            }
         }
         catch(e:Error)
         {
         }
         UI.box(card.graphics, 20, 228, 150, 26, 8, 0xFFFBEF, 0xFCEFD0, 0xE8CF8E, 1);
         var nm:TextField = UI.centered(self ? UserInfo.nickName || name : name, 14, 0x6A3A0A, 150, true);
         nm.x = 20;
         nm.y = 231;
         card.addChild(nm);
         card.x = 22;
         card.y = 34;
         this.panel.addChild(card);
         // the numbers
         this.field = new Sprite();
         UI.box(this.field.graphics, -4, -4, 304, 218, 16, 0x35ABDB, 0x2D93C8, 0x0573B2, 2);
         UI.box(this.field.graphics, 0, 0, 296, 210, 12, 0x134C79, 0x175DA3, -1);
         this.field.x = 226;
         this.field.y = 38;
         this.panel.addChild(this.field);
         this.rows(self ? [["奥奇号", "…"], ["战斗力", "…"]] : [["昵称", name], ["", "其他奥奇的资料在单机模式里看不到哦"]]);
         if(self)
         {
            SocketClient.instance.addEventListener("17_0", this.onInfo);
            SocketClient.instance.sendXtMessage("UserDisplayExtension", "17_0", {});
            var bx:int = 226;
            for each(var b:Array in [["我的精灵", this.onPets], ["我的小屋", this.onHouse], ["换装", this.onDress]])
            {
               var btn:Sprite = UI.button(b[0], 92, 26, 13);
               btn.x = bx;
               btn.y = 266;
               btn.addEventListener(MouseEvent.CLICK, b[1]);
               this.panel.addChild(btn);
               bx += 102;
            }
         }
         var close:Sprite = UI.closeButton();
         close.x = W - 10;
         close.y = 10;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            closeUserCard();
         });
         this.panel.addChild(close);
         this.panel.x = int((960 - W) / 2);
         this.panel.y = 100;
         LayerManager.getBaseApp().addChild(this.panel);
      }

      private function onInfo(e:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener("17_0", this.onInfo);
         var p:Object = e.params;
         var gold:int = 0;
         var diamonds:int = 0;
         try
         {
            var ms:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
            gold = ms.getMoneyByMoneytpye(MoneyType.NORMAL_JIN_BI);
            diamonds = ms.getMoneyByMoneytpye(MoneyType.DIAMOND);
         }
         catch(err:Error)
         {
         }
         this.rows([["奥奇号", String(p.uid)], ["战斗力", String(p.zdl)], ["精灵", p.pc + " 只"], ["最高等级", "Lv." + p.mpl], ["来到奥奇", p.rt + " 天"], ["VIP", int(p.vipl) > 0 ? "VIP " + p.vipl : "未开通"], ["金币", String(gold)], ["钻石", String(diamonds)]]);
      }

      private function rows(list:Array) : void
      {
         while(this.field.numChildren > 0)
         {
            this.field.removeChildAt(0);
         }
         for(var i:int = 0; i < list.length; i++)
         {
            var r:Sprite = new Sprite();
            UI.box(r.graphics, 0, 0, 276, 22, 10, 0x2D7FC0, 0x1E66A8, 0x35ABDB, 1);
            var k:TextField = UI.text(list[i][0], 13, 0xFFE680, true);
            k.x = 10;
            k.y = 2;
            r.addChild(k);
            var v:TextField = UI.text(list[i][1], 13, 0xFFFFFF, true);
            v.x = list[i][0] == "" ? 10 : 96;
            v.y = 2;
            r.addChild(v);
            r.x = 10;
            r.y = 8 + i * 25;
            this.field.addChild(r);
         }
      }

      private function onPets(e:MouseEvent) : void
      {
         this.closeUserCard();
         ServiceContainer.tryGetService(IPetPackage, function(s:*, ... rest):void
         {
            (s as IPetPackage).show();
         });
      }

      private function onHouse(e:MouseEvent) : void
      {
         this.closeUserCard();
         ServiceContainer.tryGetService(IHouseService, function(s:*, ... rest):void
         {
            (s as IHouseService).loadHouse(UserInfo.userName);
         });
      }

      private function onDress(e:MouseEvent) : void
      {
         this.closeUserCard();
         ServiceContainer.tryGetService("DressRoomService", function(s:*, ... rest):void
         {
            (s as IShowPanel).showPanel();
         });
      }
   }
}
