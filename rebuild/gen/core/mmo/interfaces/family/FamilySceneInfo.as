// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   public class FamilySceneInfo
   {
      
      private var _familyId:int;
      
      private var _familyName:String;
      
      private var _familyLv:int;
      
      private var _roomName:String;
      
      public function FamilySceneInfo(param1:int, param2:String, param3:int)
      {
         super();
         this._familyId = param1;
         this._familyName = param2;
         this._familyLv = param3;
      }
      
      public function get familyId() : int
      {
         return this._familyId;
      }
      
      public function get familyName() : String
      {
         return this._familyName;
      }
      
      public function get familyLv() : int
      {
         return this._familyLv;
      }
      
      public function get roomName() : String
      {
         return this._roomName;
      }
      
      public function set roomName(param1:String) : void
      {
         this._roomName = param1;
      }
      
      public function clone() : FamilySceneInfo
      {
         var _loc1_:FamilySceneInfo = new FamilySceneInfo(this._familyId,this._familyName,this._familyLv);
         _loc1_.roomName = this._roomName;
         return _loc1_;
      }
   }
}

