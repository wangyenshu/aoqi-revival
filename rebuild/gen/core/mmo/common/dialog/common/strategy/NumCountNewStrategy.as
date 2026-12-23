// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import mmo.common.dialog.common.strategy.info.NumCountNewStrategy_Params;
   import mmo.play.dialog.InteractUtil;
   
   public class NumCountNewStrategy extends NumCountStrategy
   {
      
      private var _params:NumCountNewStrategy_Params;
      
      public function NumCountNewStrategy(param1:NumCountNewStrategy_Params)
      {
         super(this.update);
         this._params = param1;
      }
      
      override public function init(param1:*) : void
      {
         super.initNumCount(this._params.maxValue,this._params.minValue,this._params.value,this._params.margin);
         super.init(param1);
      }
      
      private function update(param1:int) : void
      {
         InteractUtil.applyCallback(this._params.updateFunc,[param1]);
      }
   }
}

