// REBUILT: 林林奇's 精灵球 counter in the 2012 newbie quest (the panel of the 2012 script is lost).
// After the walkthrough's picture (aoqi.100bt.com/gonglue/22580.html, May 2012): 初级精灵球 and
// 高级精灵球 side by side, each with its words, its picture (item/view1, view2: files of 2014), a
// 购买 button and its price in 金币 (200 and 500, the goods table's), and the pointer "购买一个 精灵球"
// on the 初级精灵球's button. Buying goes through the game's buy service (MaterialExtension 3_3_1).
package mmo.revival.newbie2012
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.MouseEvent;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.BuyMaterialEvent;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.material.item.IItemService;
   import mmo.loader.LoaderContainer;

   public class BallShop2012 extends Sprite
   {
      private static const ITEM:int = 4;
      /** [item, name, words, price] */
      private static const BALLS:Array = [
         [1, "初级精灵球", "价格便宜的精灵球，捕捉野生精灵的必备品。", 200],
         [2, "高级精灵球", "高效的精灵捕捉球，就是有点小贵。", 500]];

      private var onBought:Function;
      private var pointer:Pointer2012;
      private var busy:Boolean;

      public function BallShop2012(onBought:Function)
      {
         super();
         this.onBought = onBought;
         this.name = "revivalBallShop";
         this.graphics.beginFill(0x000000, 0.35);
         this.graphics.drawRect(0, 0, 960, 560);
         this.graphics.endFill();
         var p:Sprite = Draw2012.panel(470, 300);
         p.x = 245;
         p.y = 120;
         this.addChild(p);
         for(var i:int = 0; i < BALLS.length; i++)
         {
            p.addChild(this.makeHalf(i));
         }
         var line:Sprite = new Sprite();
         line.graphics.lineStyle(2, 0xE9C46A);
         line.graphics.moveTo(235, 30);
         line.graphics.lineTo(235, 270);
         p.addChild(line);
         var close:Sprite = Draw2012.closeButton();
         close.x = 452;
         close.y = 18;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            closePanel();
         });
         p.addChild(close);
      }

      public static function show(onBought:Function) : BallShop2012
      {
         var shop:BallShop2012 = new BallShop2012(onBought);
         var stage:Stage = LoaderContainer.instance.stage;
         stage.addChild(shop);
         shop.pointer = new Pointer2012("购买一个", "精灵球").pointAtName("btnBuyBall1");
         return shop;
      }

      private function makeHalf(i:int) : Sprite
      {
         var b:Array = BALLS[i];
         var h:Sprite = new Sprite();
         h.x = i * 235;
         var title:* = Draw2012.centered("<b>" + b[1] + "</b>", 21, 0x2B7FD8, 235, true, 0xFFFFFF);
         title.y = 26;
         h.addChild(title);
         var words:* = Draw2012.text(String(b[2]), 14, 0x5A3A12, false, -1, 180, "left", 3);
         words.x = 30;
         words.y = 70;
         h.addChild(words);
         var pic:Sprite = new Sprite();
         pic.x = 62;
         pic.y = 196;
         try
         {
            var view:DisplayObject = (ServiceContainer.getService(IItemService) as IItemService).getView(int(b[0]), 56, 56);
            if(view != null)
            {
               view.x = -28;
               view.y = -28;
               pic.addChild(view);
            }
         }
         catch(e:Error)
         {
         }
         h.addChild(pic);
         var buy:Sprite = Draw2012.button("购买", 76, 30);
         buy.name = "btnBuyBall" + b[0];
         buy.x = 112;
         buy.y = 172;
         buy.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            buyBall(int(b[0]), int(b[3]));
         });
         h.addChild(buy);
         var price:* = Draw2012.centered("<b>" + b[3] + " 金币</b>", 14, 0x8A5A12, 90, true);
         price.x = 105;
         price.y = 212;
         h.addChild(price);
         return h;
      }

      private function buyBall(id:int, price:int) : void
      {
         if(this.busy)
         {
            return;
         }
         this.busy = true;
         var self:BallShop2012 = this;
         ServiceContainer.tryGetService(IBuyMaterialService, function(s:*, ... rest):void
         {
            if(s == null)
            {
               self.busy = false;
               return;
            }
            self.buyWith(s as IBuyMaterialService, id);
         });
      }

      private function buyWith(svc:IBuyMaterialService, id:int) : void
      {
         var self:BallShop2012 = this;
         var onResult:Function = function(e:BuyMaterialEvent):void
         {
            svc.removeEventListener(BuyMaterialEvent.BuyMaterialResult, onResult);
            svc.removeEventListener(BuyMaterialEvent.NotEnoughMoney, onPoor);
            self.busy = false;
            if(e.isSucceed())
            {
               self.closePanel();
               if(self.onBought != null)
               {
                  self.onBought(id);
               }
            }
         };
         var onPoor:Function = function(e:BuyMaterialEvent):void
         {
            svc.removeEventListener(BuyMaterialEvent.BuyMaterialResult, onResult);
            svc.removeEventListener(BuyMaterialEvent.NotEnoughMoney, onPoor);
            self.busy = false;
            NewDialog.showFailMessage("你的金币不够哦！");
         };
         svc.addEventListener(BuyMaterialEvent.BuyMaterialResult, onResult);
         svc.addEventListener(BuyMaterialEvent.NotEnoughMoney, onPoor);
         svc.buySingleMaterial(ITEM, id, 1);
      }

      public function closePanel() : void
      {
         if(this.pointer != null)
         {
            this.pointer.remove();
         }
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
      }
   }
}
