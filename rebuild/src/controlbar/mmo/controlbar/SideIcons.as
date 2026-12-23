// REBUILT: the two icons the 2014 picture shows beside the bar's: the book at the top right
// (奥奇周刊, the weekly service: IWeeklyService.showLastestWeekly) and the star hanging at the
// right (奥奇指引, the guide service: IAoqiGuideService.showMainPanel; its 2014 panel
// aoqiguide/aoqiguidepanel_res.swf of January 2014 has the same star). Which service each opened
// is RECONSTRUCTED from what they show; both services add an icon of their own in the live game
// (addIcon), which the 2014 picture does not have, so those are not asked for.
package mmo.controlbar
{
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.weekly.IWeeklyService;

   public class SideIcons extends Sprite
   {
      public function SideIcons()
      {
         super();
         this.mouseEnabled = false; // the pictures do not take clicks (a Sprite would over their whole box): only the buttons do, the rest goes to the scene
         addChild(Hud2014.part(Hud2014.BOOK));
         addChild(new HudButton(new Rectangle(892, 15, 58, 53), function():void
         {
            Calls.svc(IWeeklyService, function(s:IWeeklyService):void
            {
               s.showLastestWeekly();
            }, "奥奇周刊");
         }, "奥奇周刊"));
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
   }
}
