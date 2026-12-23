// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.campwar
{
   public class CampWarSingleInfo
   {
      
      private var _campId:int = -1;
      
      private var _score:int = 0;
      
      public function CampWarSingleInfo()
      {
         super();
      }
      
      public static function parseServerResponse(param1:Object) : CampWarSingleInfo
      {
         var _loc2_:CampWarSingleInfo = new CampWarSingleInfo();
         _loc2_._campId = int(param1.t);
         _loc2_._score = int(param1.s);
         return _loc2_;
      }
      
      public function get campId() : int
      {
         return this._campId;
      }
      
      public function get score() : int
      {
         return this._score;
      }
   }
}

