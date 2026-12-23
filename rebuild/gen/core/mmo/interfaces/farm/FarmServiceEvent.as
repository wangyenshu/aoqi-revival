// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm
{
   import flash.events.Event;
   
   public class FarmServiceEvent extends Event
   {
      
      public static const onAllInteractInited:String = "ONALLINTERACTINITED";
      
      public static const onFarmOperate:String = "onFarmOperate";
      
      public static const tryOpenSeedBox:String = "tryOpenSeedBox";
      
      public var params:Object;
      
      public function FarmServiceEvent(param1:String, param2:Object = null, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
      
      override public function clone() : Event
      {
         return new FarmServiceEvent(this.type,this.params);
      }
   }
}

