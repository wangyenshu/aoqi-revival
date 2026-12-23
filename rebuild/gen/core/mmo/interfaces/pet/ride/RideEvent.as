// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.ride
{
   import flash.events.Event;
   
   public class RideEvent extends Event
   {
      
      public static const OnRidePet:String = "onridepet";
      
      public static const OnUnRidePet:String = "onunridepet";
      
      public static const OnMakeSuccess:String = "onmakesuccess";
      
      public static const OnRidePetBeforeCheck:String = "onridepetbeforecheck";
      
      public static const OnRidePetAfterCheck:String = "OnRidePetAfterCheck";
      
      public static const OnScenePlayerRidePet:String = "OnScenePlayerRidePet";
      
      public static const OnPackageChanged:String = "OnPackageChanged";
      
      public var params:Object;
      
      public function RideEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

