// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petfb
{
   import flash.events.Event;
   
   public class PetFbServiceEvent extends Event
   {
      
      public static const BATTLE_DISPOSE:String = "fb_battle_dispose";
      
      public static const OPEN_MAINPANEL:String = "open_mainpanel";
      
      public static const FINISH_FIRST_FB:String = "finish_first_fb";
      
      public static const APPEAR_FB_TREASURE_PET:String = "appear_fb_treasure_pet";
      
      public var params:Object;
      
      public function PetFbServiceEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
   }
}

