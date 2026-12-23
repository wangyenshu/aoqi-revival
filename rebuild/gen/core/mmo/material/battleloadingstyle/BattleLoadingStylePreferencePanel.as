// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battleloadingstyle
{
   import flash.events.Event;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.play.globalfunctions.forSvc;
   
   internal class BattleLoadingStylePreferencePanel extends AQPanel
   {
      
      private static const ALL_PREFERENCE:Array = [0,1];
      
      private var _blsSvc:IBattleLoadingStyleService = forSvc(IBattleLoadingStyleService);
      
      public function BattleLoadingStylePreferencePanel()
      {
         super("material/battleloadingstyle_res","mmo.material.battleloadingstyle.PreferenceSelecting");
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         bind(CommonEventDispatcher.instance,"battleloadingstyle_preference_update",function(param1:Event):void
         {
            updateSelecting();
         });
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["~I~mcCheck"] = function(param1:int):void
         {
            _blsSvc.setDisplayPreference(param1);
         };
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.updateSelecting();
      }
      
      private function updateSelecting() : void
      {
         ALL_PREFERENCE.forEach(function(param1:int, ... rest):void
         {
            var _loc3_:String = "mcCheck_" + param1;
            setFrame(_loc3_,_blsSvc.getDisplayPreference() == param1 ? 1 : 2);
            setMouseState(_loc3_,true,false);
            setButtonMode(_loc3_,true);
         });
      }
   }
}

