// REBUILT: a panel of the 2014 activity HUD (commonhud/hudres/<key>/<key>_panel.swf or extpanel<n>.swf),
// shown as the 2014 panels were, with their buttons' conventions (see CommonHud).
package mmo.commonhudv2
{
   import mmo.play.dialog.InteractDialogBase;

   public class HudPanel extends InteractDialogBase
   {
      private var _hud:CommonHud;

      private var _key:String;

      public function HudPanel(hud:CommonHud, key:String, file:String, cls:String)
      {
         super("commonhud/hudres/" + key + "/" + file, cls, true);
         this._hud = hud;
         this._key = key;
         this.needAutoAddExtClick = true;
      }

      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         var self:HudPanel = this;
         this.clickHelepr.regRegexFunc("btnPanel_[A-Za-z0-9]+_[0-9]+", function(name:String):void
         {
            var parts:Array = name.split("_");
            self._hud.showExtPanel(parts[1], int(parts[2]));
         });
         this.clickHelepr.regRegexFunc("btnHud_[A-Za-z0-9]+", function(name:String):void
         {
            self.removeFromStage();
            self._hud.showHudPanel(name.split("_")[1]);
         });
      }
   }
}
