// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.materialcount
{
   import flash.events.Event;
   
   public class MaterialCountEvent extends Event
   {
      
      public static const MATERIAL_COUNT_SWITCH_RESULT:String = "material_count_switch_result";
      
      public static const MATERIAL_COUNT_CHANGE:String = "material_count_change";
      
      private var _params:Object;
      
      public function MaterialCountEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function get openSwitchCount() : Array
      {
         return this.getObjArr(this._params.o);
      }
      
      public function get closeSwitchCount() : Array
      {
         return this.getObjArr(this._params.c);
      }
      
      private function getObjArr(param1:String) : Array
      {
         var _loc2_:Array = null;
         var _loc4_:int = 0;
         var _loc3_:Array = [];
         if(param1 != null && param1 != "")
         {
            _loc2_ = param1.split(",");
            for each(_loc4_ in _loc2_)
            {
               _loc3_.push(_loc4_);
            }
         }
         return _loc3_;
      }
   }
}

