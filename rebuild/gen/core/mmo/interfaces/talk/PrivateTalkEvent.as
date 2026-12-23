// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.talk
{
   import flash.events.Event;
   
   public class PrivateTalkEvent extends Event
   {
      
      public static const BUDDY_AVATAR_COMPLETED:String = "onBuddyAvatarCompleted";
      
      public static const TALK_PANEL_CLOSED:String = "onTalkPanelClosed";
      
      public static const NEW_OFFLINE_MSG:String = "onNewOfflineMsg";
      
      public static const NEW_UNREAD_MSG:String = "onNewUnreadMsg";
      
      public static const UNREAD_MSG_READ:String = "onUnreadMsgRead";
      
      public var param:Object;
      
      public function PrivateTalkEvent(param1:String, param2:Object)
      {
         super(param1,false,false);
         this.param = param2;
      }
   }
}

