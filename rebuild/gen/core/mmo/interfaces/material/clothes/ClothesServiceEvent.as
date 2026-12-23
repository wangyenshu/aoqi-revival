// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import flash.events.Event;
   
   public final class ClothesServiceEvent extends Event
   {
      
      public static const USER_CLOHES_UPDATED:String = "onUserClothesUpdated";
      
      public static const GET_BATCH_MY_WEARING_CLOTHES:String = "getBatchMyWearingClothes";
      
      public static const UPDATE_CURRENT_CUSTOMIZE_SUIT_ID:String = "updateCurrentCustomizeSuitId";
      
      public static const UPDATE_CUSTOMIZE_SUIT:String = "updateCustomizeSuit";
      
      public static const UPDATE_CUSTOMIZE_SUIT_NAME:String = "updateCustomizeSuitName";
      
      private var _params:Object;
      
      public function ClothesServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

