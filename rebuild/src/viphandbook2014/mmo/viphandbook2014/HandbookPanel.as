// REBUILT: the VIP handbook's window (the 2014 window is lost; its container on the CDN,
// viphandbookres/viphb_container.swf, is of 2016). Drawn in the gold and orange of the handbook's
// own pages of 2014, it shows them one at a time: the three "tab" pages (首充VIP, the 马队 精灵 of
// 2014, the 时空圣使 of the 2014 year fee) and the 26 pages of privileges (VIP殿堂's 抽奖, VIP奇奇,
// friends, the 8折 shop, the VIP ball …), with 上一页 / 下一页 and their number. A page's own
// buttons (马上领取 …) were the lost module's: they do nothing.
package mmo.viphandbook2014
{
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;

   public class HandbookPanel extends Sprite
   {
      public static const W:int = 800;
      public static const H:int = 520;

      private static const PAGE_X:int = 25;
      private static const PAGE_Y:int = 56;
      private static const PAGE_W:int = 750;
      private static const PAGE_H:int = 420;

      /** The pages of 2014 on the CDN: [file under viphandbookres/, class]. */
      private static const PAGES:Array = (function():Array
      {
         var a:Array = [["viphb_tab0", "mmo.viphandbook.TabPage0"], ["viphb_tab4", "mmo.viphandbook.TabPage4"], ["viphb_tab10", "mmo.viphandbook.TabPage10"]];
         for each(var n:int in [0, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 24, 25, 26, 27, 28, 29, 31])
         {
            a.push(["page/page" + n, "mmo.viphandbook.Page" + n]);
         }
         return a;
      })();

      private var service:VipHandbook2014;
      private var holder:Sprite = new Sprite();
      private var label:TextField;
      private var at:int = 0;
      private var asked:int = -1;

      public function HandbookPanel(service:VipHandbook2014)
      {
         super();
         this.service = service;
         this.draw();
      }

      /** Shows the page of that number (viphandbookres/page/page<N>), or the first. */
      public function goToPage(n:int) : void
      {
         var i:int = 0;
         if(n > 0)
         {
            for(var k:int = 0; k < PAGES.length; k++)
            {
               if(PAGES[k][0] == "page/page" + n)
               {
                  i = k;
               }
            }
         }
         this.show(i);
      }

      private function show(i:int) : void
      {
         this.at = (i + PAGES.length) % PAGES.length;
         this.label.text = (this.at + 1) + " / " + PAGES.length;
         this.label.x = W / 2 - this.label.width / 2;
         while(this.holder.numChildren > 0)
         {
            this.holder.removeChildAt(0);
         }
         var want:int = this.at;
         this.asked = want;
         var self:HandbookPanel = this;
         try
         {
            LoadResUtil.downloadResHelper("viphandbookres/" + PAGES[want][0], PAGES[want][1], function(page:*):void
            {
               if(self.asked != want || !(page is DisplayObject))
               {
                  return;
               }
               var d:DisplayObject = page as DisplayObject;
               var b:Rectangle = d.getBounds(d);
               // a page is 750×420 from its corner; the larger tab pages hold parts outside it
               if(b.width > PAGE_W + 20 || b.height > PAGE_H + 50)
               {
                  d.x = 0;
                  d.y = 0;
               }
               else
               {
                  d.x = (PAGE_W - b.width) / 2 - b.x;
                  d.y = (PAGE_H - b.height) / 2 - b.y;
               }
               while(self.holder.numChildren > 0)
               {
                  self.holder.removeChildAt(0);
               }
               self.holder.addChild(d);
            });
         }
         catch(e:Error)
         {
         }
      }

      private function draw() : void
      {
         var m:Matrix = new Matrix();
         m.createGradientBox(W, H, Math.PI / 2);
         graphics.lineStyle(3, 0x8A3A00);
         graphics.beginGradientFill(GradientType.LINEAR, [0xFFC93A, 0xF3901A], [1, 1], [0, 255], m);
         graphics.drawRoundRect(0, 0, W, H, 36, 36);
         graphics.endFill();
         graphics.lineStyle(2, 0xFFF4C0);
         graphics.beginFill(0xFFF3CF);
         graphics.drawRoundRect(PAGE_X - 8, PAGE_Y - 8, PAGE_W + 16, PAGE_H + 16, 22, 22);
         graphics.endFill();
         filters = [new DropShadowFilter(4, 90, 0x000000, 0.45, 10, 10, 1, 2)];

         // the title: a ribbon with VIP特权
         var ribbon:Shape = new Shape();
         var rm:Matrix = new Matrix();
         rm.createGradientBox(260, 40, Math.PI / 2);
         ribbon.graphics.lineStyle(2, 0x8A3A00);
         ribbon.graphics.beginGradientFill(GradientType.LINEAR, [0xFF6A2A, 0xD0300C], [1, 1], [0, 255], rm);
         ribbon.graphics.drawRoundRect(W / 2 - 130, 6, 260, 40, 40, 40);
         ribbon.graphics.endFill();
         addChild(ribbon);
         var title:TextField = this.text("VIP特权", 24, 0xFFFFFF, true);
         title.filters = [new GlowFilter(0x7A1E00, 1, 4, 4, 6)];
         title.x = W / 2 - title.width / 2;
         title.y = 26 - title.height / 2;
         addChild(title);

         // the page, cut to its frame
         this.holder.x = PAGE_X;
         this.holder.y = PAGE_Y;
         var cut:Shape = new Shape();
         cut.graphics.beginFill(0);
         cut.graphics.drawRoundRect(PAGE_X, PAGE_Y, PAGE_W, PAGE_H, 14, 14);
         cut.graphics.endFill();
         addChild(cut);
         this.holder.mask = cut;
         addChild(this.holder);

         // 上一页 · n / N · 下一页
         var prev:Sprite = this.button("◀ 上一页", 150);
         prev.x = W / 2 - 230;
         prev.y = H - 38;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            show(at - 1);
         });
         addChild(prev);
         var next:Sprite = this.button("下一页 ▶", 150);
         next.x = W / 2 + 80;
         next.y = H - 38;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            show(at + 1);
         });
         addChild(next);
         this.label = this.text("1 / " + PAGES.length, 16, 0x7A2E00, true);
         this.label.y = H - 32;
         addChild(this.label);

         // close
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
         close.x = W - 22;
         close.y = 22;
         close.buttonMode = true;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            hide();
         });
         addChild(close);
      }

      private function button(t:String, w:int) : Sprite
      {
         var s:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(w, 28, Math.PI / 2);
         s.graphics.lineStyle(2, 0x8A3A00);
         s.graphics.beginGradientFill(GradientType.LINEAR, [0xFFE680, 0xF5A623], [1, 1], [0, 255], m);
         s.graphics.drawRoundRect(0, 0, w, 28, 28, 28);
         s.graphics.endFill();
         var tf:TextField = this.text(t, 14, 0x6B2A00, true);
         tf.x = w / 2 - tf.width / 2;
         tf.y = 14 - tf.height / 2;
         s.addChild(tf);
         s.buttonMode = true;
         s.mouseChildren = false;
         return s;
      }

      private function text(t:String, size:int, color:uint, bold:Boolean) : TextField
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
