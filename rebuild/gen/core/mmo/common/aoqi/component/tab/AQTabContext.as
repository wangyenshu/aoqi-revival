// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   public class AQTabContext
   {
      
      protected var _funcMaps:Vector.<Object> = new Vector.<Object>();
      
      private var _parent:AQTabContext = null;
      
      public function AQTabContext()
      {
         super();
      }
      
      public static function newInstance(... rest) : AQTabContext
      {
         var _loc2_:AQTabContext = new AQTabContext();
         _loc2_._funcMaps = Vector.<Object>(rest);
         return _loc2_;
      }
      
      public function exists(param1:String) : Boolean
      {
         return this.searchFunc(param1,false) != null;
      }
      
      public function paramsLen(param1:String) : int
      {
         return this.searchFunc(param1,true).length;
      }
      
      public function call(param1:String, ... rest) : *
      {
         return this.apply(param1,rest);
      }
      
      public function apply(param1:String, param2:Array, param3:* = null) : *
      {
         return this.searchFunc(param1,true).apply(param3,param2);
      }
      
      private function searchFunc(param1:String, param2:Boolean) : Function
      {
         var _loc3_:int = 0;
         while(_loc3_ < this._funcMaps.length)
         {
            if(this._funcMaps[_loc3_].hasOwnProperty(param1))
            {
               return this._funcMaps[_loc3_][param1];
            }
            _loc3_++;
         }
         if(this._parent != null)
         {
            return this._parent.searchFunc(param1,param2);
         }
         if(param2)
         {
            throw new Error("Can not find func, name: " + param1);
         }
         return null;
      }
   }
}

