// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.friendshipcollection
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserFriendshipCollection extends UserMaterial
   {
      
      private var _id:int;
      
      private var _defineId:int;
      
      private var _senderNickName:String;
      
      private var _gainTime:Number;
      
      public function UserFriendshipCollection(param1:int, param2:int, param3:String, param4:Number, param5:Material, param6:int)
      {
         this._id = param1;
         this._defineId = param2;
         this._senderNickName = param3;
         this._gainTime = param4;
         super(param5,param6,1,0);
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get defineId() : int
      {
         return this._defineId;
      }
      
      public function get senderNickName() : String
      {
         return this._senderNickName;
      }
      
      public function get gainTime() : Number
      {
         return this._gainTime;
      }
   }
}

