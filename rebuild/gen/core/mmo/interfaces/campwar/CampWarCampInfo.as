// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.campwar
{
   public class CampWarCampInfo
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _score:int;
      
      private var _memberCount:int;
      
      public function CampWarCampInfo()
      {
         super();
      }
      
      public static function parseServiceResponse(param1:Object) : CampWarCampInfo
      {
         var _loc2_:CampWarCampInfo = new CampWarCampInfo();
         _loc2_._id = int(param1.ti);
         _loc2_._name = String(param1.tn);
         _loc2_._score = int(param1.s);
         _loc2_._memberCount = int(param1.mc);
         return _loc2_;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get score() : int
      {
         return this._score;
      }
      
      public function get memberCount() : int
      {
         return this._memberCount;
      }
   }
}

