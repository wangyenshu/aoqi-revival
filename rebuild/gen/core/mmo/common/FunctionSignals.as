// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class FunctionSignals
   {
      
      private var _functionMap:Object;
      
      public function FunctionSignals()
      {
         super();
         this._functionMap = {};
      }
      
      public function add(param1:String, param2:Function) : void
      {
         if(this._functionMap.hasOwnProperty(param1))
         {
            throw new Error("已经有这个key了" + param1);
         }
         this._functionMap[param1] = param2;
      }
      
      public function getListener(param1:String) : Function
      {
         return this._functionMap[param1];
      }
      
      public function dispatch(param1:String, param2:Array = null) : void
      {
         var _loc3_:Function = this._functionMap[param1];
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.apply(null,param2);
      }
      
      public function removeAllKey() : void
      {
         var _loc1_:String = null;
         for(_loc1_ in this._functionMap)
         {
            this._functionMap[_loc1_] = null;
         }
      }
   }
}

