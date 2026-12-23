// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm
{
   public class FarmInfo
   {
      
      private var _owner:String;
      
      private var _nickName:String;
      
      private var _roomName:String;
      
      public function FarmInfo(param1:String, param2:String)
      {
         super();
         this._owner = param1;
         this._nickName = param2;
      }
      
      public function get owner() : String
      {
         return this._owner;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get roomName() : String
      {
         return this._roomName;
      }
      
      public function set roomName(param1:String) : void
      {
         this._roomName = param1;
      }
      
      public function clone() : FarmInfo
      {
         var _loc1_:FarmInfo = new FarmInfo(this._owner,this._nickName);
         _loc1_.roomName = this._roomName;
         return _loc1_;
      }
   }
}

