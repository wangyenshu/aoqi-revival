// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.midautumn
{
   import flash.events.Event;
   
   public class MidautumnGameServiceEvent extends Event
   {
      
      public static const onStateChanged:String = "onStateChanged";
      
      public static const onJoinGame:String = "onJoinGame";
      
      public static const onGameReady:String = "onGameReady";
      
      public static const onGameStart:String = "onGameStart";
      
      public static const onGameOver:String = "onGameOver";
      
      public var params:Object;
      
      public function MidautumnGameServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

