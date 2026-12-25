// REBUILT: 换装, the player's clothes to put on and take off (the 2014 个人信息 card held them; the
// module and its pictures are lost, and the CDN's 换装 is the later 试衣间, a shop's fitting room for
// clothes one has not bought). RECONSTRUCTED in the look of the card: the figure on the left as it
// will be, the clothes the player has on the right, 15 a page, those worn marked; a click puts one
// on (what it would cover comes off: IClothesService.getConflictClothes) or takes it off; 保存
// puts on what is chosen (IClothesService.updateMyWearingClothes, the server's MaterialExtension
// 3_0_3), 还原 goes back to what is worn.
package mmo.usercard2014
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.clothes.UserClothes;
   import mmo.loader.layer.LayerManager;

   public class Wardrobe extends Sprite
   {
      private static const W:int = 640;
      private static const H:int = 380;
      private static const COLS:int = 5;
      private static const ROWS:int = 3;
      private static const CELL:int = 72;

      private var clothes:IClothesService;
      private var avatar:IAvatarService;
      internal var owned:Array = [];
      internal var worn:Array = [];
      internal var page:int = 0;
      private var figure:Sprite = new Sprite();
      private var grid:Sprite = new Sprite();
      private var label:TextField;
      internal var note:TextField;

      public function Wardrobe()
      {
         super();
         this.clothes = ServiceContainer.getService(IClothesService) as IClothesService;
         this.avatar = ServiceContainer.getService(IAvatarService) as IAvatarService;
         this.load();
         this.draw();
         this.showFigure();
         this.showPage();
      }

      public static function open() : void
      {
         var w:Wardrobe = new Wardrobe();
         w.x = int((960 - W) / 2);
         w.y = int((560 - H) / 2) - 10;
         LayerManager.getBaseApp().addChild(w);
      }

      internal function load() : void
      {
         this.owned = [];
         this.worn = [];
         try
         {
            for each(var u:UserClothes in this.clothes.getMyClothesInfos())
            {
               // the figure's own parts (头饰, 阴影, 打底衫, 底色头部 and 身体: clothType 3) are always worn
               if(u != null && u.material is Clothes && Clothes(u.material).clothType != 3)
               {
                  this.owned.push(u);
               }
            }
            this.owned.sortOn("materialId", Array.NUMERIC);
            var now:String = this.clothes.getMyAvatarInfo().toString();
            for each(var id:String in now.split(";"))
            {
               if(id != "")
               {
                  this.worn.push(int(id));
               }
            }
         }
         catch(e:Error)
         {
         }
      }

      private function draw() : void
      {
         var self:Wardrobe = this;
         UI.box(graphics, 0, 0, W, H, 34, 0x8FE0FF, 0x0B8DE1, 0x0573B2, 4);
         graphics.lineStyle(2, 0xDAFAFF, 0.8);
         graphics.drawRoundRect(5, 5, W - 10, H - 10, 28, 28);
         graphics.lineStyle();
         var tab:Sprite = new Sprite();
         UI.box(tab.graphics, 0, 0, 150, 34, 18, 0xFFE98A, 0xF2B32A, 0x9A5A0A, 3);
         var title:TextField = UI.centered("换装", 18, 0x7A3A00, 150, true, 0xFFFFFF);
         title.y = 6;
         tab.addChild(title);
         tab.x = 24;
         tab.y = -14;
         addChild(tab);
         // the figure's card
         var card:Sprite = new Sprite();
         UI.box(card.graphics, 0, 0, 190, 300, 16, 0xD89A13, 0xC19532, 0x8A5A0A, 2);
         UI.box(card.graphics, 6, 6, 178, 288, 12, 0xFFF1CC, 0xFBEABC, -1);
         card.graphics.lineStyle(1, 0xEED9A0, 0.7);
         card.graphics.drawCircle(95, 130, 74);
         card.graphics.drawCircle(95, 130, 52);
         card.graphics.lineStyle();
         card.x = 22;
         card.y = 34;
         card.addChild(this.figure);
         addChild(card);
         // the clothes
         var field:Sprite = new Sprite();
         UI.box(field.graphics, -4, -4, 392, 252, 16, 0x35ABDB, 0x2D93C8, 0x0573B2, 2);
         UI.box(field.graphics, 0, 0, 384, 244, 12, 0x134C79, 0x175DA3, -1);
         field.x = 228;
         field.y = 38;
         field.addChild(this.grid);
         addChild(field);
         var prev:Sprite = UI.arrow(true);
         prev.x = 250;
         prev.y = 302;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if(self.page > 0)
            {
               self.page--;
               self.showPage();
            }
         });
         addChild(prev);
         var next:Sprite = UI.arrow(false);
         next.x = 400;
         next.y = 302;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if((self.page + 1) * COLS * ROWS < self.owned.length)
            {
               self.page++;
               self.showPage();
            }
         });
         addChild(next);
         this.label = UI.centered("", 13, 0xFFFFFF, 100, true);
         this.label.x = 285;
         this.label.y = 300;
         addChild(this.label);
         this.note = UI.text("", 12, 0xFFF4B0, false);
         this.note.x = 230;
         this.note.y = 330;
         addChild(this.note);
         var save:Sprite = UI.button("保存", 80, 26, 13);
         save.x = 440;
         save.y = 298;
         save.addEventListener(MouseEvent.CLICK, this.onSave);
         addChild(save);
         var undo:Sprite = UI.button("还原", 80, 26, 13);
         undo.x = 530;
         undo.y = 298;
         undo.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.load();
            self.showFigure();
            self.showPage();
            self.note.text = "";
         });
         addChild(undo);
         var close:Sprite = UI.closeButton();
         close.x = W - 10;
         close.y = 10;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            if(self.parent != null)
            {
               self.parent.removeChild(self);
            }
         });
         addChild(close);
      }

      private function chosenInfo() : AvatarInfo
      {
         var info:AvatarInfo = new AvatarInfo();
         info.setAvatarInfoWithString(this.worn.join(";"));
         return info;
      }

      internal function showFigure() : void
      {
         while(this.figure.numChildren > 0)
         {
            this.figure.removeChildAt(0);
         }
         try
         {
            var fig:DisplayObject = this.avatar.getFullAvatar(160, 220, this.chosenInfo());
            if(fig != null)
            {
               // its origin is at its feet, in the middle
               fig.x = 95;
               fig.y = 250;
               this.figure.addChild(fig);
            }
         }
         catch(e:Error)
         {
         }
      }

      internal function showPage() : void
      {
         while(this.grid.numChildren > 0)
         {
            this.grid.removeChildAt(0);
         }
         var pages:int = Math.max(1, Math.ceil(this.owned.length / (COLS * ROWS)));
         this.page = Math.min(this.page, pages - 1);
         this.label.text = (this.page + 1) + " / " + pages;
         if(this.owned.length == 0)
         {
            var none:TextField = UI.centered("还没有衣服哦，去服装店或商城看看吧。", 13, 0xFFFFFF, 384);
            none.y = 110;
            this.grid.addChild(none);
            return;
         }
         for(var i:int = 0; i < COLS * ROWS; i++)
         {
            var k:int = this.page * COLS * ROWS + i;
            if(k >= this.owned.length)
            {
               break;
            }
            this.grid.addChild(this.cell(this.owned[k] as UserClothes, 12 + (i % COLS) * (CELL + 4), 6 + int(i / COLS) * (CELL + 6)));
         }
      }

      private function cell(u:UserClothes, x:int, y:int) : Sprite
      {
         var s:Sprite = new Sprite();
         var on:Boolean = this.worn.indexOf(u.materialId) >= 0;
         UI.box(s.graphics, 0, 0, CELL, CELL, 10, on ? 0xFFF3B0 : 0xEAF7FF, on ? 0xF5C542 : 0xBFE4F7, on ? 0xD87A00 : 0x5AAFD8, on ? 3 : 1);
         try
         {
            var icon:Sprite = this.avatar.getClothesIcon(u.materialId, CELL - 12, CELL - 12);
            if(icon != null)
            {
               icon.x = 6;
               icon.y = 6;
               icon.mouseEnabled = false;
               icon.mouseChildren = false;
               s.addChild(icon);
            }
         }
         catch(e:Error)
         {
         }
         var name:String = "";
         try
         {
            name = (u.material as Clothes).name;
         }
         catch(e2:Error)
         {
         }
         s.buttonMode = true;
         s.x = x;
         s.y = y;
         var self:Wardrobe = this;
         s.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            self.note.text = (name || String(u.materialId)) + (self.worn.indexOf(u.materialId) >= 0 ? "（穿着）" : "");
         });
         s.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            self.toggle(u.materialId);
         });
         return s;
      }

      internal function toggle(id:int) : void
      {
         var at:int = this.worn.indexOf(id);
         if(at >= 0)
         {
            this.worn.splice(at, 1);
         }
         else
         {
            try
            {
               for each(var c:* in this.clothes.getConflictClothes(id, this.chosenInfo()))
               {
                  var j:int = this.worn.indexOf(int(c));
                  if(j >= 0)
                  {
                     this.worn.splice(j, 1);
                  }
               }
            }
            catch(e:Error)
            {
            }
            this.worn.push(id);
         }
         this.showFigure();
         this.showPage();
      }

      private function onSave(e:MouseEvent) : void
      {
         try
         {
            this.clothes.updateMyWearingClothes(this.worn.join(";"), 0);
            this.note.text = "换好了！";
         }
         catch(err:Error)
         {
            this.note.text = "没有换成：" + err.message;
         }
      }
   }
}
