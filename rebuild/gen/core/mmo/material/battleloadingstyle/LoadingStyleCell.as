// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battleloadingstyle
{
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.dt.redisrank.render.NormalCellRenderer;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.battleloadingstyle.BattleLoadingStyle;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.play.dialog.InteractUtil;
   
   internal class LoadingStyleCell extends NormalCellRenderer
   {
      
      private static const DEFAULT_STYLE:int = 1;
      
      private var _svc:IBattleLoadingStyleService = ServiceContainer.getService(IBattleLoadingStyleService);
      
      public function LoadingStyleCell(param1:*)
      {
         super(param1);
      }
      
      private function get asStyle() : BattleLoadingStyle
      {
         return _data as BattleLoadingStyle;
      }
      
      private function get hasObtained() : Boolean
      {
         if(this.asStyle.id == DEFAULT_STYLE)
         {
            return true;
         }
         return Boolean(this._svc.getMyMaterialById(this.asStyle.id)) && this._svc.getMyMaterialById(this.asStyle.id).quantity > 0;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["mcCheckbox"] = function():void
         {
            _svc.setChooseStyle(asStyle.id);
         };
         map["btnGet"] = function():void
         {
            if(asStyle.isOnline)
            {
               ActUtil.closeAll();
               InteractUtil.handleAoqiNormalStr(asStyle.linkObtain);
            }
         };
      }
      
      override protected function setWhenDataNotEmpty() : void
      {
         super.setWhenDataNotEmpty();
         var _loc1_:BattleLoadingStyleCreator = new BattleLoadingStyleCreator(true);
         _loc1_.setView(_setResPacker.getChild("spContainer"),this.asStyle.id);
         _setResPacker.setVisible("btnGet",!this.hasObtained && Boolean(this.asStyle.isOnline));
         _setResPacker.setVisible("mcCheckbox",this.hasObtained);
         _setResPacker.setFrame("mcCheckbox",this._svc.isStyleChosen(this.asStyle.id) ? 1 : 2);
         _setResPacker.setButtonMode("mcCheckbox",true);
         _setResPacker.setMouseState("mcCheckbox",true);
         TipsManager.getInstance().addBattleLoadingStyleTips(_setResPacker.getChild("spContainer"),this.asStyle.id);
      }
   }
}

