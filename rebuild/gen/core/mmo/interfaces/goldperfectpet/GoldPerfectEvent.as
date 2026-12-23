// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldperfectpet
{
   import flash.events.Event;
   
   public class GoldPerfectEvent extends Event
   {
      
      public static const FREE_PERFECT:String = "free_perfect";
      
      public static const SUC_PERFECT_AND_CLOSE:String = "suc_perfect_and_close";
      
      public static const PERFECT_CLOSE:String = "perfect_close";
      
      public static const PERFECT_DENY:String = "perfect_deny";
      
      public var params:Object;
      
      public function GoldPerfectEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

