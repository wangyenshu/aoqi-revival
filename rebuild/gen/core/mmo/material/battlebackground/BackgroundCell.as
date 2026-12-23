// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebackground
{
   import mmo.common.utils.dt.redisrank.render.NormalCellRenderer;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.battlebackground.BattleBackground;
   import mmo.interfaces.material.battlebackground.IBattleBackgroundService;
   
   internal class BackgroundCell extends NormalCellRenderer
   {
      
      private var _svc:IBattleBackgroundService = ServiceContainer.getService(IBattleBackgroundService);
      
      public function BackgroundCell(param1:*)
      {
         super(param1);
      }
      
      public function get bgObj() : BattleBackground
      {
         return _data as BattleBackground;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["mcCheckbox"] = function():void
         {
            _svc.setChooseGround(bgObj.id);
         };
         map["btnGet"] = function():void
         {
            _svc.goGet(bgObj.id);
         };
      }
      
      override protected function setWhenDataNotEmpty() : void
      {
         super.setWhenDataNotEmpty();
         var _loc1_:BattleBackgroundCreator = new BattleBackgroundCreator(BattleBackgroundCreator.WIDE_POSTER);
         _loc1_.setView(_setResPacker.getChild("spContainer"),this.bgObj.id);
         _setResPacker.setVisible("btnGet",!this._svc.hasObtained(this.bgObj.id));
         _setResPacker.setVisible("mcCheckbox",this._svc.hasObtained(this.bgObj.id));
         _setResPacker.setFrame("mcCheckbox",this._svc.isBgChoose(this.bgObj.id) ? 1 : 2);
         _setResPacker.setButtonMode("mcCheckbox",true);
         _setResPacker.setMouseState("mcCheckbox",true);
         TipsManager.getInstance().addBattleBackgroundTips(_setResPacker.getChild("spContainer"),this.bgObj.id);
      }
   }
}

