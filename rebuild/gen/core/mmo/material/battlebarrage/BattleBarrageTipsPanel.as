// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebarrage
{
   import mmo.common.dialog.common.CommonDialogBase;
   import mmo.play.dialog.InteractUtil;
   
   internal class BattleBarrageTipsPanel extends CommonDialogBase
   {
      
      private static const URL:String = "material/battlebarrage_res";
      
      private static const CLS:String = "mmo.material.battlebarrage.TipsPanel";
      
      internal static const NO_HAS:int = 1;
      
      internal static const CONFIRM:int = 2;
      
      private var _frame:int;
      
      private var _confirmCall:Function;
      
      private var _updateCall:Function;
      
      private var _cancelCall:Function;
      
      public function BattleBarrageTipsPanel()
      {
         super(URL,CLS);
      }
      
      internal static function showTip(param1:int, param2:Function = null, param3:Function = null, param4:Function = null) : BattleBarrageTipsPanel
      {
         var _loc5_:BattleBarrageTipsPanel = new BattleBarrageTipsPanel();
         _loc5_._frame = param1;
         _loc5_._confirmCall = param2;
         _loc5_._cancelCall = param4;
         _loc5_._updateCall = param3;
         _loc5_.show();
         return _loc5_;
      }
      
      override protected function initComponents() : void
      {
         res.gotoAndStop(this._frame);
         InteractUtil.applyCallback(this._updateCall,[res]);
         this.regClickFunc("btnConfirm",this.onConfirm);
         this.regClickFunc("btnCancel",this.onCancel);
      }
      
      private function onConfirm() : void
      {
         close();
         InteractUtil.applyCallback(this._confirmCall);
      }
      
      private function onCancel() : void
      {
         close();
         InteractUtil.applyCallback(this._cancelCall);
      }
   }
}

