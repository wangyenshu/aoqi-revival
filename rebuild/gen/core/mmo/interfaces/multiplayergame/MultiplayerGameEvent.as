// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.multiplayergame
{
   import flash.events.Event;
   
   public class MultiplayerGameEvent extends Event
   {
      
      public static const onLeaveGame:String = "onLeaveGame";
      
      public static const onTableUpdated:String = "onTableUpdated";
      
      public static const onJoinTableError:String = "onJoinTableError";
      
      public static const onJoinTableSuccess:String = "onJoinTableSuccess";
      
      public static const onTableFull:String = "onTableFull";
      
      public static const onGameStart:String = "onGameStart";
      
      public static const onTalk:String = "onTalk";
      
      public static const onTimeOut:String = "onTimeOut";
      
      public static const onGameOver:String = "onGameOver";
      
      public var params:Object;
      
      public function MultiplayerGameEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

