// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.specialcommondata
{
   import mmo.interfaces.material.MaterialCommonData;
   
   public class StarGodCommonData extends MaterialCommonData
   {
      
      private var _level:int;
      
      public function StarGodCommonData(param1:*, param2:int = -1, param3:int = -1, param4:int = -1)
      {
         var _loc5_:Array = null;
         super(param1,param2,computeNum(param1,param4));
         if(param1 is int)
         {
            this._level = param3;
         }
         else if(param1 is String)
         {
            _loc5_ = String(param1).split(":");
            this._level = parseInt(_loc5_[2]);
         }
      }
      
      private static function computeNum(param1:*, param2:int = -1) : int
      {
         var _loc3_:Array = null;
         if(param1 is String)
         {
            _loc3_ = String(param1).split(":");
            return parseInt(_loc3_[3]);
         }
         return param2;
      }
      
      public function get level() : int
      {
         return this._level;
      }
   }
}

