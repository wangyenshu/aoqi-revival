// REBUILT (RECONSTRUCTED look): the 战术 panel's battle items (战斗道具). In 2014 a 精灵球 was armed in
// 战术 before a wild 精灵 could be caught ("点击战术，装备精灵球才能捕捉"); the later 战术 panel (the live
// formation module, mainpanel_res of 2022) has no place for it, and its battle-item panel holds battle
// looks only. A tab 战斗道具 is put beside 竞技战术 and BOSS战术 when the panel opens; it opens this
// panel: the ball armed (卸下 takes it off) and the player's balls (ItemTypes.CATCH_ITEM), one of which
// is armed in the number chosen (MaterialExtension 3_1_2 {id, n}, 3_1_3, 3_1_1: the server's
// battle.ts). A won wild battle then throws one at the 精灵.
package mmo.revival
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.getQualifiedClassName;
   import mmo.common.AlignType;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.item.ItemTypes;
   import mmo.loader.layer.LayerManager;

   public class BattleItems2014 extends Sprite
   {
      private static const W:int = 470;
      private static const H:int = 318;
      private static const MAX_ARM:int = 99;
      private static const PANEL_CLASS:String = "mmo.formation.mainpanel::MainPanel";
      private static const TAB_NAME:String = "revivalBattleItemTab";
      private static var installed:Boolean = false;
      private static var current:BattleItems2014;

      private var armed:Object;
      private var chosenId:int = 0;
      private var count:int = 0;
      private var body:Sprite = new Sprite();

      public function BattleItems2014()
      {
         super();
         this.name = "revivalBattleItems";
      }

      public static function install() : void
      {
         if(installed)
         {
            return;
         }
         installed = true;
         try
         {
            LayerManager.getBaseApp().stage.addEventListener(Event.ADDED, onAdded, true);
         }
         catch(e:Error)
         {
         }
      }

      // the panel itself, or the dialog holding it (added to the stage after the panel was put in it)
      private static function findPanel(o:DisplayObjectContainer, depth:int) : DisplayObjectContainer
      {
         if(o == null)
         {
            return null;
         }
         // (the live panel is named formationPanel; its class is the formation module's MainPanel)
         if(getQualifiedClassName(o) == PANEL_CLASS || o.name == "formationPanel" && getQualifiedClassName(o).indexOf("MainPanel") >= 0)
         {
            return o;
         }
         if(depth <= 0)
         {
            return null;
         }
         for(var i:int = 0; i < o.numChildren; i++)
         {
            var f:DisplayObjectContainer = findPanel(o.getChildAt(i) as DisplayObjectContainer, depth - 1);
            if(f != null)
            {
               return f;
            }
         }
         return null;
      }

      private static function onAdded(e:Event) : void
      {
         var panel:DisplayObjectContainer = findPanel(e.target as DisplayObjectContainer, 3);
         if(panel == null || panel.getChildByName(TAB_NAME) != null)
         {
            return;
         }
         // the panel's art comes a moment later: the tab goes on when it is there
         panel.addEventListener(Event.ENTER_FRAME, function placeTab(ev:Event):void
         {
            var res:DisplayObject = null;
            for(var i:int = 0; i < panel.numChildren; i++)
            {
               if(getQualifiedClassName(panel.getChildAt(i)).indexOf("MainPanel_res") >= 0)
               {
                  res = panel.getChildAt(i);
               }
            }
            if(res == null)
            {
               return;
            }
            panel.removeEventListener(Event.ENTER_FRAME, placeTab);
            if(panel.getChildByName(TAB_NAME) != null)
            {
               return;
            }
            var b:Rectangle = res.getBounds(panel);
            var tab:Sprite = makeTab("战斗道具");
            tab.name = TAB_NAME;
            // beside BOSS战术, the second of the panel's tabs (its left edge 133 from the art's)
            tab.x = b.x + 233;
            tab.y = b.y + 2;
            tab.addEventListener(MouseEvent.CLICK, function(me:MouseEvent):void
            {
               show();
            });
            panel.addChild(tab);
         });
      }

      public static function show() : void
      {
         if(current != null && current.parent != null)
         {
            return;
         }
         current = new BattleItems2014();
         ModalDialogManager.getInstance().addModalDialog(current, AlignType.NONE, PanelEffect.NONE, true, int((960 - W) / 2), int((560 - H) / 2));
         current.ask();
      }

      private static function makeTab(label:String) : Sprite
      {
         var t:Sprite = new Sprite();
         var g:Graphics = t.graphics;
         var m:Matrix = new Matrix();
         m.createGradientBox(96, 24, Math.PI / 2);
         g.lineStyle(2, 0xA2600F);
         g.beginGradientFill(GradientType.LINEAR, [0xFFE27A, 0xE79A22], [1, 1], [0, 255], m);
         g.drawRoundRectComplex(0, 0, 96, 25, 9, 9, 0, 0);
         g.endFill();
         var tf:TextField = text(label, 14, 0xFFFFFF, true);
         tf.filters = [new GlowFilter(0x8A4A06, 1, 3, 3, 6)];
         tf.x = (96 - tf.width) / 2;
         tf.y = 2;
         t.addChild(tf);
         t.buttonMode = true;
         t.mouseChildren = false;
         return t;
      }

      private static function text(s:String, size:int, color:uint, bold:Boolean = false, w:int = 0) : TextField
      {
         // sized to its text (lines broken by hand); with w, centred in a width of w from x = 0
         var tf:TextField = new TextField();
         tf.autoSize = TextFieldAutoSize.LEFT;
         tf.multiline = true;
         tf.defaultTextFormat = new TextFormat("SimSun,宋体,Microsoft YaHei,sans-serif", size, color, bold);
         tf.text = s;
         tf.selectable = false;
         tf.mouseEnabled = false;
         if(w > 0)
         {
            tf.x = Math.max(0, (w - tf.width) / 2);
         }
         return tf;
      }

      private static function button(label:String, w:int) : Sprite
      {
         var b:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(w, 26, Math.PI / 2);
         b.graphics.lineStyle(2, 0xB5600B);
         b.graphics.beginGradientFill(GradientType.LINEAR, [0xFFD25A, 0xF39A1C], [1, 1], [0, 255], m);
         b.graphics.drawRoundRect(0, 0, w, 26, 14, 14);
         b.graphics.endFill();
         var tf:TextField = text(label, 13, 0xFFFFFF, true);
         tf.filters = [new GlowFilter(0x8A3A00, 1, 3, 3, 6)];
         tf.x = (w - tf.width) / 2;
         tf.y = 3;
         b.addChild(tf);
         b.buttonMode = true;
         b.mouseChildren = false;
         return b;
      }

      private function items() : IItemService
      {
         return ServiceContainer.getService(IItemService) as IItemService;
      }

      private function ask() : void
      {
         this.drawFrame();
         SocketClient.instance.addEventListener("3_1_1", this.onArmed);
         SocketClient.instance.sendXtMessage("MaterialExtension", "3_1_1", null);
      }

      private function onArmed(e:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(e.type, this.onArmed);
         this.takeArmed(e.params.cbi);
         this.redraw();
      }

      private function takeArmed(cbi:Array) : void
      {
         this.armed = null;
         for each(var o:Object in cbi || [])
         {
            if(o != null && int(o.type) < 4)
            {
               this.armed = o;
            }
         }
      }

      private function drawFrame() : void
      {
         var g:Graphics = this.graphics;
         g.clear();
         var m:Matrix = new Matrix();
         m.createGradientBox(W, H, Math.PI / 2);
         g.lineStyle(4, 0xC9861A);
         g.beginGradientFill(GradientType.LINEAR, [0xFFE89A, 0xF2B640], [1, 1], [0, 255], m);
         g.drawRoundRect(0, 0, W, H, 26, 26);
         g.endFill();
         g.lineStyle(2, 0xE0A93A);
         g.beginFill(0xFFF7DE);
         g.drawRoundRect(14, 40, W - 28, H - 54, 16, 16);
         g.endFill();
         var title:TextField = text("战斗道具", 18, 0xFFFFFF, true);
         title.filters = [new GlowFilter(0x9A5208, 1, 4, 4, 8)];
         title.x = (W - title.width) / 2;
         title.y = 9;
         addChild(title);
         var close:Sprite = new Sprite();
         close.graphics.lineStyle(2, 0x8A2A00);
         close.graphics.beginFill(0xE0431B);
         close.graphics.drawCircle(13, 13, 13);
         close.graphics.endFill();
         close.graphics.lineStyle(4, 0xFFFFFF);
         close.graphics.moveTo(7, 7);
         close.graphics.lineTo(19, 19);
         close.graphics.moveTo(19, 7);
         close.graphics.lineTo(7, 19);
         close.x = W - 36;
         close.y = 8;
         close.buttonMode = true;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            ModalDialogManager.getInstance().removeModalDialog(current);
         });
         addChild(close);
         addChild(this.body);
      }

      private function cell(x:int, y:int, size:int, selected:Boolean) : Sprite
      {
         var c:Sprite = new Sprite();
         c.graphics.lineStyle(selected ? 3 : 2, selected ? 0xFF7A00 : 0xD9A441);
         c.graphics.beginFill(0xFFFFFF);
         c.graphics.drawRoundRect(0, 0, size, size, 12, 12);
         c.graphics.endFill();
         c.x = x;
         c.y = y;
         return c;
      }

      private function icon(c:Sprite, id:int, size:int) : void
      {
         try
         {
            var v:DisplayObject = this.items().getView(id, size - 14, size - 14);
            v.x = 7;
            v.y = 5;
            c.addChild(v);
         }
         catch(e:Error)
         {
         }
      }

      private function redraw() : void
      {
         while(this.body.numChildren > 0)
         {
            this.body.removeChildAt(0);
         }
         // the ball armed
         var l:TextField = text("已装备", 14, 0x8A4A06, true);
         l.x = 34;
         l.y = 52;
         this.body.addChild(l);
         var slot:Sprite = this.cell(30, 76, 76, false);
         this.body.addChild(slot);
         if(this.armed != null)
         {
            this.icon(slot, int(this.armed.id), 62);
            var n:TextField = text("×" + int(this.armed.num), 13, 0x8A4A06, true, 76);
            n.y = 55;
            slot.addChild(n);
            var off:Sprite = button("卸下", 64);
            off.x = 36;
            off.y = 162;
            off.addEventListener(MouseEvent.CLICK, this.onUnarm);
            this.body.addChild(off);
         }
         else
         {
            var none:TextField = text("没有", 13, 0xB08A4A, false, 76);
            none.y = 28;
            slot.addChild(none);
         }
         // the player's balls
         var mine:Array = [];
         try
         {
            mine = this.items().getMyItemsByType(ItemTypes.CATCH_ITEM) || [];
         }
         catch(e:Error)
         {
         }
         mine = mine.filter(function(u:*, ... rest):Boolean
         {
            return u is UserMaterial && UserMaterial(u).quantity > 0;
         });
         var r:TextField = text("我的精灵球（点击选择）", 14, 0x8A4A06, true);
         r.x = 136;
         r.y = 52;
         this.body.addChild(r);
         if(mine.length == 0)
         {
            var empty:TextField = text("你还没有精灵球，去商业街的道具店买一些吧！", 13, 0xA0702A);
            empty.x = 136;
            empty.y = 110;
            this.body.addChild(empty);
         }
         if(this.chosenId != 0 && !mine.some(function(u:*, ... rest):Boolean { return UserMaterial(u).materialId == chosenId; }))
         {
            this.chosenId = 0;
         }
         for(var i:int = 0; i < mine.length && i < 10; i++)
         {
            var u:UserMaterial = mine[i] as UserMaterial;
            var c:Sprite = this.cell(136 + (i % 5) * 60, 76 + int(i / 5) * 62, 54, u.materialId == this.chosenId);
            this.icon(c, u.materialId, 54);
            var q:TextField = text(String(u.quantity), 11, 0x8A4A06, true, 54);
            q.y = 37;
            c.addChild(q);
            c.buttonMode = true;
            c.mouseChildren = false;
            c.name = "ball_" + u.materialId;
            c.addEventListener(MouseEvent.CLICK, this.onChoose);
            this.body.addChild(c);
         }
         if(this.chosenId != 0)
         {
            var own:int = this.items().getMyItemQuantityById(this.chosenId);
            if(this.count <= 0 || this.count > Math.min(own, MAX_ARM))
            {
               this.count = Math.min(own, MAX_ARM);
            }
            var nm:String = "";
            for each(var x:UserMaterial in mine)
            {
               if(x.materialId == this.chosenId && x.material != null)
               {
                  nm = x.material.name;
               }
            }
            var what:TextField = text(nm + "  装备数量：", 13, 0x8A4A06, true);
            what.x = 136;
            what.y = 210;
            this.body.addChild(what);
            var minus:Sprite = button("-", 28);
            minus.x = what.x + what.width + 4;
            minus.y = 206;
            minus.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               count = Math.max(1, count - 1);
               redraw();
            });
            this.body.addChild(minus);
            var num:TextField = text(String(this.count), 14, 0x8A4A06, true, 40);
            num.x += minus.x + 30;
            num.y = 209;
            this.body.addChild(num);
            var plus:Sprite = button("+", 28);
            plus.x = num.x + 42;
            plus.y = 206;
            plus.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               count = Math.min(Math.min(own, MAX_ARM), count + 1);
               redraw();
            });
            this.body.addChild(plus);
            var arm:Sprite = button("装备", 72);
            arm.x = W - 102;
            arm.y = 206;
            arm.addEventListener(MouseEvent.CLICK, this.onArm);
            this.body.addChild(arm);
         }
         var tip:TextField = text("装备精灵球后，在野外战胜野生精灵，就有机会捕捉它。\n每次捕捉用掉一个精灵球，高级精灵球更容易捕捉成功！", 12, 0xA0702A);
         tip.x = 30;
         tip.y = H - 62;
         this.body.addChild(tip);
      }

      private function onChoose(e:MouseEvent) : void
      {
         this.chosenId = int(String(Sprite(e.currentTarget).name).split("_")[1]);
         this.count = 0;
         this.redraw();
      }

      private function onArm(e:MouseEvent) : void
      {
         if(this.chosenId == 0 || this.count <= 0)
         {
            return;
         }
         SocketClient.instance.addEventListener("3_1_2", this.onChanged);
         SocketClient.instance.sendXtMessage("MaterialExtension", "3_1_2", {"id":this.chosenId, "n":this.count});
      }

      private function onUnarm(e:MouseEvent) : void
      {
         SocketClient.instance.addEventListener("3_1_3", this.onChanged);
         SocketClient.instance.sendXtMessage("MaterialExtension", "3_1_3", null);
      }

      private function onChanged(e:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(e.type, this.onChanged);
         if(int(e.params.r) == 1)
         {
            this.takeArmed(e.params.cbi);
            this.chosenId = 0;
         }
         this.redraw();
      }
   }
}
