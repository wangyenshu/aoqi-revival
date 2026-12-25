// REBUILT: the 2014 个人信息 card (IUserCardService). The 2014 module and its pictures are lost, and
// no picture of the 2014 card was found (the CDN's card is the 2026 one, with the tabs of later
// years: 勋章, 称号 …). RECONSTRUCTED, in the look of the 2014 interface that survives (the 精灵背包
// of the 2014 奥奇指引 book: a blue panel, a parchment card, a dark blue field): the player's figure
// on the card with the name under it, and the player's numbers the server keeps (UserDisplay 17_0:
// 奥奇号, 战斗力, 精灵, the highest level, days played) with the money; buttons to the player's 精灵,
// 小屋 and 换装 (Wardrobe). Another player's card shows what the room knows of them (their name and figure).
// Update 17: the card's 物品栏 (a tab beside 资料): the player's things by kind, 道具 (精灵球, 精灵道具,
// 战斗道具 …), 收集品 (what was gathered, quest items, scrolls), 家园 (seeds, crops, furniture) and
// 精灵蛋, each a grid of pictures with the amount, the name and description on the pointer (the
// kinds and the cells after the later card's 物品 page, materialpanel, without its later kinds).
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
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialServiceEvent;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.petegg.IPetEggService;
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
      private var tabs:Sprite;
      private var info:Array;
      private var kind:int = 0;
      private var page:int = 0;

      // the 物品栏's kinds: name and the item types (ItemTypes) and material types it lists
      private static const KINDS:Array = [
         ["道具", [6, 7, 8, 10], []],
         ["收集品", [1, 2, 3, 4, 5], []],
         ["家园", [9], [10, 2]],
         ["精灵蛋", [11], [-1]]];
      private static const COLS:int = 5;
      private static const ROWS:int = 3;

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
         if(self)
         {
            this.tabs = new Sprite();
            this.tabs.x = 226;
            this.tabs.y = 6;
            this.panel.addChild(this.tabs);
            this.drawTabs(false);
         }
         this.rows(self ? [["奥奇号", "…"], ["战斗力", "…"]] : [["昵称", name]]);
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
         this.info = [["奥奇号", String(p.uid)], ["战斗力", String(p.zdl)], ["精灵", p.pc + " 只"], ["最高等级", "Lv." + p.mpl], ["来到奥奇", p.rt + " 天"], ["VIP", int(p.vipl) > 0 ? "VIP " + p.vipl : "未开通"], ["金币", String(gold)], ["钻石", String(diamonds)]];
         if(this.tabs == null || !this.showingItems)
         {
            this.rows(this.info);
         }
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

      private var showingItems:Boolean = false;

      // 资料 and 物品栏, above the field
      private function drawTabs(items:Boolean) : void
      {
         this.showingItems = items;
         while(this.tabs.numChildren > 0)
         {
            this.tabs.removeChildAt(0);
         }
         var a:Sprite = UI.tab("资料", !items, 92);
         var b:Sprite = UI.tab("物品栏", items, 92);
         b.x = 100;
         a.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            drawTabs(false);
            rows(info != null ? info : [["奥奇号", "…"]]);
         });
         b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            drawTabs(true);
            page = 0;
            items2();
         });
         this.tabs.addChild(a);
         this.tabs.addChild(b);
      }

      private function mine(k:int) : Array
      {
         var list:Array = [];
         try
         {
            var items:IItemService = ServiceContainer.getService(IItemService) as IItemService;
            for each(var t:int in KINDS[k][1])
            {
               list = list.concat(items.getMyItemsByType(t) || []);
            }
            for each(var m:int in KINDS[k][2])
            {
               var ms:IMaterialService = m == -1 ? ServiceContainer.getService(IPetEggService) as IMaterialService : ServiceContainer.getMaterialService(m);
               if(ms != null)
               {
                  list = list.concat(ms.getMyMaterials() || []);
               }
            }
         }
         catch(e:Error)
         {
         }
         return list.filter(function(u:*, ... rest):Boolean
         {
            return u is UserMaterial && UserMaterial(u).quantity > 0;
         });
      }

      // the 物品栏: the kinds along the top, a grid of the things of the kind chosen
      private function items2() : void
      {
         while(this.field.numChildren > 0)
         {
            this.field.removeChildAt(0);
         }
         for(var k:int = 0; k < KINDS.length; k++)
         {
            var kb:Sprite = UI.button(KINDS[k][0], 66, 22, 12);
            kb.alpha = k == this.kind ? 1 : 0.6;
            kb.x = 8 + k * 71;
            kb.y = 6;
            kb.name = "kind" + k;
            kb.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               kind = int(String(e.currentTarget.name).substr(4));
               page = 0;
               items2();
            });
            this.field.addChild(kb);
         }
         var list:Array = this.mine(this.kind);
         var per:int = COLS * ROWS;
         var pages:int = Math.max(1, Math.ceil(list.length / per));
         this.page = Math.max(0, Math.min(this.page, pages - 1));
         for(var i:int = 0; i < per; i++)
         {
            var cell:Sprite = new Sprite();
            UI.box(cell.graphics, 0, 0, 50, 50, 10, 0x2D7FC0, 0x1E66A8, 0x35ABDB, 1);
            cell.x = 13 + (i % COLS) * 55;
            cell.y = 34 + int(i / COLS) * 54;
            this.field.addChild(cell);
            var u:UserMaterial = list[this.page * per + i] as UserMaterial;
            if(u != null)
            {
               this.fillCell(cell, u);
            }
         }
         if(list.length == 0)
         {
            var none:TextField = UI.centered("这里还没有东西", 13, 0xDAFAFF, 296);
            none.y = 92;
            this.field.addChild(none);
         }
         if(pages > 1)
         {
            var n:TextField = UI.centered((this.page + 1) + "/" + pages, 12, 0xFFFFFF, 60, true);
            n.x = 118;
            n.y = 196;
            this.field.addChild(n);
            var l:Sprite = UI.arrow(true);
            l.scaleX = l.scaleY = 0.7;
            l.x = 110;
            l.y = 205;
            l.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               if(page > 0)
               {
                  page--;
                  items2();
               }
            });
            this.field.addChild(l);
            var r:Sprite = UI.arrow(false);
            r.scaleX = r.scaleY = 0.7;
            r.x = 186;
            r.y = 205;
            r.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               if(page < pages - 1)
               {
                  page++;
                  items2();
               }
            });
            this.field.addChild(r);
         }
      }

      private function fillCell(cell:Sprite, u:UserMaterial) : void
      {
         try
         {
            var m:Material = u.material;
            if(m != null)
            {
               TipsManager.getInstance().addComplexTips(cell, m.name, m.description);
            }
            var ms:IMaterialService = ServiceContainer.getMaterialService(u.materialType);
            var view:MaterialViewContainer = ms.getView(u.materialId, 0, 0, false);
            var pic:Sprite = new Sprite();
            pic.mouseEnabled = false;
            pic.mouseChildren = false;
            cell.addChild(pic);
            view.addEventListener(MaterialServiceEvent.onGetView, function(e:MaterialServiceEvent):void
            {
               var d:DisplayObject = e.view;
               if(d == null)
               {
                  return;
               }
               DisplayUtil.scaleDisplay(d, 40, 40);
               DisplayUtil.middleDisplay(d, 50, 50);
               pic.addChild(d);
            });
            view.startLoad();
         }
         catch(err:Error)
         {
         }
         var q:TextField = UI.text(String(u.quantity), 11, 0xFFFFFF, true, 0x0B3A62);
         q.mouseEnabled = false;
         q.x = 48 - q.width;
         q.y = 33;
         cell.addChild(q);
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
         // the player's clothes (Wardrobe; the CDN's DressRoomService is the later 试衣间)
         this.closeUserCard();
         Wardrobe.open();
      }
   }
}
