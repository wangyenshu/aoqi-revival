// REBUILT: the 精灵仓库's window as a 2014 picture shows it (a player's screenshot of the 小屋's 仓库,
// 4399's guide): the blue capsule machine with its dome and side lugs; at the top the 精灵 chosen
// (its name plate, its figure, 放入背包, 设为精英, 放生) and its 信息 card (等级, 天赋, 星神, 守护, the
// experience to the next level, 战力) under the tabs 信息 能力 星神 守护 阶段 (only 信息 is filled here);
// below, the tabs 精灵仓库, 精英仓库 and 放生仓库, the sorting buttons 属性 职业 等级 时间, the name
// search, 12 精灵 a page and the page turner. RECONSTRUCTED: drawn after the picture (its art is lost),
// the 能力/星神/守护/阶段 cards are not filled. The lists come from the server (2_1_S: ns, es, rb);
// 放入背包 goes through the pet data service (sendPet2Package), 设为精英 and 放生 mark the 精灵
// (2_1_O {pi, e}, 2_1_P {pi, f}), the 精灵's numbers come with 2_1_R.
package mmo.petwarehouse2014
{
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.petwarehouse.PetWarehouseInfo;

   public class WarehousePanel extends Sprite
   {
      public static const W:int = 760;
      public static const H:int = 520;
      private static const FONT:String = "SimSun,宋体,Microsoft YaHei,sans-serif";
      private static const COLS:int = 6;
      private static const ROWS:int = 2;
      private static const KINDS:Array = ["精灵仓库", "精英仓库", "放生仓库"];
      private static const SORTS:Array = ["属性", "职业", "等级", "时间"];
      private static const INFO_TABS:Array = ["信息", "能力", "星神", "守护", "阶段"];

      private var service:PetWarehouse2014;
      private var lists:Array = [[], [], []];
      private var kind:int = 0;
      private var sort:int = 2;
      private var page:int = 0;
      private var search:String = "";
      private var chosen:PetWarehouseInfo;
      private var chosenFull:PetBriefInfo;
      private var top:Sprite = new Sprite();
      private var bottom:Sprite = new Sprite();
      private var searchBox:TextField;

      public function WarehousePanel(service:PetWarehouse2014)
      {
         super();
         this.service = service;
         this.drawMachine();
         addChild(this.top);
         addChild(this.bottom);
      }

      /** The three lists: the warehouse's 精灵, the 精英 ones, those to let go. */
      public function setLists(ns:Array, es:Array, rb:Array) : void
      {
         this.lists = [ns || [], es || [], rb || []];
         if(this.chosen != null && this.find(this.chosen.id) == null)
         {
            this.chosen = null;
            this.chosenFull = null;
         }
         this.redraw();
      }

      /** (the service's older call: one list, all as the warehouse's 精灵) */
      public function setList(l:Array) : void
      {
         this.setLists(l, [], []);
      }

      private function find(id:int) : PetWarehouseInfo
      {
         for each(var l:Array in this.lists)
         {
            for each(var p:PetWarehouseInfo in l)
            {
               if(p.id == id)
               {
                  return p;
               }
            }
         }
         return null;
      }

      private function kindOf(id:int) : int
      {
         for(var k:int = 0; k < 3; k++)
         {
            for each(var p:PetWarehouseInfo in this.lists[k])
            {
               if(p.id == id)
               {
                  return k;
               }
            }
         }
         return -1;
      }

      // ───────────── the machine ─────────────

      private function drawMachine() : void
      {
         var g:Graphics = this.graphics;
         var m:Matrix = new Matrix();
         // the side lugs
         m.createGradientBox(100, 140, 0, 0, 250);
         g.lineStyle(5, 0xFFFFFF);
         g.beginGradientFill(GradientType.LINEAR, [0x2C8BDB, 0x8ED3FA], [1, 1], [0, 255], m);
         g.drawRoundRect(0, 250, 110, 150, 70, 70);
         g.endFill();
         m.createGradientBox(100, 140, 0, W - 110, 250);
         g.beginGradientFill(GradientType.LINEAR, [0x8ED3FA, 0x2C8BDB], [1, 1], [0, 255], m);
         g.drawRoundRect(W - 110, 250, 110, 150, 70, 70);
         g.endFill();
         // the dome on top
         m.createGradientBox(170, 60, Math.PI / 2, 295, 0);
         g.lineStyle(4, 0x3C97DC);
         g.beginGradientFill(GradientType.LINEAR, [0xFFFFFF, 0xA9DDFB], [1, 1], [0, 255], m);
         g.drawRoundRect(295, 0, 170, 64, 40, 40);
         g.endFill();
         g.lineStyle();
         g.beginFill(0x6EC0F3);
         g.drawRoundRect(330, 12, 100, 22, 18, 18);
         g.endFill();
         // the body
         m.createGradientBox(W - 60, H - 40, Math.PI / 2, 30, 34);
         g.lineStyle(8, 0xFFFFFF);
         g.beginGradientFill(GradientType.LINEAR, [0xBFE7FD, 0x47A8EC, 0x2479C9], [1, 1, 1], [0, 110, 255], m);
         g.drawRoundRect(30, 34, W - 60, H - 52, 90, 90);
         g.endFill();
         // the upper board
         g.lineStyle(3, 0x86C9F2);
         g.beginFill(0xE6F5FF);
         g.drawRoundRect(56, 52, W - 112, 262, 40, 40);
         g.endFill();
         // the lower trough
         m.createGradientBox(W - 120, 168, Math.PI / 2, 60, 330);
         g.lineStyle(3, 0x0E4C8E);
         g.beginGradientFill(GradientType.LINEAR, [0x0D3E78, 0x1D67AF], [1, 1], [0, 255], m);
         g.drawRoundRect(60, 350, W - 120, 132, 30, 30);
         g.endFill();
         // the page turner's pill
         g.lineStyle(3, 0xFFFFFF);
         g.beginFill(0x8ACFF7);
         g.drawRoundRect(W / 2 - 74, H - 38, 148, 30, 30, 30);
         g.endFill();
         var close:Sprite = new Sprite();
         close.graphics.lineStyle(3, 0xFFFFFF);
         close.graphics.beginFill(0xE8432C);
         close.graphics.drawCircle(15, 15, 15);
         close.graphics.endFill();
         close.graphics.lineStyle(4, 0xFFFFFF);
         close.graphics.moveTo(9, 9);
         close.graphics.lineTo(21, 21);
         close.graphics.moveTo(21, 9);
         close.graphics.lineTo(9, 21);
         close.x = W - 96;
         close.y = 58;
         close.buttonMode = true;
         close.name = "btnClose";
         close.filters = [new DropShadowFilter(2, 45, 0, 0.3)];
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            hide();
         });
         addChild(close);
         this.searchBox = new TextField();
         this.searchBox.type = TextFieldType.INPUT;
         this.searchBox.defaultTextFormat = new TextFormat(FONT, 12, 0x333333);
         this.searchBox.background = true;
         this.searchBox.backgroundColor = 0xFFFFFF;
         this.searchBox.border = true;
         this.searchBox.borderColor = 0x86C9F2;
         this.searchBox.x = W - 186;
         this.searchBox.y = 324;
         this.searchBox.width = 104;
         this.searchBox.height = 20;
         this.searchBox.maxChars = 10;
         this.searchBox.addEventListener(Event.CHANGE, function(e:Event):void
         {
            search = searchBox.text;
            page = 0;
            redrawBottom();
         });
         addChild(this.searchBox);
         var hint:TextField = text("精灵名字", 11, 0x9AB5C8, false);
         hint.name = "searchHint";
         hint.x = this.searchBox.x + 4;
         hint.y = this.searchBox.y + 2;
         addChild(hint);
         var glass:Sprite = new Sprite();
         glass.graphics.lineStyle(3, 0xE8432C);
         glass.graphics.drawCircle(7, 7, 6);
         glass.graphics.moveTo(11, 11);
         glass.graphics.lineTo(17, 17);
         glass.x = this.searchBox.x + this.searchBox.width + 4;
         glass.y = this.searchBox.y;
         glass.mouseEnabled = false;
         addChild(glass);
      }

      private function redraw() : void
      {
         this.redrawTop();
         this.redrawBottom();
      }

      // ───────────── the 精灵 chosen ─────────────

      private function redrawTop() : void
      {
         clear(this.top);
         var g:Graphics = this.top.graphics;
         g.clear();
         // the card of the figure
         g.lineStyle(3, 0xE0A940);
         g.beginFill(0xFFF6DD);
         g.drawRoundRect(72, 62, 250, 240, 24, 24);
         g.endFill();
         var m:Matrix = new Matrix();
         m.createGradientBox(214, 150, 0, 90, 100);
         g.lineStyle(2, 0x7B5AB8);
         g.beginGradientFill(GradientType.RADIAL, [0x6B4FA8, 0x22184A], [1, 1], [0, 255], m);
         g.drawRoundRect(90, 98, 214, 150, 18, 18);
         g.endFill();
         // the name plate
         g.lineStyle(2, 0xD7A64A);
         g.beginFill(0xFFFFFF);
         g.drawRoundRect(140, 68, 116, 24, 20, 20);
         g.endFill();
         // the 信息 card
         g.lineStyle(3, 0xE0A940);
         g.beginFill(0xFFF6DD);
         g.drawRoundRect(334, 88, 352, 214, 20, 20);
         g.endFill();
         for(var t:int = 0; t < INFO_TABS.length; t++)
         {
            var tab:Sprite = this.tabShape(INFO_TABS[t], 60, t == 0, 0xF6A623, 0xFFD27A);
            tab.x = 344 + t * 64;
            tab.y = 64;
            tab.alpha = t == 0 ? 1 : 0.75;
            this.top.addChild(tab);
         }
         var p:PetWarehouseInfo = this.chosen;
         var name:TextField = text(p != null ? (p.customName || p.name) : "请选择精灵", 13, 0x6A3A0A, true);
         name.x = 198 - name.width / 2;
         name.y = 71;
         this.top.addChild(name);
         if(p == null)
         {
            var none:TextField = text("点击下面的精灵\n看看它的资料吧！", 14, 0xFFFFFF, true);
            none.x = 197 - none.width / 2;
            none.y = 150;
            this.top.addChild(none);
            return;
         }
         var fig:Sprite = new Sprite();
         fig.mouseEnabled = false;
         fig.mouseChildren = false;
         this.top.addChild(fig);
         fitPet(fig, p.raceId, 197, 174, 190, 136);
         var k:int = this.kindOf(p.id);
         var toBag:Sprite = button("放入背包", 74);
         toBag.x = 82;
         toBag.y = 260;
         toBag.addEventListener(MouseEvent.CLICK, this.onToBag);
         this.top.addChild(toBag);
         var elite:Sprite = button(k == 1 ? "取消精英" : "设为精英", 74);
         elite.x = 160;
         elite.y = 260;
         elite.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            mark("2_1_O", {"pi":p.id, "e":k != 1});
         });
         this.top.addChild(elite);
         var bye:Sprite = button(k == 2 ? "取回" : "放生", 74);
         bye.x = 238;
         bye.y = 260;
         bye.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            mark("2_1_P", {"pi":p.id, "f":k != 2});
         });
         this.top.addChild(bye);
         // the 信息 card's lines
         var f:PetBriefInfo = this.chosenFull;
         var lv:TextField = text("等级：" + p.level, 20, 0xB2560A, true);
         lv.x = 352;
         lv.y = 100;
         this.top.addChild(lv);
         var gift:String = "";
         var power:String = "";
         var expLine:String = "";
         var frac:Number = 0;
         try
         {
            if(f != null)
            {
               gift = f.giftDesc;
               power = String(f.battlePower);
               if(f.nextLevelExp > 0)
               {
                  expLine = f.curExp + "/" + f.nextLevelExp;
                  frac = Math.max(0, Math.min(1, f.curExp / f.nextLevelExp));
               }
            }
         }
         catch(e:Error)
         {
         }
         var lines:Array = [["天赋：", gift || "—"], ["星神：", "—"], ["守护：", "—"]];
         for(var i:int = 0; i < lines.length; i++)
         {
            var l:TextField = text(lines[i][0] + lines[i][1], 13, 0x6A3A0A, false);
            l.x = 490;
            l.y = 100 + i * 22;
            this.top.addChild(l);
         }
         var el:TextField = text("升级所需经验：", 13, 0x6A3A0A, true);
         el.x = 352;
         el.y = 172;
         this.top.addChild(el);
         var bar:Sprite = new Sprite();
         bar.graphics.lineStyle(1, 0x1F5C99);
         bar.graphics.beginFill(0x123B66);
         bar.graphics.drawRoundRect(0, 0, 200, 14, 8, 8);
         bar.graphics.endFill();
         bar.graphics.lineStyle();
         bar.graphics.beginFill(0x4FC1FF);
         bar.graphics.drawRoundRect(1, 1, 198 * frac, 12, 8, 8);
         bar.graphics.endFill();
         bar.x = 456;
         bar.y = 175;
         this.top.addChild(bar);
         var et:TextField = text(expLine, 11, 0xFFFFFF, false);
         et.x = 556 - et.width / 2;
         et.y = 174;
         this.top.addChild(et);
         var pw:TextField = text("战力 " + (power || "—"), 24, 0xFFE25A, true);
         pw.filters = [new GlowFilter(0x1C4E9C, 1, 4, 4, 10)];
         pw.x = 510 - pw.width / 2;
         pw.y = 204;
         this.top.addChild(pw);
      }

      private function onToBag(e:MouseEvent) : void
      {
         if(this.chosen == null)
         {
            return;
         }
         this.service.sendPetToPackageWithNoPanel(this.chosen);
         this.chosen = null;
         this.chosenFull = null;
         this.refreshSoon();
      }

      private function mark(cmd:String, params:Object) : void
      {
         var got:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(cmd, got);
            refreshSoon();
         };
         SocketClient.instance.addEventListener(cmd, got);
         SocketClient.instance.sendXtMessage("PJXExtension", cmd, params);
      }

      private function refreshSoon() : void
      {
         var self:WarehousePanel = this;
         this.service.loadLists(function(ns:Array, es:Array, rb:Array):void
         {
            self.setLists(ns, es, rb);
         });
      }

      private function choose(p:PetWarehouseInfo) : void
      {
         this.chosen = p;
         this.chosenFull = null;
         this.redraw();
         var self:WarehousePanel = this;
         var got:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener("2_1_R", got);
            if(self.chosen == p && e.params.p != null)
            {
               try
               {
                  self.chosenFull = PetBriefInfo.parseInfo(e.params.p);
               }
               catch(err:Error)
               {
               }
               self.redrawTop();
            }
         };
         SocketClient.instance.addEventListener("2_1_R", got);
         SocketClient.instance.sendXtMessage("PJXExtension", "2_1_R", {"pi":p.id});
      }

      // ───────────── the lists ─────────────

      private function shown() : Array
      {
         var l:Array = (this.lists[this.kind] as Array).concat();
         if(this.search != "")
         {
            l = l.filter(function(p:PetWarehouseInfo, ... rest):Boolean
            {
               return (p.customName || p.name).indexOf(search) >= 0;
            });
         }
         var key:Function = function(p:PetWarehouseInfo):Number
         {
            try
            {
               if(sort == 0)
               {
                  return p.dictData.attribute1 * 10000 + p.raceId;
               }
               if(sort == 1)
               {
                  return p.dictData.job * 10000 + p.raceId;
               }
            }
            catch(e:Error)
            {
            }
            return sort == 3 ? p.obtainTime : p.level * 100000 + p.raceId;
         };
         l.sort(function(a:PetWarehouseInfo, b:PetWarehouseInfo):int
         {
            var x:Number = key(a);
            var y:Number = key(b);
            return sort >= 2 ? (x > y ? -1 : (x < y ? 1 : 0)) : (x < y ? -1 : (x > y ? 1 : 0));
         });
         return l;
      }

      private function redrawBottom() : void
      {
         clear(this.bottom);
         var hint:DisplayObject = getChildByName("searchHint");
         if(hint != null)
         {
            hint.visible = this.searchBox.text == "";
         }
         for(var k:int = 0; k < KINDS.length; k++)
         {
            var t:Sprite = this.tabShape(KINDS[k] + "(" + (this.lists[k] as Array).length + ")", 96, k == this.kind, 0x2F86D2, 0xBFE4FB);
            t.x = 66 + k * 100;
            t.y = 322;
            t.name = "kind_" + k;
            t.buttonMode = true;
            t.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               kind = int(String(e.currentTarget.name).split("_")[1]);
               page = 0;
               redrawBottom();
            });
            this.bottom.addChild(t);
         }
         for(var s:int = 0; s < SORTS.length; s++)
         {
            var b:Sprite = button(SORTS[s], 40, s == this.sort);
            b.x = 372 + s * 44;
            b.y = 322;
            b.name = "sort_" + s;
            b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               sort = int(String(e.currentTarget.name).split("_")[1]);
               page = 0;
               redrawBottom();
            });
            this.bottom.addChild(b);
         }
         var l:Array = this.shown();
         var per:int = COLS * ROWS;
         var pages:int = Math.max(1, Math.ceil(l.length / per));
         this.page = Math.max(0, Math.min(this.page, pages - 1));
         for(var i:int = 0; i < per; i++)
         {
            var p:PetWarehouseInfo = l[this.page * per + i] as PetWarehouseInfo;
            var c:Sprite = this.cell(p);
            c.x = 84 + (i % COLS) * 100;
            c.y = 358 + int(i / COLS) * 62;
            this.bottom.addChild(c);
         }
         if(l.length == 0)
         {
            var none:TextField = text(this.search != "" ? "没有找到这个名字的精灵" : (this.kind == 0 ? "仓库里还没有精灵哦" : "这里还没有精灵哦"), 14, 0xBFE4FB, true);
            none.x = W / 2 - none.width / 2;
            none.y = 404;
            this.bottom.addChild(none);
         }
         var prev:Sprite = arrow(false);
         prev.x = W / 2 - 66;
         prev.y = H - 33;
         prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            page = Math.max(0, page - 1);
            redrawBottom();
         });
         this.bottom.addChild(prev);
         var next:Sprite = arrow(true);
         next.x = W / 2 + 46;
         next.y = H - 33;
         next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            page = page + 1;
            redrawBottom();
         });
         this.bottom.addChild(next);
         var pt:TextField = text(this.page + 1 + "/" + pages, 14, 0x0D3E78, true);
         pt.x = W / 2 - pt.width / 2;
         pt.y = H - 32;
         this.bottom.addChild(pt);
      }

      private function cell(p:PetWarehouseInfo) : Sprite
      {
         var s:Sprite = new Sprite();
         var on:Boolean = p != null && this.chosen != null && this.chosen.id == p.id;
         var m:Matrix = new Matrix();
         m.createGradientBox(86, 56, Math.PI / 2);
         s.graphics.lineStyle(on ? 4 : 3, on ? 0xFFF35A : 0xF2A43A);
         s.graphics.beginGradientFill(GradientType.LINEAR, p != null ? [0xFFE6A6, 0xF7B54A] : [0x2A5F9E, 0x1E4C82], [1, 1], [0, 255], m);
         s.graphics.drawRoundRect(0, 0, 86, 56, 12, 12);
         s.graphics.endFill();
         if(p == null)
         {
            return s;
         }
         var fig:Sprite = new Sprite();
         fig.mouseEnabled = false;
         fig.mouseChildren = false;
         s.addChild(fig);
         fitPet(fig, p.raceId, 43, 26, 80, 48);
         var lv:TextField = text("Lv." + p.level, 10, 0xFFFFFF, true);
         lv.filters = [new GlowFilter(0x6A3A0A, 1, 3, 3, 8)];
         lv.x = 4;
         lv.y = 40;
         s.addChild(lv);
         s.buttonMode = true;
         s.mouseChildren = false;
         s.name = "pet_" + p.id;
         s.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            choose(p);
         });
         return s;
      }

      // ───────────── drawing helpers ─────────────

      private function tabShape(label:String, w:int, on:Boolean, onColor:uint, offColor:uint) : Sprite
      {
         var t:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(w, 24, Math.PI / 2);
         t.graphics.lineStyle(2, on ? 0xFFFFFF : 0x7FB9E0);
         t.graphics.beginGradientFill(GradientType.LINEAR, on ? [0xFFFFFF, onColor] : [0xFFFFFF, offColor], [1, 1], [0, on ? 90 : 255], m);
         t.graphics.drawRoundRectComplex(0, 0, w, 24, 10, 10, 0, 0);
         t.graphics.endFill();
         var tf:TextField = text(label, 12, on ? 0xFFFFFF : 0x1F5C99, true);
         if(on)
         {
            tf.filters = [new GlowFilter(0x8A4A06, 1, 3, 3, 6)];
         }
         tf.x = w / 2 - tf.width / 2;
         tf.y = 4;
         t.addChild(tf);
         t.mouseChildren = false;
         return t;
      }

      private static function clear(s:Sprite) : void
      {
         while(s.numChildren > 0)
         {
            s.removeChildAt(0);
         }
      }

      private static function arrow(right:Boolean) : Sprite
      {
         var a:Sprite = new Sprite();
         a.graphics.beginFill(0x1F6FB8);
         if(right)
         {
            a.graphics.moveTo(0, 0);
            a.graphics.lineTo(16, 10);
            a.graphics.lineTo(0, 20);
         }
         else
         {
            a.graphics.moveTo(16, 0);
            a.graphics.lineTo(0, 10);
            a.graphics.lineTo(16, 20);
         }
         a.graphics.endFill();
         a.buttonMode = true;
         return a;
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

      private static function button(t:String, w:int, on:Boolean = false) : Sprite
      {
         var s:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(w, 24, Math.PI / 2);
         s.graphics.lineStyle(2, on ? 0xFFFFFF : 0xB5600B);
         s.graphics.beginGradientFill(GradientType.LINEAR, on ? [0xFFF2B0, 0xFFB52E] : [0xFFD25A, 0xF39A1C], [1, 1], [0, 255], m);
         s.graphics.drawRoundRect(0, 0, w, 24, 12, 12);
         s.graphics.endFill();
         var tf:TextField = text(t, 12, 0xFFFFFF, true);
         tf.filters = [new GlowFilter(0x8A3A00, 1, 3, 3, 6)];
         tf.x = w / 2 - tf.width / 2;
         tf.y = 4;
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
         tf.multiline = true;
         tf.defaultTextFormat = new TextFormat(FONT, size, color, bold);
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
