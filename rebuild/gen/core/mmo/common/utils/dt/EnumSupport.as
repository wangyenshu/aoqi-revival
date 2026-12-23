// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   public class EnumSupport
   {
      
      private var specialConstructors:Object;
      
      public var lock:Boolean = true;
      
      public function EnumSupport(param1:Object = null)
      {
         super();
         this.specialConstructors = param1;
      }
      
      public static function initFieldS(param1:Object, param2:Object, param3:String, param4:Object) : *
      {
         var _loc5_:Function = param4 != null ? param4[param3] : null;
         if(_loc5_ != null)
         {
            if(_loc5_.length == 1)
            {
               return _loc5_(param2[param3]);
            }
            if(_loc5_.length == 2)
            {
               return _loc5_(param1,param2[param3]);
            }
            if(_loc5_.length == 3)
            {
               return _loc5_(param1,param2[param3],param3);
            }
            throw new Error("Not support constructor with params length: " + _loc5_.length);
         }
         return param2[param3];
      }
      
      public function check() : void
      {
         if(this.lock)
         {
            throw new Error("Can\'t not construct outer.");
         }
      }
      
      public function initField(param1:Object, param2:Object, param3:String) : *
      {
         return initFieldS(param1,param2,param3,this.specialConstructors);
      }
   }
}

