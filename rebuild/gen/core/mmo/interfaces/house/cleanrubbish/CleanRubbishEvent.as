// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.cleanrubbish
{
   import flash.events.Event;
   
   public class CleanRubbishEvent extends Event
   {
      
      public static const CLEAN_SUC:String = "clean_suc";
      
      public var params:Object;
      
      public function CleanRubbishEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
   }
}

