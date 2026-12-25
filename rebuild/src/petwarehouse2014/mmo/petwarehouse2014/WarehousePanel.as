// REBUILT: the 精灵仓库's window (the 2012–2014 window is lost; no picture of it was found). Drawn in
// the look of the 2014 精灵背包 (the blue panel, the parchment field, the orange balls of the bag's row:
// catalog/aoqiguide/aoqiguide2.swf): the warehouse's 精灵, 18 a page, each with its figure, name and
// level; the one chosen goes into the bag with 放入背包 (the bag takes six).
package mmo.petwarehouse2014
{
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.setTimeout;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.petwarehouse.PetWarehouseInfo;

   public class WarehousePanel extends Sprite
   {
      public static const W:int = 660;
      public static const H:int = 430;

      private static const COLS:int = 6;
      private static const ROWS:int = 3;
      private static const CW:int = 92;
      private static const CH:int = 96;
      private static const GX:int = 34;
      private static const GY:int = 62;

      private var service:PetWarehouse2014;
      private var list:Array = [];
      private var page:int = 0;
      private var chosen:PetWarehouseInfo;
      private var grid:Sprite = new Sprite();
      private var pageText:TextField;
      private var info:TextField;

      public function WarehousePanel(service:PetWarehouse2014)
      {
         super();
         this.service = service;
         this.draw();
      }

      public function setList(l:Array) : void
      {
         this.list = l || [];
         this.list.sortOn("level", Array.NUMERIC | Array.DESCENDING);
         this.chosen = null;
         this.showPage();
      }

      private function draw() : void
      {
         var self:WarehousePanel = this;
         var m:Matrix = new Matrix();
         m.createGradientBox(W, H, Math.PI / 2);
         graphics.lineStyle(4, 0x0573B2);
         graphics.beginGradientFill(GradientType.LINEAR, [0x8FE0FF, 0x0B8DE1], [1, 1], [0, 255], m);
         graphics.drawRoundRect(0, 0, W, H, 34, 34);
         graphics.endFill();
         graphics.lineStyle(2, 0xDAFAFF, 0.8);
         graphics.drawRoundRect(5, 5, W - 10, H - 10, 28, 28);
         graphics.lineStyle(2, 0xC19532);
         graphics.beginFill(0xFBEABC);
         graphics.drawRoundRect(GX - 12, GY - 12, COLS * CW + 24, ROWS * CH + 24, 18, 18);
         graphics.endFill();
         filters = [new DropShadowFilter(4, 90, 0, 0.4, 8, 8, 1, 2)];
         var tab:Sprite = new Sprite();
         var tm:Matrix = new Matrix();
         tm.createGradientBox(150, 34, Math.PI / 2);
         tab.graphics.lineStyle(3, 0x9A5A0A);
         tab.graphics.beginGradientFill(GradientType.LINEAR, [0xFFE98A, 0xF2B32A], [1, 1], [0, 255], tm);
         tab.graphics.drawRoundRect(0, 0, 150, 34, 18, 18);
         tab.graphics.endFill();
         var title:TextField = text("精灵仓库", 18, 0x7A3A00, true);
         title.filters = [new GlowFilter(0xFFFFFF, 1, 3, 3, 4)];
         title.x = 75 - title.width / 2;
         title.y = 17 - title.height / 2;
         tab.addChild(title);
         tab.x = 24;
         tab.y = -14;
         addChild(tab);
         this.grid.x = GX;
         this.grid.y = GY;
         addChild(this.grid);
         var prev:Sprite = button("上一页", 80);
         prev.x = GX;
         prev.y = H - 50;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if(self.page > 0)
            {
               self.page--;
               self.showPage();
            }
         });
         addChild(prev);
         var next:Sprite = button("下一页", 80);
         next.x = GX + 170;
         next.y = H - 50;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if((self.page + 1) * COLS * ROWS < self.list.length)
            {
               self.page++;
               self.showPage();
            }
         });
         addChild(next);
         this.pageText = text("1 / 1", 14, 0xFFFFFF, true);
         this.pageText.y = H - 47;
         addChild(this.pageText);
         this.info = text("", 13, 0xFFF4B0, true);
         this.info.x = GX + 280;
         this.info.y = H - 75;
         addChild(this.info);
         var toBag:Sprite = button("放入背包", 110);
         toBag.x = W - 150;
         toBag.y = H - 50;
         toBag.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if(self.chosen == null)
            {
               self.info.text = "先选一只精灵吧。";
               return;
            }
            self.service.sendPetToPackageWithNoPanel(self.chosen);
            // the warehouse again, once the bag has taken it
            setTimeout(function():void
            {
               self.service.viewAllPetInWarehouse(function(l:Array):void
               {
                  self.setList(l);
               });
            }, 800);
         });
         addChild(toBag);
         var close:Sprite = new Sprite();
         var cm:Matrix = new Matrix();
         cm.createGradientBox(28, 28, Math.PI / 2, -14, -14);
         close.graphics.lineStyle(2, 0xFFFFFF);
         close.graphics.beginGradientFill(GradientType.LINEAR, [0xFF7A4A, 0xD8280A], [1, 1], [0, 255], cm);
         close.graphics.drawCircle(0, 0, 14);
         close.graphics.endFill();
         close.graphics.lineStyle(3, 0xFFFFFF);
         close.graphics.moveTo(-5, -5);
         close.graphics.lineTo(5, 5);
         close.graphics.moveTo(5, -5);
         close.graphics.lineTo(-5, 5);
         close.x = W - 16;
         close.y = 16;
         close.buttonMode = true;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.hide();
         });
         addChild(close);
      }

      private function showPage() : void
      {
         while(this.grid.numChildren > 0)
         {
            this.grid.removeChildAt(0);
         }
         var pages:int = Math.max(1, Math.ceil(this.list.length / (COLS * ROWS)));
         this.page = Math.min(this.page, pages - 1);
         this.pageText.text = (this.page + 1) + " / " + pages;
         this.pageText.x = GX + 125 - this.pageText.width / 2;
         this.info.text = this.chosen != null ? this.chosen.name + "  Lv." + this.chosen.level : "仓库里有 " + this.list.length + " 只精灵";
         if(this.list.length == 0)
         {
            var none:TextField = text("仓库里还没有精灵。背包里的精灵可以“入库”放到这里。", 14, 0x7A4A0A, true);
            none.x = COLS * CW / 2 - none.width / 2;
            none.y = ROWS * CH / 2 - none.height / 2;
            this.grid.addChild(none);
            return;
         }
         for(var i:int = 0; i < COLS * ROWS; i++)
         {
            var k:int = this.page * COLS * ROWS + i;
            if(k >= this.list.length)
            {
               break;
            }
            this.grid.addChild(this.cell(this.list[k] as PetWarehouseInfo, (i % COLS) * CW, int(i / COLS) * CH));
         }
      }

      private function cell(p:PetWarehouseInfo, x:int, y:int) : Sprite
      {
         var self:WarehousePanel = this;
         var s:Sprite = new Sprite();
         var on:Boolean = this.chosen != null && this.chosen.id == p.id;
         var m:Matrix = new Matrix();
         m.createGradientBox(CW - 8, CH - 8, Math.PI / 2);
         s.graphics.lineStyle(on ? 3 : 1, on ? 0xE05A00 : 0xD89A13);
         s.graphics.beginGradientFill(GradientType.LINEAR, on ? [0xFFF6C0, 0xFFC84A] : [0xFFFDF3, 0xF8E5B5], [1, 1], [0, 255], m);
         s.graphics.drawRoundRect(0, 0, CW - 8, CH - 8, 14, 14);
         s.graphics.endFill();
         var fig:Sprite = new Sprite();
         fig.mouseEnabled = false;
         fig.mouseChildren = false;
         s.addChild(fig);
         fitPet(fig, p.raceId, (CW - 8) / 2, 34, 60, 54);
         var nm:TextField = text(p.name, 12, 0x6A3A0A, true);
         nm.x = (CW - 8) / 2 - nm.width / 2;
         nm.y = 62;
         s.addChild(nm);
         var lv:TextField = text("Lv." + p.level, 11, 0x0573B2, true);
         lv.x = CW - 8 - lv.width - 4;
         lv.y = 2;
         s.addChild(lv);
         s.x = x;
         s.y = y;
         s.buttonMode = true;
         s.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.chosen = p;
            self.showPage();
         });
         return s;
      }

      private static function fitPet(into:Sprite, raceId:int, x:Number, y:Number, w:Number, h:Number) : void
      {
         ServiceContainer.tryGetService(IPetIcon, function(svc:*, ... rest):void
         {
            try
            {
               var icon:DisplayObject = (svc as IPetIcon).getPetIcon(raceId, 1, 0, 0, true, true);
               if(icon == null)
               {
                  return;
               }
               icon.visible = false;
               into.addChild(icon);
               var tries:int = 0;
               var fit:Function = function(e:Event):void
               {
                  tries++;
                  var b:Rectangle = icon.getBounds(icon);
                  if(b.width < 4 || b.height < 4)
                  {
                     if(tries > 250)
                     {
                        icon.removeEventListener(Event.ENTER_FRAME, fit);
                     }
                     return;
                  }
                  icon.removeEventListener(Event.ENTER_FRAME, fit);
                  var k:Number = Math.min(w / b.width, h / b.height);
                  icon.scaleX = icon.scaleY = k;
                  icon.x = x - (b.x + b.width / 2) * k;
                  icon.y = y - (b.y + b.height / 2) * k;
                  icon.visible = true;
               };
               icon.addEventListener(Event.ENTER_FRAME, fit);
            }
            catch(e:Error)
            {
            }
         });
      }

      private static function button(t:String, w:int) : Sprite
      {
         var s:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(w, 30, Math.PI / 2);
         s.graphics.lineStyle(2, 0x9A5A0A);
         s.graphics.beginGradientFill(GradientType.LINEAR, [0xFFE98A, 0xF2B32A], [1, 1], [0, 255], m);
         s.graphics.drawRoundRect(0, 0, w, 30, 26, 26);
         s.graphics.endFill();
         var tf:TextField = text(t, 14, 0x7A3A00, true);
         tf.x = w / 2 - tf.width / 2;
         tf.y = 15 - tf.height / 2;
         s.addChild(tf);
         s.buttonMode = true;
         s.mouseChildren = false;
         return s;
      }

      private static function text(t:String, size:int, color:uint, bold:Boolean) : TextField
      {
         var tf:TextField = new TextField();
         tf.selectable = false;
         tf.mouseEnabled = false;
         tf.autoSize = TextFieldAutoSize.LEFT;
         tf.defaultTextFormat = new TextFormat("_sans", size, color, bold);
         tf.text = t;
         return tf;
      }

      public function hide() : void
      {
         if(!ModalDialogManager.getInstance().removeModalDialog(this) && parent != null)
         {
            parent.removeChild(this);
         }
      }
   }
}
