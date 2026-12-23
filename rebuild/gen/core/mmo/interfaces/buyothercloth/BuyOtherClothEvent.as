// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buyothercloth
{
   import flash.events.Event;
   
   public class BuyOtherClothEvent extends Event
   {
      
      public static const TRY_CLOTH_CHANGE:String = "try_cloth_change";
      
      public static const AVATAR_UPDATE:String = "avatar_update";
      
      public static const ADD_TRY_RECORD:String = "add_try_record";
      
      public static const REDUCE_TRY_RECORD:String = "reduce_try_record";
      
      private var _params:Object;
      
      public function BuyOtherClothEvent(param1:String, param2:Object = null)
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

