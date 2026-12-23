// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.observer
{
   import flash.events.Event;
   import flash.events.MouseEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.usercard.IUserCardService;
   import mmo.play.player.sceneplayer.ScenePlayer;
   import mmo.util.constants.EventListenerPriority;
   
   public class UserCardObserver implements IPlayerObserver
   {
      
      public static const NAME:String = "MyUserCardObserver";
      
      public function UserCardObserver()
      {
         super();
      }
      
      public function getName() : String
      {
         return NAME;
      }
      
      public function getEventList() : Array
      {
         return [MouseEvent.CLICK];
      }
      
      public function getPriority() : int
      {
         return EventListenerPriority.ONE;
      }
      
      public function dispose() : void
      {
      }
      
      public function onPlayerEvent(param1:Event) : void
      {
         switch(param1.type)
         {
            case MouseEvent.CLICK:
               this.onMouseClickPlayer(param1 as MouseEvent);
         }
      }
      
      private function onMouseClickPlayer(param1:MouseEvent) : void
      {
         var onUserCard:Function;
         var player:ScenePlayer = null;
         var e:MouseEvent = param1;
         player = e.currentTarget as ScenePlayer;
         if(!player.inFocusArea(e.stageX,e.stageY))
         {
            return;
         }
         e.stopImmediatePropagation();
         onUserCard = function(param1:IUserCardService, param2:Object):void
         {
            param1.showUserCardByUsername(player.getName());
         };
         ServiceContainer.tryGetService(IUserCardService,onUserCard,this);
      }
   }
}

