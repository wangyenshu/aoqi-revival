// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.nicknamecard
{
   import flash.events.Event;
   
   public class NickNameCardEvent extends Event
   {
      
      public static const ON_NICK_NAME_CARD_CHANGE:String = "OnNickNameCardChangeEvent";
      
      public static const ON_NICK_NAME_CARD_SET_NAME:String = "OnNickNameCardSetNameEvent";
      
      public static const ON_REMOVE_CARD_FROM_PLAYER:String = "OnRemoveCardFromPlayer";
      
      public static const ON_ADD_CARD_TO_PLAYER:String = "OnAddCardToPlayer";
      
      private var _params:Object;
      
      public function NickNameCardEvent(param1:String, param2:Object = null)
      {
         super(param1,false,false);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

