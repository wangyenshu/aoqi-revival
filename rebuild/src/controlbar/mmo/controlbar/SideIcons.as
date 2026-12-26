// REBUILT: the two icons the 2014 picture shows beside the bar's: the book at the top right and
// the star hanging at the right (奥奇指引, the guide service: IAoqiGuideService.showMainPanel; its
// 2014 panel aoqiguide/aoqiguidepanel_res.swf of January 2014 has the same star).
//
// The book is the quest icon: the first icon of the top-right row (IconServiceRightTop puts its first
// icon at the right edge), which the quest service of 2014 added there as "taskpanel" and the
// newbie quests' scripts hide and fly in (taskext/task0, task1: getIconByKey("taskpanel"), the book
// of TaskIconOut). It opens the quest panel (ITaskPanelService: the 2014 奥奇任务, taskpanel/taskpanel2014). The 奥奇周刊
// was an icon of the top-left row (the weekly service's own, "本周热点").
// Left of the book, as videos of the game of 2012–2014 show the row: 王者之路 (IKingRoadService.showKingRoadMap)
// and 精灵图鉴 (IPetCollection.showPetCollectionPanel). Their icon files are lost (the 2014
// kingroad and petcollection files hold none). 王者之路's picture is cut from a video of the game of
// 28 September 2014 (aoqi.100bt.com/shipin/194757.html, its HUD at 27 s: the dark horned warrior
// right of 竞技场, art/kingroad2014.png); 精灵图鉴's is drawn (it was an icon of the top left in
// 2012 and January 2013, always under the videos' watermark). Their names are in the row's yellow
// letters with a dark brown edge. The row puts the highest priority at the right: 任务, then
// 王者之路, then 精灵图鉴, then the others.
package mmo.controlbar
{
   import flash.display.Bitmap;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.kingroad.IKingRoadService;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.task.ITaskPanelService;

   public class SideIcons extends Sprite
   {
      /** Where IconServiceRightTop puts the book, its first icon (RIGHT_TOP_EDGE 955 − QUEST_W,
       *  STAGE_GAP_HEIGHT 12), and its width: the book of the 2014 picture (Hud2014.BOOK). */
      private static const QUEST_W:int = 68;
      private static const QUEST_X:int = 955 - QUEST_W;
      private static const QUEST_Y:int = 12;

      /** The quest book's priority in the row: the highest, so that it stays at the right edge. */
      private static const PRIORITY_QUEST:int = 1000;

      public function SideIcons()
      {
         super();
         this.mouseEnabled = false; // the pictures do not take clicks (a Sprite would over their whole box): only the buttons do, the rest goes to the scene
         addQuestIcon();
         addRowIcon("kingroad", "王者之路", PRIORITY_QUEST - 1, drawKingRoad, function():void
         {
            Calls.svc(IKingRoadService, function(k:IKingRoadService):void
            {
               k.showKingRoadMap();
            }, "王者之路");
         });
         addRowIcon("petcollection", "精灵图鉴", PRIORITY_QUEST - 2, drawPetBook, function():void
         {
            Calls.svc(IPetCollection, function(c:IPetCollection):void
            {
               c.showPetCollectionPanel();
            }, "精灵图鉴");
         });
         addChild(Hud2014.part(Hud2014.STAR));
         addChild(new HudButton(new Rectangle(903, 322, 54, 54), function():void
         {
            Calls.svc(IAoqiGuideService, function(s:IAoqiGuideService):void
            {
               s.showMainPanel();
            }, "奥奇指引");
         }, "奥奇指引"));
         Hud2014.clickThrough(this);
      }

      [Embed(source="/art/kingroad2014.png")]
      private static const KingRoad2014:Class;

      /** An icon of the top-right row: a picture with its name under it. */
      private function addRowIcon(key:String, label:String, priority:int, draw:Function, click:Function) : void
      {
         var icon:Sprite = new Sprite();
         var art:Sprite = new Sprite();
         art.mouseEnabled = false;
         draw(art);
         art.filters = [new DropShadowFilter(2, 90, 0x000000, 0.35, 3, 3)];
         icon.addChild(art);
         var name:TextField = new TextField();
         name.selectable = false;
         name.mouseEnabled = false;
         name.width = 60;
         name.height = 18;
         name.x = -4;
         name.y = 41;
         name.defaultTextFormat = new TextFormat("SimSun,宋体,Microsoft YaHei,sans-serif", 12, 0xFFE24A, true, null, null, null, null, TextFormatAlign.CENTER);
         name.text = label;
         name.filters = [new GlowFilter(0x4A1A00, 1, 3, 3, 10)];
         icon.addChild(name);
         icon.buttonMode = true;
         icon.mouseChildren = false;
         icon.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            art.filters = [new GlowFilter(0xFFF6B0, 0.9, 8, 8, 2), new DropShadowFilter(2, 90, 0x000000, 0.35, 3, 3)];
         });
         icon.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            art.filters = [new DropShadowFilter(2, 90, 0x000000, 0.35, 3, 3)];
         });
         icon.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            click();
         });
         try
         {
            var row:IIconService = ServiceContainer.getService("IconServiceRightTop") as IIconService;
            if(row != null && row.getIconByKey(key) == null)
            {
               row.insert(key, icon, priority, label);
            }
         }
         catch(e:Error)
         {
            Calls.log(label + ": " + e.message);
         }
      }

      /** 王者之路: its 2014 picture (art/kingroad2014.png). */
      private static function drawKingRoad(into:Sprite) : void
      {
         var b:Bitmap = new KingRoad2014() as Bitmap;
         b.smoothing = true;
         b.x = 1;
         b.y = 0;
         into.addChild(b);
      }

      /** 精灵图鉴: an open book with a blue cover and a white edge, a paw on its pages. */
      private static function drawPetBook(into:Sprite) : void
      {
         var g:Graphics = into.graphics;
         var m:Matrix = new Matrix();
         // the white edge, then the cover
         g.lineStyle(5, 0xFFFFFF);
         g.moveTo(3, 13);
         g.curveTo(15, 6, 27, 13);
         g.curveTo(39, 6, 51, 13);
         g.lineTo(51, 40);
         g.curveTo(39, 34, 27, 41);
         g.curveTo(15, 34, 3, 40);
         g.lineTo(3, 13);
         m.createGradientBox(48, 36, Math.PI / 2, 3, 6);
         g.lineStyle(2, 0x173E8C);
         g.beginGradientFill(GradientType.LINEAR, [0x5FB6FF, 0x2466D8], [1, 1], [0, 255], m);
         g.moveTo(3, 13);
         g.curveTo(15, 6, 27, 13);
         g.curveTo(39, 6, 51, 13);
         g.lineTo(51, 40);
         g.curveTo(39, 34, 27, 41);
         g.curveTo(15, 34, 3, 40);
         g.lineTo(3, 13);
         g.endFill();
         // the pages
         g.lineStyle(1, 0xC8B27A);
         g.beginFill(0xFFFCEB);
         g.moveTo(6, 13);
         g.curveTo(16, 8, 26, 13);
         g.lineTo(26, 37);
         g.curveTo(16, 32, 6, 37);
         g.lineTo(6, 13);
         g.endFill();
         g.beginFill(0xFFFCEB);
         g.moveTo(28, 13);
         g.curveTo(38, 8, 48, 13);
         g.lineTo(48, 37);
         g.curveTo(38, 32, 28, 37);
         g.lineTo(28, 13);
         g.endFill();
         g.lineStyle(1.5, 0xD2BF8E);
         for(var i:int = 0; i < 4; i++)
         {
            g.moveTo(10, 18 + i * 5);
            g.lineTo(22, 16 + i * 5);
         }
         g.lineStyle();
         g.beginFill(0xFF7A1A);
         g.drawEllipse(33, 23, 10, 8);
         g.drawCircle(33, 20, 2.2);
         g.drawCircle(37, 17.5, 2.2);
         g.drawCircle(41, 17.5, 2.2);
         g.drawCircle(44, 20, 2.2);
         g.endFill();
         // a gold clasp on the spine
         g.beginFill(0xFFD23A);
         g.lineStyle(1, 0x9A6A00);
         g.drawRoundRect(24, 36, 6, 6, 3, 3);
         g.endFill();
      }

      private function addQuestIcon() : void
      {
         // The book, drawn where the 2014 picture has it: the row's first icon (68 wide), which
         // the row puts at QUEST_X, QUEST_Y (IconServiceConfig.RIGHT_TOP_EDGE − 68,
         // STAGE_GAP_HEIGHT); its picture and button are placed inside it so that they come out
         // at their places of the picture.
         var icon:Sprite = new Sprite();
         icon.mouseEnabled = false;
         var book:Bitmap = Hud2014.part(Hud2014.BOOK);
         book.x -= QUEST_X;
         book.y -= QUEST_Y;
         var art:Sprite = new Sprite();
         art.mouseEnabled = false;
         art.mouseChildren = false;
         art.addChild(book);
         icon.addChild(art);
         icon.addChild(new HudButton(new Rectangle(892, 15, 58, 53), function():void
         {
            Calls.svc(ITaskPanelService, function(s:ITaskPanelService):void
            {
               s.showPanel();
            }, "任务");
         }, "任务").shift(-QUEST_X, -QUEST_Y));
         icon.x = QUEST_X;
         icon.y = QUEST_Y;
         try
         {
            var row:IIconService = ServiceContainer.getService("IconServiceRightTop") as IIconService;
            if(row != null)
            {
               // (a second control bar finds it there: it is not drawn twice)
               if(row.getIconByKey("taskpanel") == null)
               {
                  row.insert("taskpanel", icon, PRIORITY_QUEST, "任务", 0, QUEST_W);
               }
               return;
            }
         }
         catch(e:Error)
         {
         }
         addChild(icon);
      }
   }
}
