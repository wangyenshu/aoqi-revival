// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.nicknamecard
{
   public class UserNickNameCard
   {
      
      private var _userCardId:int;
      
      private var _card:NickNameCard;
      
      private var _isUse:Boolean;
      
      public function UserNickNameCard(param1:int, param2:NickNameCard, param3:Boolean = false)
      {
         super();
         this._userCardId = param1;
         this._card = param2;
         this._isUse = param3;
      }
      
      public function get userCardId() : int
      {
         return this._userCardId;
      }
      
      public function get card() : NickNameCard
      {
         return this._card;
      }
      
      public function get isUse() : Boolean
      {
         return this._isUse;
      }
      
      public function set isUse(param1:Boolean) : void
      {
         this._isUse = param1;
      }
   }
}

