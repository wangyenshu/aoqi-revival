// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddy
{
   public class BlockBuddy
   {
      
      private var _userName:String;
      
      private var _nickName:String;
      
      public function BlockBuddy()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : BlockBuddy
      {
         var _loc2_:BlockBuddy = new BlockBuddy();
         var _loc3_:String = String(param1);
         var _loc4_:int = _loc3_.indexOf("|");
         _loc2_._userName = _loc3_.substr(0,_loc4_);
         _loc2_._nickName = _loc3_.substr(_loc4_ + 1);
         return _loc2_;
      }
      
      public function get userName() : String
      {
         return this._userName;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
   }
}

