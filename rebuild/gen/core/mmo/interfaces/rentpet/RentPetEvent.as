// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rentpet
{
   import flash.events.Event;
   
   public class RentPetEvent extends Event
   {
      
      public static const RENT_PET_CHANGE:String = "rent_pet_change";
      
      public static const LOAN_PET_CHANGE:String = "loan_pet_change";
      
      public static const GET_FRIEND_POINT:String = "get_friend_point";
      
      public static const ON_LOAN_PET_CHANGE:String = "on_loan_pet_change";
      
      public static const ON_FRIEND_POINT_INCREASE:String = "on_friend_point_increase";
      
      public static const SYSTEM_PET_CHANGE:String = "system_pet_change";
      
      private var _params:Object;
      
      public function RentPetEvent(param1:String, param2:Object = null)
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

