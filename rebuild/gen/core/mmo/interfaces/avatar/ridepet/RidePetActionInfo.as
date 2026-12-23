// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar.ridepet
{
   public class RidePetActionInfo
   {
      
      private var _actionName:String;
      
      private var _resourceKey:String;
      
      private var _flipH:Boolean = false;
      
      public function RidePetActionInfo()
      {
         super();
      }
      
      public static function create(param1:String, param2:String, param3:Boolean = false) : RidePetActionInfo
      {
         var _loc4_:RidePetActionInfo = new RidePetActionInfo();
         _loc4_._actionName = param1;
         _loc4_._resourceKey = param2;
         _loc4_._flipH = param3;
         return _loc4_;
      }
      
      public function get actionName() : String
      {
         return this._actionName;
      }
      
      public function get resourceKey() : String
      {
         return this._resourceKey;
      }
      
      public function get flipH() : Boolean
      {
         return this._flipH;
      }
   }
}

