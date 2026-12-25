// REBUILT: the 2014 精灵背包. The 2014 module is lost and no screenshot of the whole bag was found;
// the 2014 奥奇指引 book (catalog/aoqiguide/aoqiguide2.swf, page "如何使用经验果" and the page of
// healing) shows its parts, and the bag is put together after them:
//   - a blue panel; along its bottom the row of the bag's 精灵 (orange balls, image 320), with the
//     round 全体恢复 button beside the first (image 93);
//   - above the row, at the left, the card of the chosen 精灵 (image 309): a parchment card with a
//     metal tag of its 系别 at its left edge, its gender and name at the top, its figure, and the
//     buttons 锻炼, 入库, 跟随, 坐骑, 道具 (the buttons are the book's own pictures, Art);
//   - right of the card a dark blue field (image 316): the chosen 精灵's numbers, or, after 道具,
//     the grid of the items that can be used on it (经验果 …), used by a click.
// RECONSTRUCTED: the layout of the parts, the numbers field and the words of the messages.
//
// The bag tells the game what the player does in it as the later bag (petpackage, a copy of 2016)
// did, for the quest scripts that wait for it: a click on a 精灵 sends NewbieEvent "pet_ball_click"
// {info}, the 道具 button "item_info_switch_click"; an item is used after a confirm dialog (the later
// bag's UseableItemModule: the item-use table's confirm message, or "你确定要使用1个…吗？"). Its parts
// are named (bagBall_<race>, bagItems, bagItem_<item>, bagHeal), so that a pointer can find them.
package mmo.petpackage2014
{
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IEventDispatcher;
   import flash.events.MouseEvent;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.utils.setTimeout;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.materialuse.IMaterialUseService;
   import mmo.interfaces.materialuse.MaterialUseDefine;
   import mmo.interfaces.newbie.NewbieEvent;
   import mmo.interfaces.newbie.NewbieEventDispatcher;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataEvent;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconType;

   public class BagPanel extends Sprite
   {
      public static const W:int = 660;
      public static const H:int = 330;
      private static const CARD_X:int = 34;
      private static const CARD_Y:int = 14;
      private static const CARD_W:int = 150;
      private static const CARD_H:int = 172;
      private static const FIELD_X:int = 200;
      private static const FIELD_Y:int = 14;
      private static const FIELD_W:int = 440;
      private static const FIELD_H:int = 172;
      private static const ROW_Y:int = 258;

      /** The items of the 2014 numbers that can be used on a 精灵 (the later bag's ItemConfig, ≤ 1000). */
      public static const PET_ITEMS:Array = [5, 6, 7, 8, 9, 45, 46, 159, 177, 198, 223, 228, 260, 261, 271, 272, 273, 274, 275, 276, 320, 327, 344, 349, 378, 403, 452, 453, 476, 510, 511, 556, 586, 593, 616, 731, 739, 974, 975,
         329, 451, 512, 737, 10, 11, 13, 14, 16, 17, 19, 20, 22, 23, 25, 26, 28, 29, 48, 132, 133, 134, 135, 136, 137, 138, 253, 254, 255, 256, 257, 258, 259, 264, 265, 266, 267, 268, 269, 270];
      /** Of those, the ones that give experience (the server uses these). */
      public static const EXP_ITEMS:Array = [5, 6, 7, 8, 9, 159, 177, 198, 223, 228, 271, 272, 273, 274, 275, 276, 320, 327, 344, 349, 378, 403, 452, 453, 476, 510, 511, 556, 586, 593, 731, 739, 974, 975];

      private var balls:Array = [];
      private var row:Sprite = new Sprite();
      private var card:Sprite = new Sprite();
      private var field:Sprite = new Sprite();
      private var chosen:PetBriefInfo;
      private var showingItems:Boolean = false;
      private var itemPage:int = 0;

      public function BagPanel()
      {
         super();
         this.drawFrame();
         addChild(this.card);
         addChild(this.field);
         addChild(this.row);
         var heal:Sprite = new Sprite();
         var hb:DisplayObject = Art.bitmap(Art.Heal);
         heal.addChild(hb);
         var hl:TextField = Art.centered("全体恢复", 12, 0xB8360A, 70, true, 0xFFFFFF);
         hl.x = -5;
         hl.y = 36;
         heal.addChild(hl);
         heal.x = -38;
         heal.y = ROW_Y - 60;
         heal.buttonMode = true;
         heal.mouseChildren = false;
         heal.name = "bagHeal";
         heal.addEventListener(MouseEvent.CLICK, this.onHeal);
         addChild(heal);
         var close:Sprite = Art.closeButton();
         close.x = W - 8;
         close.y = 8;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            hide();
         });
         addChild(close);
         addEventListener(Event.ADDED_TO_STAGE, this.onAdded);
         addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved);
      }

      private function drawFrame() : void
      {
         var m:Matrix = new Matrix();
         m.createGradientBox(W, H, Math.PI / 2, 0, 0);
         graphics.lineStyle(4, Art.BLUE_DARK);
         graphics.beginGradientFill(GradientType.LINEAR, [0x8FE0FF, Art.BLUE_LIGHT, Art.BLUE], [1, 1, 1], [0, 60, 255], m);
         graphics.drawRoundRect(0, 0, W, H, 34, 34);
         graphics.endFill();
         graphics.lineStyle(2, 0xDAFAFF, 0.8);
         graphics.drawRoundRect(5, 5, W - 10, H - 10, 28, 28);
         // the field right of the card (image 316: a dark blue field in a light edge)
         Art.box(graphics, FIELD_X - 4, FIELD_Y - 4, FIELD_W + 8, FIELD_H + 8, 16, 0x35ABDB, 0x2D93C8, Art.BLUE_DARK, 2);
         Art.box(graphics, FIELD_X, FIELD_Y, FIELD_W, FIELD_H, 12, Art.GRID_DARK, Art.GRID, -1);
         // the tray of the row
         Art.box(graphics, 12, ROW_Y - 26, W - 24, 82, 26, 0x0B6FB0, Art.NAVY, 0x013B53, 2);
      }

      private function svc() : IPetDataService
      {
         return ServiceContainer.getService(IPetDataService) as IPetDataService;
      }

      private function onAdded(e:Event) : void
      {
         var d:IEventDispatcher = this.svc() as IEventDispatcher;
         if(d != null)
         {
            d.addEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE, this.onChanged);
            d.addEventListener(PetDataEvent.PET_PROPERTY_CHANDE, this.onChanged);
            d.addEventListener(PetDataEvent.FOLLOW_PET_UPDATE, this.onChanged);
         }
         this.refresh();
      }

      private function onRemoved(e:Event) : void
      {
         var d:IEventDispatcher = this.svc() as IEventDispatcher;
         if(d != null)
         {
            d.removeEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE, this.onChanged);
            d.removeEventListener(PetDataEvent.PET_PROPERTY_CHANDE, this.onChanged);
            d.removeEventListener(PetDataEvent.FOLLOW_PET_UPDATE, this.onChanged);
         }
      }

      private function onChanged(e:Event) : void
      {
         this.refresh();
      }

      public function hide() : void
      {
         if(!ModalDialogManager.getInstance().removeModalDialog(this) && parent != null)
         {
            parent.removeChild(this);
         }
      }

      /** Shows the bag again from the pet data service (after any change). */
      public function refresh() : void
      {
         var pets:Array = [];
         try
         {
            pets = this.svc().getMyPets(0);
         }
         catch(e:Error)
         {
         }
         while(this.row.numChildren > 0)
         {
            this.row.removeChildAt(0);
         }
         this.balls = [];
         var follow:int = 0;
         try
         {
            follow = this.svc().getCurFollowPetId();
         }
         catch(e2:Error)
         {
         }
         // the 精灵 of the current formation (战术) go into battle: they wear the 出阵 tag
         var team:Array = [];
         try
         {
            var fs:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
            if(fs != null)
            {
               team = fs.getCurrentFormationPet() || [];
            }
         }
         catch(e3:Error)
         {
         }
         var keep:PetBriefInfo = null;
         for(var i:int = 0; i < pets.length && i < 6; i++)
         {
            var info:PetBriefInfo = pets[i] as PetBriefInfo;
            if(info == null)
            {
               continue;
            }
            var b:PetBall = new PetBall(info, info.id == follow, team.indexOf(info.id) != -1);
            b.name = "bagBall_" + info.raceId;
            b.x = 72 + i * 102;
            b.y = ROW_Y;
            b.addEventListener(MouseEvent.CLICK, this.onBall);
            this.row.addChild(b);
            this.balls.push(b);
            if(this.chosen != null && this.chosen.id == info.id)
            {
               keep = info;
            }
         }
         if(this.balls.length == 0)
         {
            this.chosen = null;
            this.drawCard();
            this.drawField();
            return;
         }
         this.choose(keep != null ? keep : (this.balls[0] as PetBall).info);
      }

      private function onBall(e:MouseEvent) : void
      {
         var b:PetBall = e.currentTarget as PetBall;
         if(b != null)
         {
            this.showingItems = false;
            this.choose(b.info);
            NewbieEventDispatcher.getInstance().dispatchEvent(new NewbieEvent("pet_ball_click", {"info": b.info, "index": this.balls.indexOf(b), "page": 0}));
         }
      }

      private function choose(info:PetBriefInfo) : void
      {
         this.chosen = info;
         for each(var b:PetBall in this.balls)
         {
            b.chosen = b.info.id == info.id;
         }
         this.drawCard();
         this.drawField();
      }

      // ───────────── the card (image 309) ─────────────

      private function drawCard() : void
      {
         while(this.card.numChildren > 0)
         {
            this.card.removeChildAt(0);
         }
         this.card.graphics.clear();
         this.card.x = CARD_X;
         this.card.y = CARD_Y;
         var g:* = this.card.graphics;
         Art.box(g, 0, 0, CARD_W, CARD_H, 14, Art.GOLD, Art.GOLD_DARK, 0x8A5A0A, 2);
         Art.box(g, 5, 5, CARD_W - 10, CARD_H - 10, 10, 0xFFF1CC, Art.PARCHMENT, -1);
         // faint rings behind the figure, as on the 2014 card
         g.lineStyle(1, 0xEED9A0, 0.7);
         g.drawCircle(CARD_W / 2 + 6, 82, 40);
         g.drawCircle(CARD_W / 2 + 6, 82, 28);
         g.lineStyle();
         var info:PetBriefInfo = this.chosen;
         if(info == null)
         {
            var none:TextField = Art.centered("背包里没有精灵", 12, 0x8A5A0A, CARD_W);
            none.y = 76;
            this.card.addChild(none);
            return;
         }
         // the name plate and the gender
         Art.box(g, 36, 9, 98, 19, 6, 0xFFFBEF, 0xFCEFD0, 0xE8CF8E, 1);
         var name:TextField = Art.centered(info.nameAuto, 12, 0x6A6A6A, 98, true);
         name.x = 36;
         name.y = 9;
         this.card.addChild(name);
         var sex:TextField = Art.text(info.gender == 2 ? "♀" : "♂", 14, info.gender == 2 ? 0xF0559A : 0x2E86DE, true);
         sex.x = 19;
         sex.y = 8;
         this.card.addChild(sex);
         // the figure
         var figure:Sprite = new Sprite();
         this.card.addChild(figure);
         Art.petIcon(figure, info.faceId, PetIconType.LARGE, CARD_W / 2 + 8, 134, 0.85);
         // the metal tag of its 系别, hanging at the left edge
         var tag:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(34, 62, 0, 0, 0);
         tag.graphics.lineStyle(3, 0x2A2A2A);
         tag.graphics.beginGradientFill(GradientType.LINEAR, [0xFFFFFF, 0xB8B8B8], [1, 1], [0, 255], m);
         tag.graphics.drawRoundRect(0, 0, 34, 62, 14, 14);
         tag.graphics.endFill();
         tag.graphics.lineStyle(4, 0xE0A020);
         tag.graphics.moveTo(17, 0);
         tag.graphics.lineTo(17, -34);
         var a1:TextField = Art.centered(this.attr(info, 1), 14, 0x6A4A10, 34, true, 0xFFFFFF);
         a1.y = 8;
         tag.addChild(a1);
         var a2:TextField = Art.centered(this.attr(info, 2), 14, 0x4A4A8A, 34, true, 0xFFFFFF);
         a2.y = 34;
         tag.addChild(a2);
         tag.x = -24;
         tag.y = 44;
         this.card.addChild(tag);
         // the buttons, the 2014 book's own pictures
         this.cardButton(Art.Duanlian, 4, 110, "锻炼", this.onTrain);
         this.cardButton(Art.Ruku, 4, 140, "入库", this.onStore);
         this.cardButton(Art.Gensui, 35, 140, "跟随", this.onFollow);
         this.cardButton(Art.Zuoqi, 69, 140, "坐骑", this.onRide);
         this.cardButton(Art.Daoju, 104, 140, "道具", this.onItems).name = "bagItems";
         // a click on the figure shows all of the 精灵 (the pet data service's own panel)
         var hit:Sprite = new Sprite();
         hit.graphics.beginFill(0, 0);
         hit.graphics.drawRect(40, 32, 100, 100);
         hit.graphics.endFill();
         hit.buttonMode = true;
         hit.addEventListener(MouseEvent.CLICK, this.onDetail);
         this.card.addChild(hit);
      }

      private function attr(info:PetBriefInfo, n:int) : String
      {
         try
         {
            var s:String = n == 1 ? info.dictData.att1Desc : info.dictData.att2Desc;
            return s == null ? "" : s.charAt(0);
         }
         catch(e:Error)
         {
         }
         return "";
      }

      private function cardButton(art:Class, x:int, y:int, tip:String, onClick:Function) : Sprite
      {
         var b:Sprite = new Sprite();
         b.addChild(Art.bitmap(art));
         b.x = x;
         b.y = y;
         b.buttonMode = true;
         b.mouseChildren = false;
         b.addEventListener(MouseEvent.CLICK, onClick);
         b.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            b.y = y - 2;
         });
         b.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            b.y = y;
         });
         this.card.addChild(b);
         return b;
      }

      // ───────────── the field right of the card ─────────────

      private function drawField() : void
      {
         while(this.field.numChildren > 0)
         {
            this.field.removeChildAt(0);
         }
         this.field.x = FIELD_X;
         this.field.y = FIELD_Y;
         if(this.chosen == null)
         {
            return;
         }
         if(this.showingItems)
         {
            this.drawItems();
         }
         else
         {
            this.drawNumbers();
         }
      }

      private function drawNumbers() : void
      {
         var info:PetBriefInfo = this.chosen;
         var t:TextField = Art.text(info.nameAuto + "   Lv." + info.level, 16, 0xFFF2A8, true, 0x062A48);
         t.x = 14;
         t.y = 8;
         this.field.addChild(t);
         var job:String = "";
         var att:String = "";
         try
         {
            job = info.dictData.jobDesc;
            att = info.dictData.att1Desc + (info.dictData.att2Desc ? " " + info.dictData.att2Desc : "");
         }
         catch(e:Error)
         {
         }
         var line:TextField = Art.text("系别：" + att + "    职业：" + job + "    战斗力：" + info.battlePower, 12, 0xDAFAFF, false);
         line.x = 14;
         line.y = 34;
         this.field.addChild(line);
         // experience
         var need:int = Math.max(1, info.nextLevelExp);
         var ex:TextField = Art.text("经验：" + info.curExp + " / " + info.nextLevelExp, 12, 0xDAFAFF);
         ex.x = 14;
         ex.y = 56;
         this.field.addChild(ex);
         var bar:Shape = new Shape();
         bar.graphics.beginFill(0x062A48);
         bar.graphics.drawRoundRect(170, 60, 250, 10, 8, 8);
         bar.graphics.endFill();
         bar.graphics.beginFill(0x7BE03A);
         bar.graphics.drawRoundRect(171, 61, 248 * Math.min(1, info.curExp / need), 8, 7, 7);
         bar.graphics.endFill();
         this.field.addChild(bar);
         var bp:* = null;
         try
         {
            bp = info.battleProperty;
         }
         catch(e2:Error)
         {
         }
         var rows:Array = bp == null ? [] : [["生命", int(bp.maxHP)], ["速度", int(bp.speed)], ["物攻", int(bp.physicalAttack)], ["物防", int(bp.physicalDefence)], ["魔攻", int(bp.magicAttack)], ["魔防", int(bp.magicDefence)]];
         for(var i:int = 0; i < rows.length; i++)
         {
            var cell:Sprite = new Sprite();
            Art.box(cell.graphics, 0, 0, 130, 22, 10, 0x2D7FC0, 0x1E66A8, 0x35ABDB, 1);
            var k:TextField = Art.text(rows[i][0], 12, 0xFFE680, true);
            k.x = 8;
            k.y = 2;
            cell.addChild(k);
            var v:TextField = Art.text(String(rows[i][1]), 12, 0xFFFFFF, true);
            v.x = 50;
            v.y = 2;
            cell.addChild(v);
            cell.x = 14 + (i % 3) * 140;
            cell.y = 82 + int(i / 3) * 28;
            this.field.addChild(cell);
         }
         var detail:Sprite = Art.button("详细资料", 76);
         detail.x = 14;
         detail.y = 142;
         detail.addEventListener(MouseEvent.CLICK, this.onDetail);
         this.field.addChild(detail);
         var first:Sprite = Art.button("设为首发", 76);
         first.x = 100;
         first.y = 142;
         first.addEventListener(MouseEvent.CLICK, this.onFirst);
         this.field.addChild(first);
      }

      private function myPetItems() : Array
      {
         var out:Array = [];
         try
         {
            var items:IItemService = ServiceContainer.getService(IItemService) as IItemService;
            for each(var u:UserMaterial in items.getMyMaterials())
            {
               if(u != null && u.quantity > 0 && PET_ITEMS.indexOf(u.materialId) != -1)
               {
                  out.push(u);
               }
            }
         }
         catch(e:Error)
         {
         }
         out.sortOn("materialId", Array.NUMERIC);
         return out;
      }

      /** The item grid (image 316: cells on a dark blue field, the number of each at its foot). */
      private function drawItems() : void
      {
         var items:Array = this.myPetItems();
         var per:int = 12;
         var pages:int = Math.max(1, Math.ceil(items.length / per));
         this.itemPage = Math.max(0, Math.min(this.itemPage, pages - 1));
         var title:TextField = Art.text("给 " + this.chosen.nameAuto + " 使用道具", 14, 0xFFF2A8, true, 0x062A48);
         title.x = 14;
         title.y = 6;
         this.field.addChild(title);
         for(var i:int = 0; i < per; i++)
         {
            var cell:Sprite = new Sprite();
            Art.box(cell.graphics, 0, 0, 62, 54, 10, 0x1E5AA2, 0x134C79, 0x35ABDB, 1.5);
            cell.graphics.beginFill(0x35ABDB, 0.8);
            cell.graphics.drawEllipse(9, 38, 44, 10);
            cell.graphics.endFill();
            cell.x = 14 + (i % 6) * 70;
            cell.y = 30 + int(i / 6) * 62;
            var u:UserMaterial = items[this.itemPage * per + i] as UserMaterial;
            if(u != null)
            {
               try
               {
                  var view:DisplayObject = (ServiceContainer.getService(IItemService) as IItemService).getView(u.materialId, 40, 40);
                  view.x = 11;
                  view.y = 2;
                  cell.addChild(view);
               }
               catch(e:Error)
               {
               }
               var n:TextField = Art.centered(String(u.quantity), 11, 0xFFFFFF, 62, true, 0x062A48);
               n.y = 37;
               cell.addChild(n);
               cell.buttonMode = true;
               cell.mouseChildren = false;
               cell.name = "bagItem_" + u.materialId;
               cell.addEventListener(MouseEvent.CLICK, this.onUseItem);
            }
            this.field.addChild(cell);
         }
         if(items.length == 0)
         {
            var none:TextField = Art.centered("你还没有可以给精灵使用的道具（完成任务可以得到经验果哦）", 12, 0xDAFAFF, FIELD_W);
            none.y = 150;
            this.field.addChild(none);
         }
         var back:Sprite = Art.button("返回", 56);
         back.x = FIELD_W - 70;
         back.y = 4;
         back.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            showingItems = false;
            drawField();
         });
         this.field.addChild(back);
         if(pages > 1)
         {
            var prev:Sprite = Art.button("上一页", 56);
            prev.x = FIELD_W - 196;
            prev.y = 4;
            prev.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               itemPage--;
               drawField();
            });
            this.field.addChild(prev);
            var next:Sprite = Art.button("下一页", 56);
            next.x = FIELD_W - 133;
            next.y = 4;
            next.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               itemPage++;
               drawField();
            });
            this.field.addChild(next);
         }
      }

      // ───────────── what the buttons do ─────────────

      private function onHeal(e:MouseEvent) : void
      {
         try
         {
            this.svc().healPetBatchFree();
            NewDialog.showSucceedMessage("你的精灵都恢复了体力！");
         }
         catch(err:Error)
         {
         }
      }

      private function onTrain(e:MouseEvent) : void
      {
         NewDialog.showMessage("把精灵放进小屋的精灵锻炼仪里锻炼，可以获得很多经验哦！下线也可以锻炼哦！");
      }

      private function onStore(e:MouseEvent) : void
      {
         if(this.chosen == null)
         {
            return;
         }
         if(this.balls.length <= 1)
         {
            NewDialog.showFailMessage("背包里至少要留一只精灵哦！");
            return;
         }
         var id:int = this.chosen.id;
         var self:BagPanel = this;
         NewDialogWithCallback.showComfirmDialog("把 " + this.chosen.nameAuto + " 放进仓库吗？", function(... rest):void
         {
            try
            {
               self.chosen = null;
               self.svc().sendPet2Storage(id, 0);
            }
            catch(err:Error)
            {
            }
            setTimeout(self.refresh, 800);
         });
      }

      private function onFollow(e:MouseEvent) : void
      {
         if(this.chosen == null)
         {
            return;
         }
         try
         {
            var now:int = this.svc().getCurFollowPetId();
            this.svc().setPetFollow(now == this.chosen.id ? 0 : this.chosen.id);
            NewDialog.showSucceedMessage(now == this.chosen.id ? this.chosen.nameAuto + " 不再跟随你了。" : this.chosen.nameAuto + " 跟着你走啦！");
         }
         catch(err:Error)
         {
         }
         setTimeout(this.refresh, 800);
      }

      private function onRide(e:MouseEvent) : void
      {
         NewDialog.showMessage("这只精灵还不能当坐骑哦！");
      }

      private function onItems(e:MouseEvent) : void
      {
         this.showingItems = true;
         this.itemPage = 0;
         this.drawField();
         NewbieEventDispatcher.getInstance().dispatchEvent(new NewbieEvent("item_info_switch_click", {"type": "item"}));
      }

      private function onUseItem(e:MouseEvent) : void
      {
         var id:int = int(String((e.currentTarget as Sprite).name).split("_")[1]);
         if(this.chosen == null)
         {
            return;
         }
         if(EXP_ITEMS.indexOf(id) == -1)
         {
            NewDialog.showMessage("这个道具不能在这里使用哦！");
            return;
         }
         var petId:int = this.chosen.id;
         var self:BagPanel = this;
         var useIt:Function = function():void
         {
            try
            {
               (ServiceContainer.getService(IItemService) as IItemService).useMaterial(id, 1, [petId]);
            }
            catch(err:Error)
            {
            }
            setTimeout(self.refresh, 800);
         };
         var ask:String = this.confirmText(id);
         if(ask == null)
         {
            useIt();
            return;
         }
         NewDialogWithCallback.showComfirmDialog(ask, function(... rest):void
         {
            useIt();
         });
      }

      /** The question before an item is used (the item-use table's confirm; null: none). */
      private function confirmText(id:int) : String
      {
         var name:String = "";
         var msg:String = "";
         try
         {
            var d:MaterialUseDefine = (ServiceContainer.getService(IMaterialUseService) as IMaterialUseService).getUseDefine(4, id);
            if(d != null)
            {
               name = d.name;
               msg = d.confirmMessage;
            }
         }
         catch(e:Error)
         {
         }
         if(msg == "null")
         {
            return null;
         }
         if(msg == null || msg == "")
         {
            return "你确定要使用1个<font color=\'#FF0000\'><b>" + name + "</b></font>吗？";
         }
         return msg.split("#petname#").join(this.chosen.nameAuto);
      }

      private function onDetail(e:MouseEvent) : void
      {
         if(this.chosen != null)
         {
            try
            {
               this.svc().viewSinglePet(this.chosen.id);
            }
            catch(err:Error)
            {
            }
         }
      }

      private function onFirst(e:MouseEvent) : void
      {
         if(this.chosen == null || this.balls.length < 2)
         {
            return;
         }
         var ids:Array = [this.chosen.id];
         for each(var b:PetBall in this.balls)
         {
            if(b.info.id != this.chosen.id)
            {
               ids.push(b.info.id);
            }
         }
         try
         {
            this.svc().newSequence(ids, 0);
         }
         catch(err:Error)
         {
         }
         setTimeout(this.refresh, 800);
      }
   }
}
