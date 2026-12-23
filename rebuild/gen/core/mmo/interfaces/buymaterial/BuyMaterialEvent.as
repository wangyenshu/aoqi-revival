// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buymaterial
{
   import flash.events.Event;
   import mmo.interfaces.material.ResultConst;
   
   public class BuyMaterialEvent extends Event
   {
      
      public static const BuyMaterialResult:String = "buy_material_result";
      
      public static const NotEnoughMoney:String = "notenoughmoney";
      
      public static const ReachMaxAllowBuyCount:String = "ReachMaxAllowBuyCount";
      
      private var _params:Object;
      
      public function BuyMaterialEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : String
      {
         if(this.result == ResultConst.SUCCESS.resultId)
         {
            return this._params.res;
         }
         return ResultConst.getResultConstById(this._params.r).desc;
      }
      
      public function get result() : int
      {
         return this._params.r;
      }
      
      public function isSucceed() : Boolean
      {
         return this.result == ResultConst.SUCCESS.resultId;
      }
   }
}

