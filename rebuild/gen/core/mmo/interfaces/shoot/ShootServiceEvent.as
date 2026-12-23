// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot
{
   import flash.events.Event;
   
   public class ShootServiceEvent extends Event
   {
      
      public static const onBump:String = "onBump";
      
      public static const openPanel:String = "openPanel";
      
      public static const onCollected:String = "onCollected";
      
      public static const onReplaceEffectComplete:String = "onReplaceEffectComplete";
      
      public static const onReadyToShoot:String = "onReadyToShoot";
      
      public static const afterReadyToShoot:String = "afterReadyToShoot";
      
      public var params:Object = {};
      
      public function ShootServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

