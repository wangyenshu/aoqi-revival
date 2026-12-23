// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.observer
{
   import flash.events.Event;
   import mmo.framework.comm.SocketClient;
   import mmo.play.player.dressily.DressilyEvent;
   import mmo.play.player.movable.MovableEvent;
   import mmo.util.constants.EventListenerPriority;
   
   public class MyPlayerObserver implements IPlayerObserver
   {
      
      public static const NAME:String = "MyPlayerObserver";
      
      public function MyPlayerObserver()
      {
         super();
      }
      
      public function getName() : String
      {
         return NAME;
      }
      
      public function getEventList() : Array
      {
         return [MovableEvent.MOVE_BEGIN,MovableEvent.CHANGED_SPEED,MovableEvent.JUMPED,DressilyEvent.ACTION_BEGIN];
      }
      
      public function getPriority() : int
      {
         return EventListenerPriority.ONE;
      }
      
      public function onPlayerEvent(param1:Event) : void
      {
         switch(param1.type)
         {
            case MovableEvent.MOVE_BEGIN:
            case MovableEvent.CHANGED_SPEED:
               this.onMoveBegin(param1 as MovableEvent);
               break;
            case MovableEvent.JUMPED:
               this.onJumpped(param1 as MovableEvent);
               break;
            case DressilyEvent.ACTION_BEGIN:
               this.onActionBegin(param1 as DressilyEvent);
         }
      }
      
      public function dispose() : void
      {
      }
      
      private function onMoveBegin(param1:MovableEvent) : void
      {
         var _loc2_:int = int(param1.params.x);
         var _loc3_:int = int(param1.params.y);
         var _loc4_:int = int(param1.params.speed);
         SocketClient.instance.move(_loc2_,_loc3_,_loc4_);
      }
      
      private function onJumpped(param1:MovableEvent) : void
      {
         var _loc2_:int = int(param1.params.x);
         var _loc3_:int = int(param1.params.y);
         SocketClient.instance.jump(_loc2_,_loc3_);
      }
      
      private function onActionBegin(param1:DressilyEvent) : void
      {
         var _loc2_:String = param1.params.action;
         switch(_loc2_)
         {
            case "ldd":
            case "lud":
            case "rdd":
            case "rud":
            case "dance":
               SocketClient.instance.sendAction(_loc2_);
         }
      }
   }
}

