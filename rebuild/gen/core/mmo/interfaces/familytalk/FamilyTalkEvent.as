// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familytalk
{
   import flash.events.Event;
   
   public class FamilyTalkEvent extends Event
   {
      
      public static const onGetNewFamilyTalk:String = "onGetNewFamilyTalk";
      
      public var params:Object;
      
      public function FamilyTalkEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
   }
}

