// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebarrage
{
   import flash.display.InteractiveObject;
   import mmo.common.dialog.common.CommonDialogBase;
   
   internal class BattleBarrageSettingPanel extends CommonDialogBase
   {
      
      private static const URL:String = "material/battlebarrage_res";
      
      private static const CLS:String = "mmo.material.battlebarrage.SettingPanel";
      
      private static const OPTIONS:Array = [[true,false],[1,2],[true,false]];
      
      private var _svc:BattleBarrageService;
      
      public function BattleBarrageSettingPanel(param1:BattleBarrageService)
      {
         super(URL,CLS);
         this._svc = param1;
      }
      
      override protected function initComponents() : void
      {
         this.regClickFuncWithTarget("btnChoose",this.onChoose);
         this.updatePanel();
      }
      
      private function onChoose(param1:InteractiveObject) : void
      {
         var _loc2_:int = int(param1.parent.name.split("_")[1]);
         var _loc3_:int = int(param1.parent.parent.name.split("_")[1]);
         this.setProp(_loc3_,_loc2_);
         this.updatePanel();
      }
      
      private function updatePanel() : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc1_:Array = [this._svc.isWatchMe,this._svc.playSpeed,this._svc.isOpenCV];
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = OPTIONS[_loc2_];
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               this.res["mcProp_" + _loc2_]["mcSelect_" + _loc4_].gotoAndStop(_loc3_[_loc4_] == _loc1_[_loc2_] ? 1 : 2);
               _loc4_++;
            }
            _loc2_++;
         }
      }
      
      private function setProp(param1:int, param2:int) : void
      {
         switch(param1)
         {
            case 0:
               this.setIsWatchMe(param2);
               break;
            case 1:
               this.setPlaySpeed(param2);
               break;
            case 2:
               this.setIsOpenCV(param2);
         }
      }
      
      private function setIsWatchMe(param1:int) : void
      {
         this._svc.isWatchMe = OPTIONS[0][param1];
      }
      
      private function setPlaySpeed(param1:int) : void
      {
         this._svc.playSpeed = OPTIONS[1][param1];
      }
      
      private function setIsOpenCV(param1:int) : void
      {
         this._svc.isOpenCV = OPTIONS[2][param1];
      }
   }
}

