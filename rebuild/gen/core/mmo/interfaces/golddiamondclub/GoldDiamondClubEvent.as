// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondclub
{
   import flash.events.Event;
   
   public class GoldDiamondClubEvent extends Event
   {
      
      public static const UPDATE_USER_INFO:String = "UPDATE_USER_INFO";
      
      public var params:Object;
      
      public function GoldDiamondClubEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

