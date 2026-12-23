// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.nicknamecard
{
   public class NickNameCard
   {
      
      private var _nickNameCardId:int;
      
      private var _name:String;
      
      public function NickNameCard(param1:int, param2:String = null)
      {
         super();
         this._nickNameCardId = param1;
         this._name = param2;
      }
      
      public function get nickNameCardId() : int
      {
         return this._nickNameCardId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function set name(param1:String) : void
      {
         this._name = param1;
      }
   }
}

