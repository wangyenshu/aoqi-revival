// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.pettraining
{
   import flash.events.Event;
   
   public class PetTrainingEvent extends Event
   {
      
      public static const SET_STORAGE_PETTRAINING_RESULT:String = "set_storage_pettraining_result";
      
      public static const SET_PACK_PETTRAINING_RESULT:String = "set_pack_pettraining_result";
      
      public static const CHALLENGE_SUC:String = "challenge_suc";
      
      public var params:Object;
      
      public function PetTrainingEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
   }
}

