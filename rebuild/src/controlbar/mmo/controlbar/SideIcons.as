// REBUILT: the two icons the 2014 picture shows beside the bar's: the book at the top right and
// the star hanging at the right (奥奇指引, the guide service: IAoqiGuideService.showMainPanel; its
// 2014 panel aoqiguide/aoqiguidepanel_res.swf of January 2014 has the same star).
//
// The book is the quest icon: the first icon of the top-right row (IconServiceRightTop puts its first
// icon at the right edge), which the quest service of 2014 added there as "taskpanel" and the
// newbie quests' scripts hide and fly in (taskext/task0, task1: getIconByKey("taskpanel"), the book
// of TaskIconOut). It opens the quest panel (ITaskPanelService, taskpanel/taskpanel). The 奥奇周刊
// was an icon of the top-left row (the weekly service's own, "本周热点").
package mmo.controlbar
{
   import flash.display.Bitmap;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.task.ITaskPanelService;

   public class SideIcons extends Sprite
   {
      /** Where IconServiceRightTop puts its first icon (960 − ICON_WIDTH 52 − STAGE_GAP_WIDTH 7, STAGE_GAP_HEIGHT 2). */
      private static const ICON_X:int = 901;
      private static const ICON_Y:int = 2;

      public function SideIcons()
      {
         super();
         this.mouseEnabled = false; // the pictures do not take clicks (a Sprite would over their whole box): only the buttons do, the rest goes to the scene
         addQuestIcon();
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

      private function addQuestIcon() : void
      {
         // The book, drawn where the 2014 picture has it, in an icon placed at the row's first place.
         var icon:Sprite = new Sprite();
         icon.mouseEnabled = false;
         var book:Bitmap = Hud2014.part(Hud2014.BOOK);
         book.x = Hud2014.BOOK.x - ICON_X;
         book.y = Hud2014.BOOK.y - ICON_Y;
         var art:Sprite = new Sprite();
         art.mouseEnabled = false;
         art.mouseChildren = false;
         art.addChild(book);
         icon.addChild(art);
         icon.addChild(new HudButton(new Rectangle(892 - ICON_X, 15 - ICON_Y, 58, 53), function():void
         {
            Calls.svc(ITaskPanelService, function(s:ITaskPanelService):void
            {
               s.showPanel();
            }, "任务");
         }, "任务"));
         icon.x = ICON_X;
         icon.y = ICON_Y;
         try
         {
            var row:IIconService = ServiceContainer.getService("IconServiceRightTop") as IIconService;
            if(row != null && row.getIconByKey("taskpanel") == null)
            {
               row.insert("taskpanel", icon, 0, "任务");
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
