// REBUILT: the 精灵图鉴's window (the 2012–2014 panel is lost: no picture of it was found, the
// videos of the game show only its icon). Drawn in the colours of the 2014 精灵背包 (the blue frame,
// the parchment pages: catalog/aoqiguide/aoqiguide2.swf), as the game's panels of those years:
// on the left the 精灵 of 2012–2015 in their dictionary order, 24 a page, those not had yet in grey,
// with 全部 / 已拥有 / 未拥有, a 系 filter and a name search; on the right the page of the one
// chosen (its figure, number, 系, 职业, height and weight, its words and where it is had); at the
// bottom how many the player has had.
package mmo.petcollection2014
{
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;

   public class BookPanel extends Sprite
   {
      public static const W:int = 720;
      public static const H:int = 452;

      private static const COLS:int = 6;
      private static const ROWS:int = 4;
      private static const CELL_W:int = 70;
      private static const CELL_H:int = 74;
      private static const GRID_X:int = 22;
      private static const GRID_Y:int = 96;

      private static const BLUE_LIGHT:uint = 0x2DADEC;
      private static const BLUE:uint = 0x0B8DE1;
      private static const BLUE_DARK:uint = 0x0573B2;
      private static const NAVY:uint = 0x063C5E;
      private static const PARCHMENT:uint = 0xFBEABC;
      private static const PARCHMENT_DARK:uint = 0xF4D180;
      private static const GOLD:uint = 0xD89A13;
      private static const BROWN:uint = 0x6B3A0A;

      private static const GREY:Array = [0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0, 0, 0, 0.55, 0];

      private var service:PetCollection;
      private var items:Array;
      private var shown:Array = [];
      private var page:int = 0;
      private var which:int = 0; // 0 全部, 1 已拥有, 2 未拥有
      private var attrs:Array = ["全部"];
      private var attr:int = 0;
      private var grid:Sprite = new Sprite();
      private var detail:Sprite = new Sprite();
      private var pageText:TextField;
      private var countText:TextField;
      private var attrButton:Sprite;
      private var search:TextField;
      private var whichButtons:Array = [];
      private var chosen:int = 0;

      public function BookPanel(service:PetCollection)
      {
         super();
         this.service = service;
         this.drawFrame();
         addChild(this.grid);
         addChild(this.detail);
         this.buildControls();
      }

      /** The words of a dictionary field without its HTML. */
      public static function plain(s:String) : String
      {
         return s == null ? "" : s.replace(/<[^>]*>/g, "").replace(/&nbsp;/g, " ").replace(/\s+/g, " ").replace(/^\s+|\s+$/g, "");
      }

      private static function format(size:int, color:uint, bold:Boolean = false, align:String = "left") : TextFormat
      {
         var f:TextFormat = new TextFormat("SimSun,宋体,Microsoft YaHei,sans-serif", size, color, bold);
         f.align = align;
         return f;
      }

      private static function text(s:String, size:int, color:uint, bold:Boolean = false, outline:int = -1, w:int = 0, align:String = "left", lines:int = 1) : TextField
      {
         var t:TextField = new TextField();
         t.defaultTextFormat = format(size, color, bold, align);
         t.selectable = false;
         t.mouseEnabled = false;
         if(w > 0)
         {
            t.width = w;
            t.multiline = t.wordWrap = lines > 1;
            t.height = (size + 6) * lines;
         }
         else
         {
            t.autoSize = TextFieldAutoSize.LEFT;
         }
         t.text = s;
         if(outline >= 0)
         {
            t.filters = [new GlowFilter(uint(outline), 1, 3, 3, 8)];
         }
         return t;
      }

      private static function box(g:Graphics, x:Number, y:Number, w:Number, h:Number, r:Number, top:uint, bottom:uint, edge:int = -1, edgeW:Number = 2) : void
      {
         var m:Matrix = new Matrix();
         m.createGradientBox(w, h, Math.PI / 2, x, y);
         if(edge >= 0)
         {
            g.lineStyle(edgeW, uint(edge));
         }
         else
         {
            g.lineStyle();
         }
         g.beginGradientFill(GradientType.LINEAR, [top, bottom], [1, 1], [0, 255], m);
         g.drawRoundRect(x, y, w, h, r, r);
         g.endFill();
         g.lineStyle();
      }

      /** A small yellow button with brown words (the 2014 bag's). */
      private static function button(label:String, w:int = 64, h:int = 22) : Sprite
      {
         var b:Sprite = new Sprite();
         box(b.graphics, 0, 0, w, h, 12, 0xFFE98A, 0xF2B32A, 0x9A5A0A, 2);
         var t:TextField = text(label, 12, BROWN, true, -1, w, TextFormatAlign.CENTER);
         t.name = "label";
         t.y = (h - 18) / 2;
         b.addChild(t);
         b.buttonMode = true;
         b.mouseChildren = false;
         return b;
      }

      private function drawFrame() : void
      {
         var g:Graphics = graphics;
         box(g, 0, 0, W, H, 28, BLUE_LIGHT, BLUE_DARK, NAVY, 3);
         box(g, 8, 44, W - 16, H - 52, 20, BLUE, BLUE_DARK, -1);
         // the two pages
         box(g, 14, 52, 440, H - 66, 16, PARCHMENT, PARCHMENT_DARK, GOLD, 2);
         box(g, 462, 52, W - 476, H - 66, 16, PARCHMENT, PARCHMENT_DARK, GOLD, 2);
         filters = [new DropShadowFilter(4, 90, 0, 0.4, 10, 10)];
         // the title on a gold ribbon
         var ribbon:Shape = new Shape();
         box(ribbon.graphics, W / 2 - 90, 6, 180, 34, 18, 0xFFE98A, 0xF2B32A, 0x9A5A0A, 2);
         addChild(ribbon);
         var title:TextField = text("精灵图鉴", 22, 0xFFFFFF, true, 0x7A3A00, 180, TextFormatAlign.CENTER);
         title.x = W / 2 - 90;
         title.y = 7;
         addChild(title);
         // dragged by the frame
         addEventListener(MouseEvent.MOUSE_DOWN, function(e:MouseEvent):void
         {
            if(e.target == e.currentTarget && e.localY < 46)
            {
               startDrag();
            }
         });
         addEventListener(MouseEvent.MOUSE_UP, function(e:MouseEvent):void
         {
            stopDrag();
         });
         var close:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(28, 28, Math.PI / 2, -14, -14);
         close.graphics.lineStyle(2, 0xFFFFFF);
         close.graphics.beginGradientFill(GradientType.LINEAR, [0xFF7A4A, 0xD8280A], [1, 1], [0, 255], m);
         close.graphics.drawCircle(0, 0, 13);
         close.graphics.endFill();
         close.graphics.lineStyle(3, 0xFFFFFF);
         close.graphics.moveTo(-5, -5);
         close.graphics.lineTo(5, 5);
         close.graphics.moveTo(5, -5);
         close.graphics.lineTo(-5, 5);
         close.buttonMode = true;
         close.x = W - 22;
         close.y = 22;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            hide();
         });
         addChild(close);
      }

      private function buildControls() : void
      {
         var self:BookPanel = this;
         var labels:Array = ["全部", "已拥有", "未拥有"];
         for(var i:int = 0; i < 3; i++)
         {
            var b:Sprite = button(labels[i], 58, 22);
            b.x = 24 + i * 64;
            b.y = 62;
            b.name = "which" + i;
            b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               self.which = int(String(Sprite(e.currentTarget).name).substr(5));
               self.page = 0;
               self.filter();
            });
            addChild(b);
            this.whichButtons.push(b);
         }
         this.attrButton = button("全部系", 72, 22);
         this.attrButton.x = 220;
         this.attrButton.y = 62;
         this.attrButton.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.attr = (self.attr + 1) % self.attrs.length;
            self.page = 0;
            self.filter();
         });
         addChild(this.attrButton);
         // the name search
         var sbox:Shape = new Shape();
         box(sbox.graphics, 300, 62, 140, 22, 10, 0xFFFFFF, 0xFFF6DE, GOLD, 1.5);
         addChild(sbox);
         this.search = new TextField();
         this.search.type = TextFieldType.INPUT;
         this.search.defaultTextFormat = format(12, BROWN);
         this.search.x = 306;
         this.search.y = 64;
         this.search.width = 128;
         this.search.height = 18;
         this.search.maxChars = 10;
         this.search.addEventListener(Event.CHANGE, function(e:Event):void
         {
            self.page = 0;
            self.filter();
         });
         addChild(this.search);
         var hint:TextField = text("搜索名字", 11, 0xB8955A);
         hint.name = "hint";
         hint.x = 308;
         hint.y = 65;
         addChild(hint);
         this.search.addEventListener(Event.CHANGE, function(e:Event):void
         {
            hint.visible = self.search.text == "";
         });
         // the pages
         var prev:Sprite = button("上一页", 58, 22);
         prev.x = 120;
         prev.y = H - 40;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if(self.page > 0)
            {
               self.page--;
               self.drawGrid();
            }
         });
         addChild(prev);
         var next:Sprite = button("下一页", 58, 22);
         next.x = 290;
         next.y = H - 40;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if((self.page + 1) * COLS * ROWS < self.shown.length)
            {
               self.page++;
               self.drawGrid();
            }
         });
         addChild(next);
         this.pageText = text("1/1", 13, BROWN, true, -1, 100, TextFormatAlign.CENTER);
         this.pageText.x = 184;
         this.pageText.y = H - 38;
         addChild(this.pageText);
         this.countText = text("", 13, 0xFFFFFF, true, NAVY);
         this.countText.x = 24;
         this.countText.y = 18;
         addChild(this.countText);
      }

      /** The 精灵 of 2012–2015 in the dictionary, in its order. */
      private function loadItems() : void
      {
         if(this.items != null)
         {
            return;
         }
         this.items = [];
         var dict:IPetDictionaryDataService = null;
         try
         {
            dict = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         }
         catch(e:Error)
         {
         }
         var seen:Object = {};
         for each(var id:int in Races.ALL)
         {
            var item:PetDictionaryDataItem = null;
            try
            {
               item = dict != null ? dict.getDataItemByRaceId(id) : null;
            }
            catch(e2:Error)
            {
            }
            if(item == null || !item.canSeeinBook)
            {
               continue;
            }
            this.items.push(item);
            var a:String = plain(item.att1Desc);
            if(a != "" && !seen[a])
            {
               seen[a] = true;
               this.attrs.push(a);
            }
         }
         this.items.sortOn(["dictionaryId", "raceId"], Array.NUMERIC);
      }

      public function refresh() : void
      {
         this.loadItems();
         var n:int = 0;
         for each(var item:PetDictionaryDataItem in this.items)
         {
            if(this.service.hasGotPet(item.raceId))
            {
               n++;
            }
         }
         this.countText.text = "已收集：" + n + " / " + this.items.length;
         this.filter();
         if(this.chosen == 0 && this.shown.length > 0)
         {
            this.choose(PetDictionaryDataItem(this.shown[0]));
         }
      }

      private function filter() : void
      {
         var word:String = this.search != null ? this.search.text.replace(/\s/g, "") : "";
         var want:String = this.attr > 0 ? this.attrs[this.attr] : "";
         this.shown = [];
         for each(var item:PetDictionaryDataItem in this.items)
         {
            var had:Boolean = this.service.hasGotPet(item.raceId);
            if(this.which == 1 && !had || this.which == 2 && had)
            {
               continue;
            }
            if(want != "" && plain(item.att1Desc) != want && plain(item.att2Desc) != want)
            {
               continue;
            }
            if(word != "" && item.orgName.indexOf(word) < 0)
            {
               continue;
            }
            this.shown.push(item);
         }
         TextField(this.attrButton.getChildByName("label")).text = this.attr > 0 ? want + "系" : "全部系";
         for(var i:int = 0; i < this.whichButtons.length; i++)
         {
            Sprite(this.whichButtons[i]).filters = i == this.which ? [new GlowFilter(0xFFFFFF, 1, 6, 6, 3)] : [];
         }
         this.drawGrid();
      }

      private function drawGrid() : void
      {
         while(this.grid.numChildren > 0)
         {
            this.grid.removeChildAt(0);
         }
         var per:int = COLS * ROWS;
         var pages:int = Math.max(1, Math.ceil(this.shown.length / per));
         this.page = Math.min(this.page, pages - 1);
         this.pageText.text = (this.page + 1) + "/" + pages;
         if(this.shown.length == 0)
         {
            var none:TextField = text("没有这样的精灵", 14, BROWN, true, -1, 420, TextFormatAlign.CENTER);
            none.x = 14;
            none.y = 200;
            this.grid.addChild(none);
            return;
         }
         for(var k:int = 0; k < per; k++)
         {
            var n:int = this.page * per + k;
            if(n >= this.shown.length)
            {
               break;
            }
            this.grid.addChild(this.cell(PetDictionaryDataItem(this.shown[n]), GRID_X + (k % COLS) * CELL_W, GRID_Y + int(k / COLS) * CELL_H));
         }
      }

      private function cell(item:PetDictionaryDataItem, x:Number, y:Number) : Sprite
      {
         var self:BookPanel = this;
         var c:Sprite = new Sprite();
         c.x = x;
         c.y = y;
         var had:Boolean = this.service.hasGotPet(item.raceId);
         box(c.graphics, 2, 2, CELL_W - 4, CELL_H - 4, 12, 0xFFF8E2, had ? 0xFDE7A8 : 0xF0E2C0, item.raceId == this.chosen ? 0xE8540A : 0xD9B26A, item.raceId == this.chosen ? 2.5 : 1.5);
         var face:Sprite = new Sprite();
         c.addChild(face);
         fitPet(face, item.raceId, CELL_W / 2, 32, 54, 50);
         if(!had)
         {
            face.filters = [new ColorMatrixFilter(GREY)];
         }
         var no:TextField = text(String(item.dictionaryId), 9, 0x9A7A4A);
         no.x = 5;
         no.y = 3;
         c.addChild(no);
         var nm:TextField = text(item.orgName, 11, had ? BROWN : 0x9A8A6A, true, -1, CELL_W - 4, TextFormatAlign.CENTER);
         nm.x = 2;
         nm.y = CELL_H - 22;
         c.addChild(nm);
         c.buttonMode = true;
         c.mouseChildren = false;
         c.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.choose(item);
            self.drawGrid();
         });
         c.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            c.filters = [new GlowFilter(0xFFF6A0, 1, 8, 8, 2)];
         });
         c.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            c.filters = [];
         });
         return c;
      }

      /** The page of one 精灵 on the right. */
      private function choose(item:PetDictionaryDataItem) : void
      {
         this.chosen = item.raceId;
         while(this.detail.numChildren > 0)
         {
            this.detail.removeChildAt(0);
         }
         var x0:int = 472;
         var w:int = W - 492;
         var had:Boolean = this.service.hasGotPet(item.raceId);
         var podium:Shape = new Shape();
         box(podium.graphics, x0, 62, w, 150, 14, 0xFFFFFF, 0xFFF1C8, 0xE9C46A, 1.5);
         podium.graphics.lineStyle(1.5, 0xF0CE8E, 0.8);
         podium.graphics.drawEllipse(x0 + w / 2 - 70, 170, 140, 30);
         this.detail.addChild(podium);
         var fig:Sprite = new Sprite();
         this.detail.addChild(fig);
         fitPet(fig, item.raceId, x0 + w / 2, 140, 150, 136);
         if(!had)
         {
            fig.filters = [new ColorMatrixFilter(GREY)];
         }
         var y:Number = 218;
         var name:TextField = text(item.orgName, 18, BROWN, true, -1, w, TextFormatAlign.CENTER);
         name.x = x0;
         name.y = y;
         this.detail.addChild(name);
         y += 26;
         var a:String = plain(item.att1Desc);
         var a2:String = plain(item.att2Desc);
         var lines:Array = [
            "编号：" + item.dictionaryId + (had ? "　（已拥有）" : "　（未拥有）"),
            "系别：" + a + (a2 != "" && a2 != a ? " / " + a2 : "") + (plain(item.jobDesc) != "" ? "　职业：" + plain(item.jobDesc) : ""),
            "身高：" + plain(item.height) + "　体重：" + plain(item.weight)];
         for each(var l:String in lines)
         {
            var t:TextField = text(l, 12, 0x5A3A12, false, -1, w);
            t.x = x0;
            t.y = y;
            this.detail.addChild(t);
            y += 18;
         }
         var desc:TextField = text(plain(item.desc), 12, 0x5A3A12, false, -1, w, "left", 5);
         desc.x = x0;
         desc.y = y + 2;
         this.detail.addChild(desc);
         y += 84;
         var where:String = plain(item.sendPlace);
         var got:TextField = text("获得方式：" + (where != "" ? where : "已绝版"), 12, 0xA0400A, true, -1, w, "left", 2);
         got.x = x0;
         got.y = y;
         this.detail.addChild(got);
      }

      /** A 精灵's figure (the icon service's large picture) fitted into w×h centred on (x, y). */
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

      public function hide() : void
      {
         if(!ModalDialogManager.getInstance().removeModalDialog(this) && parent != null)
         {
            parent.removeChild(this);
         }
      }
   }
}
