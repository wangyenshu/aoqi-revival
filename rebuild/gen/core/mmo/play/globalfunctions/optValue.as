// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.globalfunctions
{
   public function optValue(param1:Object, param2:*, param3:*) : *
   {
      var _loc4_:* = undefined;
      var _loc5_:Array = null;
      var _loc6_:int = 0;
      if(param1 == null)
      {
         return param3;
      }
      if(param2 is String)
      {
         return param1.hasOwnProperty(param2) && param1[param2] != null ? param1[param2] : param3;
      }
      if(param2 is Array)
      {
         _loc4_ = param1;
         _loc5_ = param2;
         _loc6_ = 0;
         while(_loc6_ < _loc5_.length)
         {
            if(!(Boolean(_loc4_.hasOwnProperty(_loc5_[_loc6_])) && _loc4_[_loc5_[_loc6_]] != null))
            {
               return param3;
            }
            _loc4_ = _loc4_[_loc5_[_loc6_]];
            _loc6_++;
         }
         return _loc4_;
      }
      throw new Error("key only support String or Array.");
   }
}

