// REBUILT: the 2014 奥奇商城. Its module and its pictures (rmbshoppingmall.swf, rmbshoppingmall_res.swf
// of the 2014 manifest) are lost and no screenshot of it was found. What survives of it is put in
// a frame drawn after them:
//   - the 2014 rolling ad (rmbshoppingmall/rmbshoppingrollingpanel6.swf, uploaded 2014-02-20: 最强
//     推荐 金币礼包 …), shown at the left of the 推荐 page as the 2014 mall showed its rolling ads;
//   - the 2014 item panels (rmbshoppingmall/rmbshoppingpanel/materialpanel{type}_{id}.swf, 64 of
//     them, 2014: the suits 暗影骑士 …, the 精灵 eggs, the 礼包), shown one at a time at its right;
//     their 购买 / 全套购买 buttons buy (buy_{type}_{id}, btnSetBuy_{suit}, as their 2014 code did);
//   - shelves of the goods sold for 钻石 (tools/gen_mall2014.py: those of the goods table whose
//     pictures are of 2014): 礼包, 服装 (suits and single clothes), 精灵 (eggs), 道具.
// Buying opens the 2014 buy panel (buymaterial/buymaterialpanel.swf) of the buy service. RECONSTRUCTED:
// the frame, the tabs and the shelves.
package mmo.mall2014
{
   import flash.display.DisplayObject;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.goods.Goods;
   import mmo.interfaces.material.goods.IGoodsService;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.loader.scheduler.ResScheduler;

   public class MallPanel extends Sprite
   {
      public static const W:int = 920;
      public static const H:int = 500;
      public static const TAB_HOME:int = 0;
      public static const TAB_PACKS:int = 1;
      public static const TAB_CLOTHES:int = 2;
      public static const TAB_PETS:int = 3;
      public static const TAB_ITEMS:int = 4;
      private static const TABS:Array = ["推荐", "礼包", "服装", "精灵", "道具"];
      /** The 2014 item panels that survive (rmbshoppingmall/rmbshoppingpanel/, type_id). */
      public static const PANELS:Array = ["1_145", "1_376", "1_405", "1_476", "1_486", "1_506", "1_555", "1_565", "1_640", "1_643", "1_647", "1_658", "1_673", "1_723", "1_725", "1_741", "1_775", "1_811", "1_842", "1_851", "1_856", "1_864", "1_871", "1_956", "1_988",
         "9_115", "9_129", "9_141", "9_148", "9_246", "9_274", "9_276", "9_292", "9_297", "9_303", "9_318", "9_325",
         "109_7", "109_13", "109_16", "109_41", "109_71", "109_75", "109_151", "109_152", "109_183", "109_195", "109_196", "109_218", "109_252", "109_277", "109_280", "109_283", "109_284", "109_308", "109_329", "109_330", "109_347", "109_348", "109_349", "109_378", "109_380", "109_420"];
      private static const CONTENT_Y:int = 92;
      private static const PER_PAGE:int = 10;

      private var tab:int = 0;
      private var page:int = 0;
      private var panelIndex:int = 0;
      private var suitsShown:Boolean = true;
      private var tabs:Sprite = new Sprite();
      private var content:Sprite = new Sprite();
      private var money:TextField;

      public function MallPanel()
      {
         super();
         UI.iceFrame(graphics, W, H);
         // the title plate
         var plate:Sprite = new Sprite();
         UI.box(plate.graphics, 0, 0, 220, 40, 22, 0xFFF4A0, 0xF4B22A, 0x9A5A0A, 3);
         var title:TextField = UI.centered("奥奇商城", 24, 0xB8360A, 220, true, 0xFFFFFF);
         title.y = 5;
         plate.addChild(title);
         plate.x = (W - 220) / 2;
         plate.y = -12;
         addChild(plate);
         this.tabs.x = 24;
         this.tabs.y = 46;
         addChild(this.tabs);
         addChild(this.content);
         this.money = UI.text("", 13, UI.NAVY, true);
         this.money.x = W - 230;
         this.money.y = 52;
         addChild(this.money);
         var close:Sprite = UI.closeButton();
         close.x = W - 14;
         close.y = 14;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            hide();
         });
         addChild(close);
      }

      public function hide() : void
      {
         if(parent != null)
         {
            parent.removeChild(this);
         }
      }

      public function open(tab:int) : void
      {
         this.tab = Math.max(0, Math.min(TABS.length - 1, tab));
         this.page = 0;
         this.draw();
      }

      private function draw() : void
      {
         while(this.tabs.numChildren > 0)
         {
            this.tabs.removeChildAt(0);
         }
         for(var i:int = 0; i < TABS.length; i++)
         {
            var t:Sprite = UI.tab(TABS[i], i == this.tab);
            t.x = i * 100;
            t.name = String(i);
            t.addEventListener(MouseEvent.CLICK, this.onTab);
            this.tabs.addChild(t);
         }
         var diamonds:int = 0;
         var gold:int = 0;
         try
         {
            var ms:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
            diamonds = ms.getMoneyByMoneytpye(MoneyType.DIAMOND);
            gold = ms.getMoneyByMoneytpye(MoneyType.NORMAL_JIN_BI);
         }
         catch(e:Error)
         {
         }
         this.money.text = "我的钻石：" + diamonds + "    金币：" + gold;
         while(this.content.numChildren > 0)
         {
            this.content.removeChildAt(0);
         }
         this.content.graphics.clear();
         if(this.tab == TAB_HOME)
         {
            this.drawHome();
         }
         else
         {
            this.drawShelf();
         }
      }

      private function onTab(e:MouseEvent) : void
      {
         this.tab = int((e.currentTarget as Sprite).name);
         this.page = 0;
         this.draw();
      }

      // ───────────── 推荐: the 2014 rolling ad and the 2014 item panels ─────────────

      private function drawHome() : void
      {
         var left:Sprite = new Sprite();
         left.x = 22;
         left.y = CONTENT_Y;
         this.content.addChild(left);
         ResScheduler.getResource("rmbshoppingmall/rmbshoppingrollingpanel6", function(mc:MovieClip):void
         {
            if(mc == null)
            {
               return;
            }
            mc.scaleX = mc.scaleY = 0.82;
            left.addChild(mc);
            hookRolling(mc);
            hookButtons(mc);
         }, "mmo.rmbshoppingmall.RmbshoppingmallRollingAds6");
         this.drawPanel();
      }

      /** The 2014 rolling ad: an ad of 50 frames each; its tabs (btnad0 …) show one while the mouse is on them. */
      private function hookRolling(mc:MovieClip) : void
      {
         var n:int = int(mc.totalFrames / 50);
         for(var i:int = 0; i < n; i++)
         {
            var b:InteractiveObject = mc.getChildByName("btnad" + i) as InteractiveObject;
            if(b == null)
            {
               continue;
            }
            b.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
            {
               var k:int = int(InteractiveObject(e.currentTarget).name.charAt(5));
               mc.gotoAndStop(k * 50 + 1);
            });
            b.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
            {
               mc.play();
            });
         }
      }

      private function drawPanel() : void
      {
         var right:Sprite = new Sprite();
         right.x = 372;
         right.y = CONTENT_Y + 4;
         right.graphics.lineStyle(2, 0x9FD3EE);
         right.graphics.beginFill(0xFFFFFF, 0.5);
         right.graphics.drawRoundRect(-4, -4, 528, 368, 16, 16);
         right.graphics.endFill();
         this.content.addChild(right);
         var key:String = PANELS[this.panelIndex];
         var holder:Sprite = new Sprite();
         right.addChild(holder);
         ResScheduler.getResource("rmbshoppingmall/rmbshoppingpanel/materialpanel" + key, function(mc:MovieClip):void
         {
            if(mc == null)
            {
               return;
            }
            mc.scaleX = mc.scaleY = 0.92;
            holder.addChild(mc);
            hookButtons(mc);
         }, "mmo.rmbshoppingmall.MaterialPanel" + key);
         var prev:Sprite = UI.arrow(true);
         prev.x = 372 + 8;
         prev.y = CONTENT_Y + 384;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            panelIndex = (panelIndex + PANELS.length - 1) % PANELS.length;
            draw();
         });
         this.content.addChild(prev);
         var next:Sprite = UI.arrow(false);
         next.x = 372 + 512;
         next.y = CONTENT_Y + 384;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            panelIndex = (panelIndex + 1) % PANELS.length;
            draw();
         });
         this.content.addChild(next);
         var count:TextField = UI.centered((this.panelIndex + 1) + " / " + PANELS.length + "   " + this.panelName(key), 13, UI.NAVY, 460, true);
         count.x = 372 + 32;
         count.y = CONTENT_Y + 375;
         this.content.addChild(count);
      }

      private function panelName(key:String) : String
      {
         var p:Array = key.split("_");
         try
         {
            if(int(p[0]) == MaterialTypes.CLOTHES)
            {
               return (ServiceContainer.getService(IClothesService) as IClothesService).getSuitDataById(int(p[1])).suitName;
            }
            return ServiceContainer.getMaterialService(int(p[0])).getMaterialById(int(p[1])).name;
         }
         catch(e:Error)
         {
         }
         return "";
      }

      /** The buttons of the 2014 panels, by their names (as the 2014 mall's code read them). */
      private function hookButtons(mc:MovieClip) : void
      {
         mc.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            var n:String = e.target != null && e.target.name != null ? String(e.target.name) : "";
            if(n.indexOf("btnSetBuy_") == 0)
            {
               buySuit(int(n.substr(10)));
            }
            else if(n.indexOf("buy_") == 0)
            {
               var p:Array = n.substr(4).split("_");
               buy(int(p[0]), int(p[1]));
            }
         });
      }

      // ───────────── the shelves ─────────────

      private function goods() : Array
      {
         switch(this.tab)
         {
            case TAB_PACKS:
               return Goods2014.PACKS.map(function(id:int, ... rest):Array
               {
                  return [MaterialTypes.TYPE_PACK, id];
               });
            case TAB_CLOTHES:
               if(this.suitsShown)
               {
                  return Goods2014.SUITS.map(function(id:int, ... rest):Array
                  {
                     return [-1, id];
                  });
               }
               return Goods2014.CLOTHES.map(function(id:int, ... rest):Array
               {
                  return [MaterialTypes.CLOTHES, id];
               });
            case TAB_PETS:
               return Goods2014.EGGS.map(function(id:int, ... rest):Array
               {
                  return [MaterialTypes.PET_EGG, id];
               });
            case TAB_ITEMS:
               return Goods2014.ITEMS.map(function(id:int, ... rest):Array
               {
                  return [MaterialTypes.ITEM, id];
               });
         }
         return [];
      }

      private function drawShelf() : void
      {
         var list:Array = this.goods();
         var pages:int = Math.max(1, Math.ceil(list.length / PER_PAGE));
         this.page = Math.max(0, Math.min(this.page, pages - 1));
         if(this.tab == TAB_CLOTHES)
         {
            var suits:Sprite = UI.tab("套装", this.suitsShown, 70);
            suits.x = 24;
            suits.y = CONTENT_Y;
            suits.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               suitsShown = true;
               page = 0;
               draw();
            });
            this.content.addChild(suits);
            var singles:Sprite = UI.tab("单件", !this.suitsShown, 70);
            singles.x = 100;
            singles.y = CONTENT_Y;
            singles.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               suitsShown = false;
               page = 0;
               draw();
            });
            this.content.addChild(singles);
         }
         var top:int = CONTENT_Y + (this.tab == TAB_CLOTHES ? 38 : 4);
         for(var i:int = 0; i < PER_PAGE; i++)
         {
            var g:Array = list[this.page * PER_PAGE + i] as Array;
            if(g == null)
            {
               break;
            }
            var cell:Sprite = this.cell(int(g[0]), int(g[1]));
            cell.x = 24 + (i % 5) * 176;
            cell.y = top + int(i / 5) * 172;
            this.content.addChild(cell);
         }
         var info:TextField = UI.centered("第 " + (this.page + 1) + " / " + pages + " 页", 13, UI.NAVY, 200, true);
         info.x = (W - 200) / 2;
         info.y = H - 40;
         this.content.addChild(info);
         var prev:Sprite = UI.arrow(true);
         prev.x = W / 2 - 130;
         prev.y = H - 31;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            page = (page + pages - 1) % pages;
            draw();
         });
         this.content.addChild(prev);
         var next:Sprite = UI.arrow(false);
         next.x = W / 2 + 130;
         next.y = H - 31;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            page = (page + 1) % pages;
            draw();
         });
         this.content.addChild(next);
      }

      /** One good: its picture, name and price in 钻石, and 购买. type −1: a suit. */
      private function cell(type:int, id:int) : Sprite
      {
         var c:Sprite = new Sprite();
         UI.box(c.graphics, 0, 0, 166, 164, 16, 0xFFFFFF, 0xDDF2FD, 0x8FC8E8, 2);
         UI.box(c.graphics, 33, 8, 100, 92, 12, 0xF4FBFF, 0xC9E9F9, 0xB5DCF0, 1);
         var name:String = "";
         var rmb:int = 0;
         var viewType:int = type;
         var viewId:int = id;
         try
         {
            if(type == -1)
            {
               var suit:ClothesSuit = (ServiceContainer.getService(IClothesService) as IClothesService).getSuitDataById(id);
               name = suit.suitName;
               for each(var cid:int in suit.clothesList)
               {
                  rmb += this.rmbOf(MaterialTypes.CLOTHES, cid);
               }
               viewType = MaterialTypes.CLOTHES;
               viewId = suit.clothesList[0];
            }
            else
            {
               var m:Material = ServiceContainer.getMaterialService(type).getMaterialById(id);
               name = m != null ? m.name : String(id);
               rmb = this.rmbOf(type, id);
            }
         }
         catch(e:Error)
         {
         }
         try
         {
            var view:DisplayObject = ServiceContainer.getMaterialService(viewType).getView(viewId, 80, 80);
            if(view != null)
            {
               view.x = 43;
               view.y = 14;
               c.addChild(view);
            }
         }
         catch(e2:Error)
         {
         }
         var n:TextField = UI.centered(name, 12, UI.NAVY, 166, true);
         n.y = 104;
         c.addChild(n);
         var p:TextField = UI.centered(rmb + " 钻石" + (type == -1 ? "（全套）" : ""), 12, 0xD2400A, 166, true);
         p.y = 118;
         c.addChild(p);
         var b:Sprite = UI.button(type == -1 ? "全套购买" : "购买", 76);
         b.x = 45;
         b.y = 139;
         b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if(type == -1)
            {
               buySuit(id);
            }
            else
            {
               buy(type, id);
            }
         });
         c.addChild(b);
         return c;
      }

      private function rmbOf(type:int, id:int) : int
      {
         try
         {
            var g:Goods = (ServiceContainer.getService(IGoodsService) as IGoodsService).getGoods(type, id);
            return g == null ? 0 : g.commonRMB;
         }
         catch(e:Error)
         {
         }
         return 0;
      }

      // ───────────── buying ─────────────

      private function buy(type:int, id:int) : void
      {
         ServiceContainer.tryGetService(IBuyMaterialService, function(s:*, ... rest):void
         {
            try
            {
               (s as IBuyMaterialService).showBuySingleMaterialPanel(type, id, 1);
            }
            catch(e:Error)
            {
               NewDialog.showFailMessage("现在买不了这个商品哦！");
            }
         });
      }

      private function buySuit(suitId:int) : void
      {
         var clothes:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         var suit:ClothesSuit = clothes == null ? null : clothes.getSuitDataById(suitId);
         if(suit == null)
         {
            return;
         }
         var all:Boolean = true;
         for each(var cid:int in suit.clothesList)
         {
            if(!clothes.hasMaterial(cid))
            {
               all = false;
               break;
            }
         }
         if(all)
         {
            NewDialog.showSucceedMessage("你已经全套拥有了！");
            return;
         }
         ServiceContainer.tryGetService(IBuyMaterialService, function(s:*, ... rest):void
         {
            try
            {
               (s as IBuyMaterialService).showBuyMulClothMaterialPanel(suit.clothesList);
            }
            catch(e:Error)
            {
               NewDialog.showFailMessage("现在买不了这套衣服哦！");
            }
         });
      }
   }
}
